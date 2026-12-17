import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';
import 'ui_kit.dart';

const _bucket = 'aqa-study-materials';
const _maxBytes = 50 * 1024 * 1024; // Supabase free plan limit per file

/// Books and study material. Students read; admin adds (uploads from the phone) and manages.
class StudyMaterialScreen extends StatefulWidget {
  const StudyMaterialScreen({super.key, required this.role});
  final AppRole role;

  @override
  State<StudyMaterialScreen> createState() => _StudyMaterialScreenState();
}

class _StudyMaterialScreenState extends State<StudyMaterialScreen> {
  final _client = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  int _tab = 0;
  String _q = '';
  static const _cats = ['course_material', 'madani_qaida'];

  bool get _isAdmin => widget.role == AppRole.admin;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _message(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _client.from('academy_materials').select().order('sort_order').order('title');
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(data as List);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// Downloads the PDF in pieces to the phone's cache (works for big files) and opens it.
  Future<void> _open(Map<String, dynamic> m) async {
    final path = (m['storage_path'] ?? '').toString();
    if (path.isEmpty) {
      _message('This book has no PDF yet.');
      return;
    }
    final progress = ValueNotifier<double?>(null);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: ValueListenableBuilder<double?>(
            valueListenable: progress,
            builder: (_, v, __) => Column(mainAxisSize: MainAxisSize.min, children: [
              Text(v == null ? 'Opening the book…' : 'Opening the book…  ${(v * 100).round()}%'),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: v, minHeight: 6),
            ]),
          ),
        ),
      ),
    );
    String? file;
    String? err;
    try {
      file = await _fetch(path, (v) => progress.value = v);
    } catch (e) {
      err = e.toString();
    }
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
    progress.dispose();
    if (!mounted) return;
    if (file == null) {
      _message('Could not open this book. Check your internet and try again.${err == null ? '' : '\n$err'}');
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => PdfReadingScreen(title: (m['title'] ?? 'Book').toString(), filePath: file!)));
  }

  Future<String> _fetch(String path, void Function(double) onProgress) async {
    final dir = Directory('${Directory.systemTemp.path}/aqa_books');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final safe = path.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final done = File('${dir.path}/$safe');
    if (done.existsSync() && done.lengthSync() > 0) return done.path;
    final url = await _client.storage.from(_bucket).createSignedUrl(path, 900);
    final part = File('${done.path}.part');
    final http = HttpClient();
    try {
      final req = await http.getUrl(Uri.parse(url));
      final res = await req.close();
      if (res.statusCode != 200) throw Exception('Server said ${res.statusCode}');
      final total = res.contentLength;
      var got = 0;
      final sink = part.openWrite();
      await for (final chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) onProgress(got / total);
      }
      await sink.close();
      await part.rename(done.path);
      return done.path;
    } catch (e) {
      if (part.existsSync()) part.deleteSync();
      rethrow;
    } finally {
      http.close();
    }
  }

  Future<void> _edit([Map<String, dynamic>? row]) async {
    final title = TextEditingController(text: (row?['title'] ?? '').toString());
    final desc = TextEditingController(text: (row?['description'] ?? '').toString());
    final path = TextEditingController(text: (row?['storage_path'] ?? '').toString());
    String category = (row?['category'] ?? _cats[_tab]).toString();
    bool published = row?['is_published'] == true;
    bool uploading = false;
    String? pickedName;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(row == null ? 'Add book' : 'Edit book'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 10),
              TextField(controller: desc, decoration: const InputDecoration(labelText: 'Short description (optional)')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Section'),
                items: const [
                  DropdownMenuItem(value: 'course_material', child: Text('Books')),
                  DropdownMenuItem(value: 'madani_qaida', child: Text('Qaida')),
                ],
                onChanged: (v) => setD(() => category = v ?? category),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: uploading
                    ? null
                    : () async {
                        final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
                        final f = (r == null || r.files.isEmpty) ? null : r.files.first;
                        if (f == null || f.path == null) return;
                        if (f.size > _maxBytes) {
                          _message('This file is bigger than 50 MB. Compress the PDF first (for example with iLovePDF).');
                          return;
                        }
                        setD(() => uploading = true);
                        try {
                          final bytes = await File(f.path!).readAsBytes();
                          final safe = f.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
                          final p = 'books/${DateTime.now().millisecondsSinceEpoch}-$safe';
                          await _client.storage.from(_bucket).uploadBinary(
                                p,
                                bytes,
                                fileOptions: const FileOptions(contentType: 'application/pdf', upsert: true),
                              );
                          path.text = p;
                          pickedName = f.name;
                          if (title.text.trim().isEmpty) title.text = f.name.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
                        } catch (e) {
                          _message('Upload failed: $e');
                        }
                        setD(() => uploading = false);
                      },
                icon: const Icon(Icons.upload_file),
                label: Text(uploading ? 'Uploading, please wait…' : (pickedName == null ? 'Choose PDF from phone' : 'Choose a different PDF')),
              ),
              if (uploading) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
              if (pickedName != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Uploaded: $pickedName', style: const TextStyle(fontSize: 12.5))),
              const SizedBox(height: 10),
              TextField(controller: path, decoration: const InputDecoration(labelText: 'File path in storage', helperText: 'Filled in automatically after upload')),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Visible to students'), value: published, onChanged: (v) => setD(() => published = v)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: uploading ? null : () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    final payload = {
      'title': title.text.trim(),
      'description': desc.text.trim(),
      'category': category,
      'storage_path': path.text.trim(),
      'is_published': published,
    };
    title.dispose();
    desc.dispose();
    path.dispose();
    if (ok != true) return;
    if ((payload['title'] as String).isEmpty || (payload['storage_path'] as String).isEmpty) {
      _message('A title and a PDF are required.');
      return;
    }
    try {
      if (row == null) {
        await _client.from('academy_materials').insert(payload);
      } else {
        await _client.from('academy_materials').update(payload).eq('id', row['id']);
      }
      await _load();
    } catch (e) {
      _message('Could not save: $e');
    }
  }

  Future<void> _delete(Map<String, dynamic> m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this book?'),
        content: const Text('The entry is removed. The PDF file stays in storage.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _client.from('academy_materials').delete().eq('id', m['id']);
      await _load();
    } catch (e) {
      _message('Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final list = _rows.where((r) {
      if (r['category'] != _cats[_tab]) return false;
      if (!_isAdmin && r['is_published'] != true) return false;
      if (q.isEmpty) return true;
      return '${r['title']} ${r['description']}'.toLowerCase().contains(q);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text(_isAdmin ? 'Study Material' : 'Books'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      floatingActionButton: _isAdmin ? FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add book')) : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [ButtonSegment(value: 0, label: Text('Books')), ButtonSegment(value: 1, label: Text('Qaida'))],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: SearchField(hint: 'Search books', onChanged: (v) => setState(() => _q = v.trim()))),
        Expanded(
          child: StateBody(
            loading: _loading,
            error: _error,
            isEmpty: list.isEmpty,
            emptyText: _isAdmin ? 'Nothing here yet. Tap "Add book" to upload a PDF.' : 'No books here yet.',
            emptyIcon: Icons.auto_stories_outlined,
            onRetry: _load,
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final m = list[i];
                  final published = m['is_published'] == true;
                  final hasFile = (m['storage_path'] ?? '').toString().isNotEmpty;
                  return ItemCard(
                    index: i,
                    leading: const Avatar('B', icon: Icons.menu_book_outlined),
                    title: (m['title'] ?? '').toString(),
                    subtitle: (m['description'] ?? '').toString(),
                    badges: [
                      if (_isAdmin) Pill(published ? 'Published' : 'Hidden', tone: published ? Tone.green : Tone.grey),
                      if (!hasFile) const Pill('No PDF', tone: Tone.red),
                    ],
                    trailing: _isAdmin
                        ? PopupMenuButton<String>(
                            onSelected: (v) => v == 'edit' ? _edit(m) : _delete(m),
                            itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))],
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () => _open(m),
                  );
                },
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class PdfReadingScreen extends StatefulWidget {
  const PdfReadingScreen({super.key, required this.title, required this.filePath});
  final String title;
  final String filePath;

  @override
  State<PdfReadingScreen> createState() => _PdfReadingScreenState();
}

class _PdfReadingScreenState extends State<PdfReadingScreen> {
  late final PdfControllerPinch _controller;
  int _page = 1;
  int _pages = 0;

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(document: PdfDocument.openFile(widget.filePath));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: Container(
        color: AqaColors.cream,
        child: PdfViewPinch(
          controller: _controller,
          onDocumentLoaded: (d) {
            if (mounted) setState(() => _pages = d.pagesCount);
          },
          onPageChanged: (p) {
            if (mounted) setState(() => _page = p);
          },
          onDocumentError: (e) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This PDF could not be shown.'))),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AqaColors.card,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(_pages == 0 ? '' : 'Page $_page / $_pages', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

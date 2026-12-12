import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdfx/pdfx.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';

const _bucket = 'aqa-study-materials';
final _client = Supabase.instance.client;

class StudyMaterialScreen extends StatefulWidget {
  const StudyMaterialScreen({super.key, required this.role});
  final AppRole role;

  @override
  State<StudyMaterialScreen> createState() => _StudyMaterialScreenState();
}

class _StudyMaterialScreenState extends State<StudyMaterialScreen> {
  String _category = 'course_material';
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _materials = [];

  bool get _isAdmin => widget.role == AppRole.admin;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await _client
          .from('academy_materials')
          .select()
          .eq('category', _category)
          .order('sort_order')
          .order('title');
      if (!mounted) return;
      setState(() {
        _materials = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final title = (item['title'] ?? 'Study Material').toString();
    final path = (item['storage_path'] ?? '').toString().trim();
    if (path.isEmpty) {
      _message('Admin: add the PDF storage path for this book first.');
      return;
    }
    showDialog<void>(context: context, barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(children: [CircularProgressIndicator(), SizedBox(width: 18), Expanded(child: Text('Opening book…'))]),
      ));
    try {
      final bytes = await _client.storage.from(_bucket).download(path);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => PdfReadingScreen(title: title, bytes: bytes),
      ));
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _message('Could not open this PDF. Check that it has been uploaded and published.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit([Map<String, dynamic>? item]) async {
    if (!_isAdmin) return;
    final title = TextEditingController(text: (item?['title'] ?? '').toString());
    final path = TextEditingController(text: (item?['storage_path'] ?? '').toString());
    final description = TextEditingController(text: (item?['description'] ?? '').toString());
    final sort = TextEditingController(text: (item?['sort_order'] ?? 100).toString());
    var published = item?['is_published'] == true;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: Text(item == null ? 'Add study material' : 'Edit material'),
        content: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Book title'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
          const SizedBox(height: 10),
          TextFormField(controller: path, decoration: const InputDecoration(labelText: 'Storage path', hintText: 'quran/para-01.pdf'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
          const SizedBox(height: 10),
          TextFormField(controller: description, decoration: const InputDecoration(labelText: 'Description (optional)'), maxLines: 2),
          const SizedBox(height: 10),
          TextFormField(controller: sort, decoration: const InputDecoration(labelText: 'Display order'), keyboardType: TextInputType.number),
          SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Published for students'), value: published, onChanged: (v) => setDialog(() => published = v)),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], withData: true);
              final f = (picked == null || picked.files.isEmpty) ? null : picked.files.first;
              if (f == null || f.bytes == null) return;
              final safe = f.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
              final p = 'books/${DateTime.now().millisecondsSinceEpoch}-$safe';
              try {
                await _client.storage.from(_bucket).uploadBinary(p, f.bytes!, fileOptions: const FileOptions(contentType: 'application/pdf', upsert: true));
                path.text = p;
                if (title.text.trim().isEmpty) title.text = f.name.replaceAll('.pdf', '');
                setDialog(() {});
              } catch (e) {
                _message('Upload failed: $e');
              }
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Choose PDF and upload'),
          ),
          const Text('Or type the path of a file already in the bucket.', style: TextStyle(fontSize: 12)),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Save')),
        ],
      ),
    ));
    if (saved != true) return;
    final payload = <String, dynamic>{
      'title': title.text.trim(),
      'storage_path': path.text.trim(),
      'description': description.text.trim(),
      'sort_order': int.tryParse(sort.text.trim()) ?? 100,
      'is_published': published,
    };
    try {
      if (item == null) {
        payload['category'] = _category;
        await _client.from('academy_materials').insert(payload);
      } else {
        await _client.from('academy_materials').update(payload).eq('id', item['id']);
      }
      await _load();
    } catch (e) {
      _message('Save failed: $e');
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!_isAdmin) return;
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Delete material?'),
      content: Text('Remove "${item['title']}" from the academy library? The PDF file in Storage will not be deleted.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
      ],
    ));
    if (ok != true) return;
    try {
      await _client.from('academy_materials').delete().eq('id', item['id']);
      await _load();
    } catch (e) { _message('Delete failed: $e'); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quran & Study Material'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      floatingActionButton: _isAdmin ? FloatingActionButton.extended(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add book')) : null,
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(12, 14, 12, 8), child: SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'quran_para', label: Text('30 Paras')),
            ButtonSegment(value: 'madani_qaida', label: Text('Qaida')),
            ButtonSegment(value: 'course_material', label: Text('Books')),
          ],
          selected: {_category},
          onSelectionChanged: (s) { setState(() => _category = s.first); _load(); },
        )),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load study material.\n$_error', textAlign: TextAlign.center)))
            : _materials.isEmpty
              ? const _EmptyMaterials()
              : RefreshIndicator(onRefresh: _load, child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: _materials.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _materials[index];
                    final ready = (item['storage_path'] ?? '').toString().isNotEmpty;
                    final published = item['is_published'] == true;
                    return Card(child: ListTile(
                      leading: CircleAvatar(backgroundColor: AqaColors.gold.withValues(alpha: .18), child: Icon(_category == 'quran_para' ? Icons.menu_book : Icons.auto_stories, color: AqaColors.green)),
                      title: Text((item['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text([
                        if ((item['description'] ?? '').toString().isNotEmpty) item['description'].toString(),
                        if (_isAdmin) published ? 'Published' : 'Draft',
                        if (_isAdmin && !ready) 'PDF path missing',
                      ].join(' • ')),
                      trailing: _isAdmin ? PopupMenuButton<String>(
                        onSelected: (v) => v == 'edit' ? _edit(item) : _delete(item),
                        itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Remove'))],
                      ) : const Icon(Icons.chevron_right),
                      onTap: published || _isAdmin ? () => _open(item) : null,
                    ));
                  },
                )),
        ),
      ]),
    );
  }
}

class _EmptyMaterials extends StatelessWidget {
  const _EmptyMaterials();
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.menu_book_rounded, size: 54, color: AqaColors.gold),
      const SizedBox(height: 14),
      const Text('No books available yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      const SizedBox(height: 6),
      const Text('The academy admin will publish the original PDFs here.', textAlign: TextAlign.center),
    ]),
  ));
}

class PdfReadingScreen extends StatefulWidget {
  const PdfReadingScreen({super.key, required this.title, required this.bytes});
  final String title;
  final Uint8List bytes;

  @override
  State<PdfReadingScreen> createState() => _PdfReadingScreenState();
}

class _PdfReadingScreenState extends State<PdfReadingScreen> {
  late final PdfControllerPinch _controller;
  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(document: PdfDocument.openData(widget.bytes));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
    body: PdfViewPinch(controller: _controller),
  );
}

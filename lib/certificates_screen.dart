import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';

/// Admin: issue / revoke certificates. Student: view own certificates.
class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key, required this.role});
  final AppRole role;

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  final _c = Supabase.instance.client;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  bool get _isAdmin => widget.role == AppRole.admin;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _c
          .from('certificates')
          .select()
          .order('created_at', ascending: false);
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(data);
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

  Future<void> _issue() async {
    List<Map<String, dynamic>> students;
    List<Map<String, dynamic>> courses;
    List<Map<String, dynamic>> logins;
    try {
      students = List<Map<String, dynamic>>.from(
          await _c.from('academy_students').select().order('name'));
      courses = List<Map<String, dynamic>>.from(
          await _c.from('academy_courses').select().order('name'));
      logins = List<Map<String, dynamic>>.from(await _c
          .from('profiles')
          .select('id, full_name, email')
          .eq('role', 'student')
          .eq('approval', 'approved')
          .order('full_name'));
    } catch (e) {
      _msg('Could not load lists: $e');
      return;
    }
    if (!mounted) return;
    if (students.isEmpty) {
      _msg('Add a student record first (Students section).');
      return;
    }

    int? studentId;
    String? course;
    String? userId;
    final courseText = TextEditingController();
    final remarks = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Issue certificate'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<int>(
                isExpanded: true,
                value: studentId,
                decoration: const InputDecoration(labelText: 'Student'),
                items: [
                  for (final s in students)
                    DropdownMenuItem<int>(
                        value: s['id'] as int, child: Text((s['name'] ?? '').toString())),
                ],
                onChanged: (v) => setD(() => studentId = v),
              ),
              const SizedBox(height: 12),
              if (courses.isEmpty)
                TextField(
                    controller: courseText,
                    decoration: const InputDecoration(labelText: 'Course'))
              else
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: course,
                  decoration: const InputDecoration(labelText: 'Course'),
                  items: [
                    for (final co in courses)
                      DropdownMenuItem<String>(
                          value: (co['name'] ?? '').toString(),
                          child: Text((co['name'] ?? '').toString())),
                  ],
                  onChanged: (v) => setD(() => course = v),
                ),
              const SizedBox(height: 12),
              TextField(
                  controller: remarks,
                  decoration: const InputDecoration(labelText: 'Remarks / grade (optional)')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                value: userId,
                decoration: const InputDecoration(
                    labelText: 'Link to student login (optional)',
                    helperText: 'Lets the student see this in the app'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('None')),
                  for (final l in logins)
                    DropdownMenuItem<String?>(
                        value: l['id'] as String,
                        child: Text('${l['full_name']} (${l['email']})',
                            overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setD(() => userId = v),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Issue'),
            ),
          ],
        ),
      ),
    );

    final chosenCourse = (courses.isEmpty ? courseText.text : (course ?? '')).trim();
    final remarksText = remarks.text.trim();
    courseText.dispose();
    remarks.dispose();
    if (ok != true) return;
    if (studentId == null || chosenCourse.isEmpty) {
      _msg('Select a student and a course.');
      return;
    }
    try {
      final no = await _c.rpc('issue_certificate', params: {
        'p_student_id': studentId,
        'p_course': chosenCourse,
        'p_remarks': remarksText,
        'p_user_id': userId,
      });
      await _load();
      _msg('Certificate issued: $no');
    } catch (e) {
      _msg('Could not issue certificate: $e');
    }
  }

  Future<void> _revoke(Map<String, dynamic> cert) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Revoke certificate?'),
        content: Text('${cert['cert_no']} will stop verifying. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Revoke')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _c.from('certificates').delete().eq('id', cert['id']);
      await _load();
    } catch (e) {
      _msg('Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Certificates (Sanad)'), actions: [
        IconButton(
            tooltip: 'Verify a certificate',
            onPressed: () => showVerifyDialog(context),
            icon: const Icon(Icons.verified_outlined)),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: _issue,
              icon: const Icon(Icons.add),
              label: const Text('Issue'))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _items.isEmpty
                  ? Center(
                      child: Text(_isAdmin
                          ? 'No certificates issued yet.'
                          : 'No certificates yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final c = _items[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.workspace_premium, color: AqaColors.gold, size: 34),
                            title: Text((c['student_name'] ?? '').toString(),
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${c['course']}\n${c['cert_no']}'),
                            isThreeLine: true,
                            trailing: _isAdmin
                                ? IconButton(
                                    tooltip: 'Revoke',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _revoke(c))
                                : const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => CertificatePreviewScreen(cert: c))),
                          ),
                        );
                      },
                    ),
    );
  }
}

class CertificatePreviewScreen extends StatelessWidget {
  const CertificatePreviewScreen({super.key, required this.cert});
  final Map<String, dynamic> cert;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text((cert['cert_no'] ?? 'Certificate').toString())),
      body: PdfPreview(
        build: (format) => buildCertificatePdf(cert),
        pdfFileName: '${cert['cert_no']}.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}

/// Builds the sanad PDF (A4 landscape). Uses built-in Latin fonts, so student
/// and course names should be written in English letters for now.
Future<Uint8List> buildCertificatePdf(Map<String, dynamic> c) async {
  final logoBytes = (await rootBundle.load('assets/logo.png')).buffer.asUint8List();
  final logo = pw.MemoryImage(logoBytes);
  const green = PdfColor.fromInt(0xFF0B3B2A);
  const gold = PdfColor.fromInt(0xFFBE8F3C);
  const cream = PdfColor.fromInt(0xFFFBF3E0);

  final serif = pw.Font.times();
  final serifBold = pw.Font.timesBold();
  final serifItalic = pw.Font.timesBoldItalic();

  final name = (c['student_name'] ?? '').toString();
  final course = (c['course'] ?? '').toString();
  final remarks = (c['remarks'] ?? '').toString();
  final date = (c['issued_on'] ?? '').toString();
  final no = (c['cert_no'] ?? '').toString();

  final doc = pw.Document(title: 'Certificate $no', author: 'Azizi Quran Academy');
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: pw.EdgeInsets.zero,
      build: (ctx) => pw.Container(
        color: cream,
        padding: const pw.EdgeInsets.all(22),
        child: pw.Container(
          decoration: pw.BoxDecoration(border: pw.Border.all(color: gold, width: 3)),
          padding: const pw.EdgeInsets.all(8),
          child: pw.Container(
            decoration: pw.BoxDecoration(border: pw.Border.all(color: green, width: 1.2)),
            padding: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 14),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Image(logo, height: 100),
                pw.SizedBox(height: 6),
                pw.Text('CERTIFICATE OF COMPLETION',
                    style: pw.TextStyle(font: serifBold, fontSize: 28, color: green)),
                pw.Text('( SANAD )',
                    style: pw.TextStyle(font: serif, fontSize: 14, color: gold)),
                pw.SizedBox(height: 14),
                pw.Text('This is to certify that',
                    style: pw.TextStyle(font: serif, fontSize: 14, color: green)),
                pw.SizedBox(height: 6),
                pw.Text(name,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: serifItalic, fontSize: 32, color: green)),
                pw.Container(width: 300, height: 1.5, color: gold),
                pw.SizedBox(height: 8),
                pw.Text('has successfully completed the course',
                    style: pw.TextStyle(font: serif, fontSize: 14, color: green)),
                pw.SizedBox(height: 6),
                pw.Text(course,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: serifBold, fontSize: 22, color: green)),
                if (remarks.isNotEmpty) ...[
                  pw.SizedBox(height: 6),
                  pw.Text(remarks,
                      style: pw.TextStyle(font: serif, fontSize: 13, color: green)),
                ],
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Column(children: [
                      pw.Text(date, style: pw.TextStyle(font: serifBold, fontSize: 12, color: green)),
                      pw.Container(width: 130, height: 1, color: green),
                      pw.Text('Date of issue', style: pw.TextStyle(font: serif, fontSize: 10, color: green)),
                    ]),
                    pw.Column(children: [
                      pw.Text('Certificate No.', style: pw.TextStyle(font: serif, fontSize: 10, color: gold)),
                      pw.Text(no, style: pw.TextStyle(font: serifBold, fontSize: 13, color: green)),
                    ]),
                    pw.Column(children: [
                      pw.SizedBox(height: 14),
                      pw.Container(width: 130, height: 1, color: green),
                      pw.Text('Principal', style: pw.TextStyle(font: serif, fontSize: 10, color: green)),
                    ]),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return doc.save();
}

/// Public check of a certificate number (works without login).
Future<void> showVerifyDialog(BuildContext context) async {
  final ctl = TextEditingController();
  String? result;
  bool loading = false;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: const Text('Verify certificate'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: ctl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
                labelText: 'Certificate number', hintText: 'AQA-2026-000001-XXXXXX'),
          ),
          if (result != null)
            Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(result!, textAlign: TextAlign.center)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton(
            onPressed: loading
                ? null
                : () async {
                    setS(() => loading = true);
                    String text;
                    try {
                      final r = await Supabase.instance.client.rpc('verify_certificate',
                          params: {'p_cert_no': ctl.text.trim().toUpperCase()});
                      text = r == null
                          ? 'No certificate found with this number.'
                          : 'VALID CERTIFICATE\n${r['student_name']}\n${r['course']}\nIssued: ${r['issued_on']}';
                    } catch (_) {
                      text = 'Could not verify. Check your internet.';
                    }
                    setS(() {
                      result = text;
                      loading = false;
                    });
                  },
            child: const Text('Verify'),
          ),
        ],
      ),
    ),
  );
  ctl.dispose();
}

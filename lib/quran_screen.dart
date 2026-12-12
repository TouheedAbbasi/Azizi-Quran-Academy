import 'package:flutter/material.dart';import 'l10n.dart';

import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quran_data.dart';
import 'theme.dart';

const _kPara = 'quran_last_para';
const _kPage = 'quran_last_page';

/// Standalone page (used from the logged-in dashboard).
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('quran.title')), actions: const [LangMenuButton()]),
        body: const QuranBody(),
      );
}

/// Para list with "continue reading". Used in the public Quran tab too.
class QuranBody extends StatefulWidget {
  const QuranBody({super.key});

  @override
  State<QuranBody> createState() => _QuranBodyState();
}

class _QuranBodyState extends State<QuranBody> {
  int? _lastPara;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _loadLast();
  }

  Future<void> _loadLast() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _lastPara = p.getInt(_kPara);
        _lastPage = p.getInt(_kPage) ?? 1;
      });
    } catch (_) {}
  }

  Future<void> _open(int para, {int page = 1}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuranReaderScreen(para: para, initialPage: page)),
    );
    _loadLast();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_lastPara != null)
                  Card(
                    color: AqaColors.green,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _open(_lastPara!, page: _lastPage),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.bookmark, color: AqaColors.gold, size: 32),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.tr('quran.continue'),
                                      style: const TextStyle(color: AqaColors.gold, fontSize: 12)),
                                  Text(
                                    '${context.tr('quran.para')} $_lastPara · ${quranParas[_lastPara! - 1].english}',
                                    style: const TextStyle(
                                        color: AqaColors.cream, fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                  Text('${context.tr('quran.page')} $_lastPage',
                                      style: const TextStyle(color: AqaColors.cream, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: AqaColors.cream, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(context.tr('quran.all'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AqaColors.green)),
                Text(context.tr('quran.free'), style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverGrid.count(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final p in quranParas)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _open(p.no),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: AqaColors.gold.withValues(alpha: 0.25),
                            child: Text('${p.no}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, color: AqaColors.greenDark, fontSize: 13)),
                          ),
                          const SizedBox(height: 6),
                          Text(p.arabic,
                              textDirection: TextDirection.rtl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700, color: AqaColors.green)),
                          Text(p.english,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10.5)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key, required this.para, this.initialPage = 1});
  final int para;
  final int initialPage;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late int _para;
  late int _page;
  int _pages = 0;
  late PdfControllerPinch _controller;

  @override
  void initState() {
    super.initState();
    _para = widget.para;
    _page = widget.initialPage;
    _controller = _makeController(_page);
  }

  PdfControllerPinch _makeController(int page) => PdfControllerPinch(
        document: PdfDocument.openAsset(quranParas[_para - 1].asset),
        initialPage: page,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt(_kPara, _para);
      await p.setInt(_kPage, _page);
    } catch (_) {}
  }

  void _goPara(int no) {
    if (no < 1 || no > quranParas.length) return;
    final old = _controller;
    setState(() {
      _para = no;
      _page = 1;
      _pages = 0;
      _controller = _makeController(1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final p = quranParas[_para - 1];
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(p.arabic, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18)),
            Text('${context.tr('quran.para')} ${p.no} · ${p.english}', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: Container(
        color: AqaColors.cream,
        child: PdfViewPinch(
          key: ValueKey(_para),
          controller: _controller,
          onDocumentLoaded: (doc) {
            if (mounted) setState(() => _pages = doc.pagesCount);
          },
          onPageChanged: (page) {
            _page = page;
            if (mounted) setState(() {});
            _save();
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AqaColors.card,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: _para > 1 ? () => _goPara(_para - 1) : null,
                icon: const Icon(Icons.chevron_left),
                label: Text(context.tr('quran.prev')),
              ),
              Text(_pages == 0 ? '' : '${context.tr('quran.page')} $_page / $_pages',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              TextButton.icon(
                onPressed: _para < quranParas.length ? () => _goPara(_para + 1) : null,
                icon: const Icon(Icons.chevron_right),
                label: Text(context.tr('quran.next')),
                iconAlignment: IconAlignment.end,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

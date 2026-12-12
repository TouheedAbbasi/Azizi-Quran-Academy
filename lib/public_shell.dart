import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'about_screen.dart';
import 'about_screen.dart' show kFounderPhoto;
import 'academy_info.dart';
import 'apply_screen.dart';
import 'certificates_screen.dart' show showVerifyDialog;
import 'contact_screen.dart';
import 'course_data.dart';
import 'l10n.dart';
import 'login_screen.dart';
import 'quran_screen.dart';
import 'roles.dart';
import 'signup_screen.dart';
import 'theme.dart';

const _waGreen = Color(0xFF25D366);

ButtonStyle _goldStyle() => FilledButton.styleFrom(
      backgroundColor: AqaColors.gold,
      foregroundColor: AqaColors.greenDark,
      minimumSize: const Size.fromHeight(50),
    );

void _push(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
void _openApply(BuildContext c, {bool demo = false, bool inquiry = false, String? courseId}) =>
    _push(c, ApplyScreen(demo: demo, inquiry: inquiry, courseId: courseId));
void _openLogin(BuildContext c, [AppRole r = AppRole.student]) => _push(c, LoginScreen(initialRole: r));

/// Public app: Home, Quran, Courses, Apply, More. No login needed.
class PublicShell extends StatefulWidget {
  const PublicShell({super.key, this.loginEnabled = true});
  final bool loginEnabled;

  @override
  State<PublicShell> createState() => _PublicShellState();
}

class _PublicShellState extends State<PublicShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    loginError.addListener(_showLoginError);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showLoginError());
  }

  @override
  void dispose() {
    loginError.removeListener(_showLoginError);
    super.dispose();
  }

  void _showLoginError() {
    final msg = loginError.value;
    if (msg == null || !mounted) return;
    loginError.value = null;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('login.title')),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('ok')))],
      ),
    );
  }

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: [
        _HomeTab(onGo: _go),
        const _QuranTab(),
        _CoursesTab(),
        const ApplyScreen(),
        _MoreTab(loginEnabled: widget.loginEnabled),
      ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _waGreen,
        foregroundColor: Colors.white,
        tooltip: context.tr('whatsapp'),
        onPressed: () => openWhatsApp(context.tr('wa.greeting')),
        child: const Icon(Icons.chat),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.tr('nav.home')),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: context.tr('nav.quran')),
          NavigationDestination(icon: const Icon(Icons.school_outlined), selectedIcon: const Icon(Icons.school), label: context.tr('nav.courses')),
          NavigationDestination(icon: const Icon(Icons.edit_note_outlined), selectedIcon: const Icon(Icons.edit_note), label: context.tr('nav.apply')),
          NavigationDestination(icon: const Icon(Icons.more_horiz), selectedIcon: const Icon(Icons.more_horiz), label: context.tr('nav.more')),
        ],
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 46.0;
    const half = 13.0;
    int row = 0;
    for (double y = 0; y < size.height + step; y += step) {
      final shift = row.isOdd ? step / 2 : 0.0;
      for (double x = -step; x < size.width + step; x += step) {
        canvas.save();
        canvas.translate(x + shift, y);
        final r = Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2);
        canvas.drawRect(r, paint);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(r, paint);
        canvas.restore();
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.color != color;
}

// ---------------------------------------------------------------- Home
class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onGo});
  final void Function(int) onGo;

  Widget _title(String t, {VoidCallback? onMore, String? moreLabel}) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 22, 8, 10),
        child: Row(children: [
          Expanded(
            child: Text(t,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AqaColors.green)),
          ),
          if (onMore != null) TextButton(onPressed: onMore, child: Text(moreLabel ?? '')),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 90),
        children: [
          _hero(context),
          Transform.translate(offset: const Offset(0, -28), child: _quranCard(context)),
          _quickActions(context),
          _title(context.tr('sec.features')),
          for (final f in const ['f1', 'f2', 'f3'])
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Icon(
                      f == 'f1' ? Icons.videocam_outlined : (f == 'f2' ? Icons.record_voice_over_outlined : Icons.route_outlined),
                      color: AqaColors.gold,
                      size: 30),
                  title: Text(context.tr('$f.t'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(context.tr('$f.d')),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AqaColors.green, borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('reminder.t'),
                    style: const TextStyle(color: AqaColors.gold, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(context.tr('reminder.d'), style: const TextStyle(color: AqaColors.cream, fontSize: 15)),
              ]),
            ),
          ),
          _title(context.tr('how.title')),
          for (var i = 1; i <= 3; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                      backgroundColor: AqaColors.green,
                      child: Text('$i', style: const TextStyle(color: AqaColors.cream, fontWeight: FontWeight.w800))),
                  title: Text(context.tr('how.$i')),
                ),
              ),
            ),
          _title(context.tr('meet.teacher')),
          _teacherTile(context),
          _title(context.tr('faq.title')),
          for (var i = 1; i <= 3; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  iconColor: AqaColors.gold,
                  collapsedIconColor: AqaColors.gold,
                  title: Text(context.tr('faq.${i}q'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(context.tr('faq.${i}a'), style: const TextStyle(height: 1.5))],
                ),
              ),
            ),
          _title(context.tr('courses.title'), onMore: () => onGo(2), moreLabel: context.tr('see_all')),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: academyCourses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final c = academyCourses[i];
                return SizedBox(
                  width: 150,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onGo(2),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(c.icon, color: AqaColors.gold, size: 32),
                          const SizedBox(height: 10),
                          Text(pick(context, c.name),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AqaColors.green)),
                          const SizedBox(height: 6),
                          Text('₹${c.fee} ${context.tr('fees.month')}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF9A6B1C))),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Card(
              color: AqaColors.gold.withValues(alpha: 0.15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline, color: AqaColors.green),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.tr('free.note'))),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Image.asset('assets/logo.png', height: 70)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: Text('© 2026 Azizi Quran Academy', style: TextStyle(fontSize: 12))),
          ),
        ],
      ),
    );
  }

  Widget _teacherTile(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _push(context, const AboutScreen()),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AqaColors.gold,
                  child: CircleAvatar(radius: 33, backgroundImage: const AssetImage(kFounderPhoto)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('t1.name'),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AqaColors.green)),
                    Text(context.tr('t1.role'),
                        style: const TextStyle(color: AqaColors.gold, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(context.tr('read_more'), style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
                const Icon(Icons.chevron_right),
              ]),
            ),
          ),
        ),
      );

  Widget _hero(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 52),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AqaColors.green, AqaColors.greenDark]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _PatternPainter(AqaColors.gold.withValues(alpha: 0.14)))),
        Column(children: [
          const Align(alignment: AlignmentDirectional.centerEnd, child: LangPill()),
          const SizedBox(height: 14),
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AqaColors.cream, border: Border.all(color: AqaColors.gold, width: 3)),
            child: ClipOval(child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover)),
          ),
          const SizedBox(height: 12),
          Text(context.tr('app.name'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AqaColors.cream, fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(context.tr('tagline'),
              textAlign: TextAlign.center, style: const TextStyle(color: AqaColors.gold, fontSize: 12.5)),
          const SizedBox(height: 12),
          const Text('بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
              textDirection: TextDirection.rtl, style: TextStyle(color: AqaColors.gold, fontSize: 21)),
          const SizedBox(height: 12),
          Text(context.tr('hero.text'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AqaColors.cream.withValues(alpha: 0.9), fontSize: 14.5, height: 1.5)),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(children: [
              FilledButton(
                  style: _goldStyle(),
                  onPressed: () => _openApply(context),
                  child: Text(context.tr('btn.admission'), style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(height: 10),
              OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AqaColors.cream,
                      side: const BorderSide(color: AqaColors.cream),
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _openApply(context, demo: true),
                  child: Text(context.tr('btn.demo'))),
              const SizedBox(height: 10),
              OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AqaColors.cream,
                      side: const BorderSide(color: AqaColors.cream),
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _openApply(context, inquiry: true),
                  child: Text(context.tr('btn.inquiry'))),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _quranCard(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          elevation: 3,
          shadowColor: Colors.black26,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.menu_book, color: AqaColors.green, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('quran.card'),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AqaColors.green)),
                    Text(context.tr('quran.card_sub'), style: const TextStyle(fontSize: 12)),
                  ]),
                ),
                Chip(
                    label: Text(context.tr('free')),
                    backgroundColor: AqaColors.gold.withValues(alpha: 0.25),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact),
              ]),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => onGo(1), child: Text(context.tr('start_reading'))),
            ]),
          ),
        ),
      );

  Widget _quickActions(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                CircleAvatar(radius: 25, backgroundColor: AqaColors.green, child: Icon(icon, color: AqaColors.cream)),
                const SizedBox(height: 6),
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      child: Row(children: [
        item(Icons.menu_book, context.tr('qa.quran'), () => onGo(1)),
        item(Icons.school, context.tr('qa.courses'), () => onGo(2)),
        item(Icons.verified_outlined, context.tr('qa.verify'), () => showVerifyDialog(context)),
        item(Icons.login, context.tr('qa.login'), () => onGo(4)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Quran / Courses / More
class _QuranTab extends StatelessWidget {
  const _QuranTab();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('quran.title')), actions: const [LangMenuButton()]),
        body: const QuranBody(),
      );
}

class _CoursesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('courses.title')), actions: const [LangMenuButton()]),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            Text(context.tr('courses.sub'), style: const TextStyle(fontSize: 14.5, height: 1.5)),
            const SizedBox(height: 14),
            Card(
              color: AqaColors.green,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr('fees.admission'),
                      style: const TextStyle(color: AqaColors.gold, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 10),
                  Text(context.tr('batch.title'),
                      style: const TextStyle(color: AqaColors.cream, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('• ${context.tr('batch.half')}', style: const TextStyle(color: AqaColors.cream)),
                  Text('• ${context.tr('batch.full')}', style: const TextStyle(color: AqaColors.cream)),
                  const SizedBox(height: 6),
                  Text(context.tr('batch.same'),
                      style: TextStyle(color: AqaColors.cream.withValues(alpha: 0.85), fontSize: 12.5)),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            for (final c in academyCourses)
              Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  iconColor: AqaColors.gold,
                  collapsedIconColor: AqaColors.gold,
                  leading: Icon(c.icon, color: AqaColors.gold),
                  title: Text(pick(context, c.name),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AqaColors.green)),
                  subtitle: Text('₹${c.fee} ${context.tr('fees.month')}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF9A6B1C))),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pick(context, c.desc), style: const TextStyle(height: 1.5)),
                    const SizedBox(height: 8),
                    for (final p in c.points[context.lang.index])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Icon(Icons.circle, size: 7, color: AqaColors.gold)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(p)),
                        ]),
                      ),
                    const SizedBox(height: 14),
                    FilledButton(
                        style: _goldStyle(),
                        onPressed: () => _openApply(context, courseId: c.id),
                        child: Text(context.tr('btn.apply_course'))),
                    const SizedBox(height: 8),
                    OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: () => _openApply(context, demo: true, courseId: c.id),
                        child: Text(context.tr('btn.demo'))),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _MoreTab extends StatelessWidget {
  const _MoreTab({required this.loginEnabled});
  final bool loginEnabled;

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, VoidCallback onTap) => Card(
          child: ListTile(
            leading: Icon(icon, color: AqaColors.green),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.chevron_right),
            onTap: onTap,
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('nav.more')), actions: const [LangMenuButton()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Center(child: Image.asset('assets/logo.png', height: 110)),
          const SizedBox(height: 16),
          tile(Icons.info_outline, context.tr('more.about'), () => _push(context, const AboutScreen())),
          tile(Icons.phone_outlined, context.tr('more.contact'), () => _push(context, const ContactScreen())),
          tile(Icons.verified_outlined, context.tr('more.verify'), () => showVerifyDialog(context)),
          const SizedBox(height: 14),
          if (!loginEnabled)
            Text(context.tr('more.unavailable'), textAlign: TextAlign.center)
          else ...[
            Text(context.tr('more.login'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AqaColors.green)),
            const SizedBox(height: 10),
            FilledButton.icon(
                onPressed: () => _openLogin(context, AppRole.student),
                icon: const Icon(Icons.school),
                label: Text(context.tr('more.student'))),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
                onPressed: () => _openLogin(context, AppRole.teacher),
                icon: const Icon(Icons.person),
                label: Text(context.tr('more.teacher'))),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
                onPressed: () => _openLogin(context, AppRole.admin),
                icon: const Icon(Icons.admin_panel_settings),
                label: Text(context.tr('more.admin'))),
            const SizedBox(height: 8),
            OutlinedButton.icon(
                onPressed: () => _push(context, const SignupScreen()),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(context.tr('more.register'))),
          ],
        ],
      ),
    );
  }
}

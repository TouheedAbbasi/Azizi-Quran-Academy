import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'about_screen.dart' show AboutScreen, kFounderPhoto;
import 'arch.dart';
import 'typography.dart';
import 'academy_info.dart';
import 'apply_screen.dart';
import 'certificates_screen.dart' show showVerifyDialog;
import 'contact_screen.dart';
import 'course_data.dart';
import 'l10n.dart';
import 'library_screen.dart';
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

class _PublicShellState extends State<PublicShell> with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _fade =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: 1);

  @override
  void initState() {
    super.initState();
    loginError.addListener(_showLoginError);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showLoginError());
  }

  @override
  void dispose() {
    loginError.removeListener(_showLoginError);
    _fade.dispose();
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

  void _go(int i) {
    _fade.forward(from: 0.0);
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(opacity: _fade, child: IndexedStack(index: _index, children: [
        _HomeTab(onGo: _go),
        const _QuranTab(),
        _CoursesTab(),
        const ApplyScreen(),
        _MoreTab(loginEnabled: widget.loginEnabled),
      ])),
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

// ---------------------------------------------------------------- Home
class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onGo});
  final void Function(int) onGo;

  Widget _heading(BuildContext c, String t, {VoidCallback? onMore}) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 32, 12, 10),
        child: Row(children: [
          Expanded(child: Text(t, style: display(c, 23))),
          if (onMore != null) TextButton(onPressed: onMore, child: Text(c.tr('see_all'))),
        ]),
      );

  Widget _row(IconData icon, String title, String desc) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AqaColors.gold, size: 26),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 2),
              Text(desc, style: TextStyle(color: AqaColors.ink.withValues(alpha: 0.75), height: 1.45)),
            ]),
          ),
        ]),
      );

  Widget _hero(BuildContext context, double w) => ArchBox(
        width: w,
        height: w * 1.3,
        child: Padding(
          padding: EdgeInsets.fromLTRB(26, w * 0.30, 26, 22),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: quranText(27, color: AqaColors.gold)),
              const SizedBox(height: 12),
              Container(width: 44, height: 2, color: AqaColors.gold),
              const SizedBox(height: 16),
              Text(context.tr('app.name'),
                  textAlign: TextAlign.center, style: display(context, 30, color: AqaColors.cream)),
              const SizedBox(height: 10),
              Text(context.tr('tagline'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AqaColors.cream.withValues(alpha: 0.78), fontSize: 12.5, height: 1.5)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final archW = math.min(mq.size.width - 48, 340.0);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ListView(
        padding: EdgeInsets.only(top: mq.padding.top + 8, bottom: 96),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(alignment: AlignmentDirectional.centerEnd, child: LangPill(onDark: false)),
          ),
          const SizedBox(height: 14),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: mq.disableAnimations ? Duration.zero : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (c, v, child) =>
                  Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: child)),
              child: _hero(context, archW),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
            child: Text(context.tr('hero.text'),
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 15.5, height: 1.6)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Column(children: [
                  FilledButton(
                    style: _goldStyle(),
                    onPressed: () => _openApply(context),
                    child: Text(context.tr('btn.admission'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Expanded(
                        child: TextButton(
                            onPressed: () => _openApply(context, demo: true),
                            child: Text(context.tr('btn.demo'), textAlign: TextAlign.center))),
                    Expanded(
                        child: TextButton(
                            onPressed: () => _openApply(context, inquiry: true),
                            child: Text(context.tr('btn.inquiry'), textAlign: TextAlign.center))),
                  ]),
                ]),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 30),
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            decoration: BoxDecoration(
              color: AqaColors.goldTint,
              border: Border.symmetric(horizontal: BorderSide(color: AqaColors.gold.withValues(alpha: 0.55))),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(context.tr('quran.card'), style: display(context, 26))),
                Text(context.tr('free'),
                    style: const TextStyle(color: AqaColors.goldDark, fontWeight: FontWeight.w700, fontSize: 15)),
              ]),
              const SizedBox(height: 4),
              Text(context.tr('quran.card_sub'), style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => onGo(1), child: Text(context.tr('start_reading'))),
            ]),
          ),
          _heading(context, context.tr('sec.features')),
          _row(Icons.videocam_outlined, context.tr('f1.t'), context.tr('f1.d')),
          const Divider(indent: 62, endIndent: 20),
          _row(Icons.record_voice_over_outlined, context.tr('f2.t'), context.tr('f2.d')),
          const Divider(indent: 62, endIndent: 20),
          _row(Icons.route_outlined, context.tr('f3.t'), context.tr('f3.d')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
              decoration: const BoxDecoration(
                  border: BorderDirectional(start: BorderSide(color: AqaColors.gold, width: 3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('reminder.t'), style: display(context, 18, color: AqaColors.goldDark)),
                const SizedBox(height: 4),
                Text(context.tr('reminder.d'), style: const TextStyle(fontSize: 15.5, height: 1.5)),
              ]),
            ),
          ),
          _heading(context, context.tr('how.title')),
          for (var i = 1; i <= 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(
                    width: 34,
                    child: Column(children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, border: Border.all(color: AqaColors.gold, width: 1.5)),
                        child: Text('$i', style: display(context, 16, color: AqaColors.goldDark)),
                      ),
                      if (i < 3)
                        Expanded(child: Container(width: 1.5, color: AqaColors.gold.withValues(alpha: 0.45))),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 5, bottom: i < 3 ? 24 : 0),
                      child: Text(context.tr('how.$i'), style: const TextStyle(fontSize: 16, height: 1.4)),
                    ),
                  ),
                ]),
              ),
            ),
          _heading(context, context.tr('faq.title')),
          const Divider(),
          for (var i = 1; i <= 3; i++) ...[
            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 20),
              iconColor: AqaColors.gold,
              collapsedIconColor: AqaColors.gold,
              title: Text(context.tr('faq.${i}q'), style: const TextStyle(fontWeight: FontWeight.w600)),
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(context.tr('faq.${i}a'), style: const TextStyle(height: 1.55))],
            ),
            const Divider(),
          ],
          _heading(context, context.tr('courses.title'), onMore: () => onGo(2)),
          const Divider(),
          for (final c in academyCourses) ...[
            InkWell(
              onTap: () => onGo(2),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(children: [
                  Expanded(child: Text(pick(context, c.name), style: display(context, 18))),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('₹${c.fee}', style: display(context, 19, color: AqaColors.goldDark)),
                    Text(context.tr('fees.month'), style: const TextStyle(fontSize: 11.5)),
                  ]),
                ]),
              ),
            ),
            const Divider(),
          ],
          BooksPreview(onMore: () => _push(context, const LibraryScreen())),
          _heading(context, context.tr('meet.teacher')),
          InkWell(
            onTap: () => _push(context, const AboutScreen()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                ArchBox(
                  width: 88,
                  height: 112,
                  fill: AqaColors.cream,
                  inset: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: ClipPath(
                      clipper: const ArchClipper(),
                      child: Image.asset(kFounderPhoto, fit: BoxFit.cover, alignment: Alignment.topCenter),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('t1.name'), style: display(context, 19)),
                    const SizedBox(height: 2),
                    Text(context.tr('t1.role'),
                        style: const TextStyle(color: AqaColors.goldDark, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(context.tr('read_more'), style: const TextStyle(fontSize: 13)),
                  ]),
                ),
                const Icon(Icons.chevron_right),
              ]),
            ),
          ),
          const SizedBox(height: 34),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(context.tr('free.note'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.5, color: AqaColors.ink.withValues(alpha: 0.7))),
          ),
          const SizedBox(height: 22),
          Center(child: Image.asset('assets/logo.png', height: 64)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: Text('© 2026 Azizi Quran Academy', style: TextStyle(fontSize: 12))),
          ),
        ],
      ),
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
          tile(Icons.auto_stories_outlined, context.tr('lib.title'), () => _push(context, const LibraryScreen())),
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
            OutlinedButton.icon(
                onPressed: () => _push(context, const SignupScreen()),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(context.tr('more.register'))),
            const SizedBox(height: 14),
            Center(
              child: TextButton(
                onPressed: () => _push(context, const LoginScreen(staff: true, initialRole: AppRole.teacher)),
                child: Text(context.tr('more.staff'), style: const TextStyle(fontSize: 12.5)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

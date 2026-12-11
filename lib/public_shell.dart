import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'certificates_screen.dart' show showVerifyDialog;
import 'course_data.dart';
import 'login_screen.dart';
import 'quran_screen.dart';
import 'roles.dart';
import 'signup_screen.dart';
import 'theme.dart';

/// What visitors see when they are not logged in: Home, free Quran, Courses, Account.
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
        title: const Text('Login'),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeTab(onGo: _go, loginEnabled: widget.loginEnabled),
      const _QuranTab(),
      _CoursesTab(loginEnabled: widget.loginEnabled),
      _AccountTab(loginEnabled: widget.loginEnabled),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Quran'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

void _openLogin(BuildContext c, [AppRole role = AppRole.student]) => Navigator.push(
    c, MaterialPageRoute(builder: (_) => LoginScreen(initialRole: role)));

void _openSignup(BuildContext c) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => const SignupScreen()));

// --------------------------------------------------------------------------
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

// --------------------------------------------------------------------------
class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onGo, required this.loginEnabled});
  final void Function(int) onGo;
  final bool loginEnabled;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
      padding: EdgeInsets.zero,
      children: [
        _hero(context),
        Transform.translate(offset: const Offset(0, -26), child: _quranCard(context)),
        _quickActions(context),
        _sectionTitle('Our Courses', onMore: () => onGo(2)),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: academyCourses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _CourseChip(course: academyCourses[i]),
          ),
        ),
        _sectionTitle('Why Azizi Quran Academy'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.7,
            children: const [
              _Feature(Icons.videocam_outlined, 'Live online classes'),
              _Feature(Icons.verified_user_outlined, 'Qualified teachers'),
              _Feature(Icons.workspace_premium_outlined, 'Sanad certificate'),
              _Feature(Icons.public, 'Students from anywhere'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Card(
            color: AqaColors.gold.withValues(alpha: 0.15),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: AqaColors.green),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reading the Holy Quran in this app is free for everyone. '
                      'Fees apply only for taught courses and live classes with our teachers.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (loginEnabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                FilledButton.icon(
                  onPressed: () => _openSignup(context),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Become a student'),
                ),
                TextButton(
                  onPressed: () => _openLogin(context),
                  child: const Text('Already a member? Login'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Center(child: Image.asset('assets/logo.png', height: 70)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: Text('© Azizi Quran Academy', style: TextStyle(fontSize: 12))),
        ),
      ],
    ),
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 24, 20, 56),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AqaColors.green, AqaColors.greenDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _PatternPainter(AqaColors.gold.withValues(alpha: 0.14))),
          ),
          Column(
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AqaColors.cream,
                  border: Border.all(color: AqaColors.gold, width: 3),
                ),
                child: ClipOval(child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover)),
              ),
              const SizedBox(height: 14),
              const Text('Azizi Quran Academy',
                  style: TextStyle(
                      color: AqaColors.cream, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              const SizedBox(height: 4),
              const Text('Learn · Recite · Practice · Excel',
                  style: TextStyle(color: AqaColors.gold, fontSize: 13, letterSpacing: 1.2)),
              const SizedBox(height: 14),
              const Text('بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: AqaColors.gold, fontSize: 22)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quranCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 3,
        shadowColor: Colors.black26,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book, color: AqaColors.green, size: 34),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Holy Quran',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AqaColors.green)),
                        Text('30 Paras · Colour-coded tajweed', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Chip(
                    label: const Text('FREE'),
                    backgroundColor: AqaColors.gold.withValues(alpha: 0.25),
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => onGo(1), child: const Text('Start reading')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AqaColors.green,
                    child: Icon(icon, color: AqaColors.cream),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Row(
        children: [
          item(Icons.menu_book, 'Quran', () => onGo(1)),
          item(Icons.school, 'Courses', () => onGo(2)),
          item(Icons.verified_outlined, 'Verify', () => showVerifyDialog(context)),
          item(Icons.login, 'Login', () => loginEnabled ? _openLogin(context) : onGo(3)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t, {VoidCallback? onMore}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: Text(t,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AqaColors.green)),
            ),
            if (onMore != null) TextButton(onPressed: onMore, child: const Text('See all')),
          ],
        ),
      );
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AqaColors.gold, size: 28),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

void _showCourse(BuildContext context, Course c) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AqaColors.cream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(c.icon, size: 40, color: AqaColors.gold),
          const SizedBox(height: 10),
          Text(c.urdu,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AqaColors.green)),
          Text(c.english, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 12),
          Text(c.description, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          const Text('Taught online by qualified teachers · Fees apply',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _openSignup(context);
            },
            child: const Text('Register to join'),
          ),
        ],
      ),
    ),
  );
}

class _CourseChip extends StatelessWidget {
  const _CourseChip({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showCourse(context, course),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(course.icon, color: AqaColors.gold, size: 30),
                  const SizedBox(height: 10),
                  Text(course.urdu,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AqaColors.green)),
                  const SizedBox(height: 6),
                  Text(course.english,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      );
}

// --------------------------------------------------------------------------
class _QuranTab extends StatelessWidget {
  const _QuranTab();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Holy Quran')),
        body: const QuranBody(),
      );
}

class _CoursesTab extends StatelessWidget {
  const _CoursesTab({required this.loginEnabled});
  final bool loginEnabled;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Courses')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final c in academyCourses)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: AqaColors.green,
                    child: Icon(c.icon, color: AqaColors.cream),
                  ),
                  title: Text(c.urdu,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.start,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AqaColors.green)),
                  subtitle: Text('${c.english}\n${c.description}'),
                  isThreeLine: true,
                  onTap: () => _showCourse(context, c),
                ),
              ),
            const SizedBox(height: 8),
            const Text('Courses are taught online by qualified teachers. Fees apply for classes; Quran reading is free.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
            if (loginEnabled) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: () => _openSignup(context), child: const Text('Register as student')),
            ],
          ],
        ),
      );
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.loginEnabled});
  final bool loginEnabled;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Account')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: Image.asset('assets/logo.png', height: 120)),
            const SizedBox(height: 20),
            if (!loginEnabled)
              const Text('Login is not available in this build.', textAlign: TextAlign.center)
            else ...[
              const Text('Login to your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AqaColors.green)),
              const SizedBox(height: 14),
              FilledButton.icon(
                  onPressed: () => _openLogin(context, AppRole.student),
                  icon: const Icon(Icons.school),
                  label: const Text('Student login')),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                  onPressed: () => _openLogin(context, AppRole.teacher),
                  icon: const Icon(Icons.person),
                  label: const Text('Teacher login')),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                  onPressed: () => _openLogin(context, AppRole.admin),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Admin login')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                  onPressed: () => _openSignup(context),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('New student? Register here')),
            ],
            const SizedBox(height: 10),
            TextButton.icon(
                onPressed: () => showVerifyDialog(context),
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verify a certificate')),
          ],
        ),
      );
}

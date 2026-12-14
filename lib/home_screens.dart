import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'push.dart';
import 'roles.dart';
import 'util.dart';
import 'motion.dart';
import 'academy_info.dart';
import 'typography.dart';
import 'theme.dart';
import 'management_screens.dart';
import 'study_material_screen.dart';
import 'approvals_screen.dart';
import 'users_screen.dart';
import 'applications_screen.dart';
import 'attendance_screen.dart';
import 'enrollment_screen.dart';
import 'fees_screen.dart';
import 'live_classes_screen.dart';
import 'certificates_screen.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'quran_screen.dart';

class _Item {
  const _Item(this.title, this.icon, this.phase);
  final String title;
  final IconData icon;
  final int phase;
}

const _adminItems = [
  _Item('Quran Majeed', Icons.menu_book, 0),
  _Item('Users', Icons.manage_accounts_outlined, 5),
  _Item('Applications', Icons.inbox_outlined, 6),
  _Item('Students', Icons.school_outlined, 2),
  _Item('Teachers', Icons.person_outline, 2),
  _Item('Courses & Batches', Icons.menu_book_outlined, 2),
  _Item('Enrollment', Icons.group_add_outlined, 3),
  _Item('Attendance', Icons.fact_check_outlined, 3),
  _Item('Fees', Icons.payments_outlined, 3),
  _Item('Study Material', Icons.picture_as_pdf_outlined, 4),
  _Item('Certificates', Icons.workspace_premium_outlined, 5),
  _Item('Notifications', Icons.notifications_none, 5),
  _Item('Reports', Icons.bar_chart_outlined, 5),
  _Item('Live Classes', Icons.videocam_outlined, 6),
  _Item('Backup', Icons.cloud_upload_outlined, 7),
];

const _teacherItems = [
  _Item('Quran Majeed', Icons.menu_book, 0),
  _Item('My Batches', Icons.groups_outlined, 2),
  _Item('Attendance', Icons.fact_check_outlined, 3),
  _Item('Study Material', Icons.picture_as_pdf_outlined, 4),
  _Item('Notifications', Icons.notifications_none, 5),
  _Item('Live Classes', Icons.videocam_outlined, 6),
];

const _studentItems = [
  _Item('Quran Majeed', Icons.menu_book, 0),
  _Item('My Courses', Icons.menu_book_outlined, 2),
  _Item('Attendance', Icons.fact_check_outlined, 3),
  _Item('Fees', Icons.payments_outlined, 3),
  _Item('Quran & Books', Icons.picture_as_pdf_outlined, 4),
  _Item('Certificates', Icons.workspace_premium_outlined, 5),
  _Item('Notifications', Icons.notifications_none, 5),
  _Item('Live Classes', Icons.videocam_outlined, 6),
];

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.name, required this.role});
  final String name;
  final AppRole role;

  List<_Item> get _items => switch (role) {
        AppRole.admin => _adminItems,
        AppRole.teacher => _teacherItems,
        AppRole.student => _studentItems,
      };

  Widget? _page(_Item item) => switch (item.title) {
        'Users' => const UsersScreen(),
        'Approvals' => const ApprovalsScreen(),
        'Applications' => const ApplicationsScreen(),
        'Certificates' => CertificatesScreen(role: role),
        'Notifications' => NotificationsScreen(role: role),
        'Quran Majeed' => const QuranScreen(),
        'Live Classes' => LiveClassesScreen(role: role),
        'Reports' => const ReportsScreen(),
        'Enrollment' => const EnrollmentScreen(),
        'Attendance' => AttendanceScreen(role: role),
        'Fees' => FeesScreen(role: role),
        _ => switch (item.phase) {
            2 => ManagementHub(role: role),
            4 => StudyMaterialScreen(role: role),
            _ => null,
          },
      };

  List<(String, List<String>)> get _groups => switch (role) {
        AppRole.admin => const [
            ('grp.people', ['Users', 'Students', 'Teachers', 'Enrollment', 'Applications']),
            ('grp.academics', ['Courses & Batches', 'Attendance', 'Live Classes', 'Study Material', 'Certificates']),
            ('grp.money', ['Fees', 'Reports']),
            ('grp.updates', ['Notifications', 'Backup']),
          ],
        AppRole.teacher => const [
            ('grp.teaching', ['Attendance', 'Live Classes', 'My Batches', 'Study Material']),
            ('grp.updates', ['Notifications']),
          ],
        AppRole.student => const [
            ('grp.learn', ['My Courses', 'Quran & Books', 'Live Classes']),
            ('grp.progress', ['Attendance', 'Certificates', 'Fees']),
            ('grp.updates', ['Notifications']),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final all = _items;
    _Item? find(String t) {
      for (final i in all) {
        if (i.title == t) return i;
      }
      return null;
    }

    final quran = find('Quran Majeed');
    var n = 0;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _header(context),
            if (role == AppRole.admin) const _AdminStats(),
            const _NextClass(),
            if (quran != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Appear(index: n++, child: _wideTile(context, quran)),
              ),
            for (final g in _groups) ...[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 26, 20, 10),
                child: Text(context.tr(g.$1), style: display(context, 20)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: [
                    for (final t in g.$2)
                      if (find(t) != null) Appear(index: n++, child: _tile(context, find(t)!)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 34),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 8, 18),
      decoration: const BoxDecoration(
        color: AqaColors.green,
        border: Border(bottom: BorderSide(color: AqaColors.gold, width: 3)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AqaColors.cream, border: Border.all(color: AqaColors.gold, width: 2)),
            child: ClipOval(child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${context.tr('greet')}  ·  ${context.tr('role.${role.name}')}',
                    style: const TextStyle(color: AqaColors.gold, fontSize: 12.5, fontWeight: FontWeight.w600)),
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: display(context, 22, color: AqaColors.cream)),
              ],
            ),
          ),
          IconTheme(data: const IconThemeData(color: AqaColors.cream), child: const LangMenuButton()),
          IconButton(
            tooltip: context.tr('logout'),
            color: AqaColors.cream,
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Push.unregister();
              await Supabase.instance.client.auth.signOut();
            },
          ),
          PopupMenuButton<String>(
            iconColor: AqaColors.cream,
            onSelected: (v) => v == 'password' ? _changePassword(context) : _deleteAccount(context),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'password', child: Text(context.tr('acct.password'))),
              if (role != AppRole.admin) PopupMenuItem(value: 'delete', child: Text(context.tr('acct.delete'))),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final pw = TextEditingController();
    final cf = TextEditingController();
    String? err;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(ctx.tr('acct.password')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: pw, obscureText: true, decoration: InputDecoration(labelText: ctx.tr('pw.new'))),
            const SizedBox(height: 10),
            TextField(controller: cf, obscureText: true, decoration: InputDecoration(labelText: ctx.tr('su.confirm'))),
            if (err != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(err!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('btn.back'))),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () async {
                if (pw.text.length < 8) {
                  setD(() => err = ctx.tr('su.err_len'));
                  return;
                }
                if (pw.text != cf.text) {
                  setD(() => err = ctx.tr('su.err_match'));
                  return;
                }
                try {
                  await Supabase.instance.client.auth.updateUser(UserAttributes(password: pw.text));
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('pw.done'))));
                  }
                } on AuthException catch (e) {
                  setD(() => err = e.message);
                } catch (e) {
                  setD(() => err = '$e');
                }
              },
              child: Text(ctx.tr('pw.save')),
            ),
          ],
        ),
      ),
    );
    pw.dispose();
    cf.dispose();
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('acct.delete')),
        content: Text(ctx.tr('acct.confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.tr('btn.back'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.tr('acct.delete'))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Supabase.instance.client.rpc('delete_my_account');
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return;
    }
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
  }

  void _open(BuildContext context, _Item item) {
    final page = _page(item);
    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${context.tr('tile.${item.title}')}: ${context.tr('soon')}')));
    }
  }

  /// The first tile (Quran) is wider: it is the heart of the app.
  Widget _wideTile(BuildContext context, _Item item) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _open(context, item),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AqaColors.goldTint,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AqaColors.gold.withValues(alpha: 0.6)),
        ),
        child: Row(children: [
          Icon(item.icon, color: AqaColors.green, size: 34),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('tile.${item.title}'), style: display(context, 21)),
              const SizedBox(height: 2),
              Text(context.tr('quran.free'), style: const TextStyle(fontSize: 13)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: AqaColors.green),
        ]),
      ),
    );
  }

  Widget _tile(BuildContext context, _Item item) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _open(context, item),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AqaColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AqaColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, color: AqaColors.green, size: 28),
            const SizedBox(height: 10),
            Text(context.tr('tile.${item.title}'),
                maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
          ],
        ),
      ),
    );
  }
}


/// Admin: three numbers that need attention.
class _AdminStats extends StatefulWidget {
  const _AdminStats();

  @override
  State<_AdminStats> createState() => _AdminStatsState();
}

class _AdminStatsState extends State<_AdminStats> {
  int? _apps;
  int? _pays;
  int? _students;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<int?> _count(String table, [String? col, Object? val]) async {
    try {
      final c = Supabase.instance.client;
      dynamic d;
      if (col == null) {
        d = await c.from(table).select('id');
      } else {
        d = await c.from(table).select('id').eq(col, val as Object);
      }
      return (d as List).length;
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final a = await _count('applications', 'status', 'new');
    final p = await _count('fee_payments', 'status', 'pending');
    final s = await _count('academy_students');
    if (!mounted) return;
    setState(() {
      _apps = a;
      _pays = p;
      _students = s;
    });
  }

  Widget _stat(String key, int? n, bool alert, VoidCallback onTap) => Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
              color: alert && (n ?? 0) > 0 ? AqaColors.goldTint : AqaColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: alert && (n ?? 0) > 0 ? AqaColors.gold : AqaColors.line),
            ),
            child: Column(children: [
              Text(n?.toString() ?? '–', style: display(context, 26)),
              const SizedBox(height: 2),
              Text(context.tr(key), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, height: 1.25)),
            ]),
          ),
        ),
      );

  void _go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) => _load());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(children: [
        _stat('stat.apps', _apps, true, () => _go(const ApplicationsScreen())),
        const SizedBox(width: 8),
        _stat('stat.pay', _pays, true, () => _go(const FeesScreen(role: AppRole.admin))),
        const SizedBox(width: 8),
        _stat('stat.students', _students, false, () => _go(const ManagementHub(role: AppRole.admin))),
      ]),
    );
  }
}

/// The next live class, for everybody who has one.
class _NextClass extends StatefulWidget {
  const _NextClass();

  @override
  State<_NextClass> createState() => _NextClassState();
}

class _NextClassState extends State<_NextClass> {
  Map<String, dynamic>? _c;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final from = DateTime.now().toUtc().subtract(const Duration(hours: 3)).toIso8601String();
      final d = await Supabase.instance.client
          .from('live_classes')
          .select('title, meet_url, starts_at, academy_batches(name)')
          .gte('starts_at', from)
          .order('starts_at')
          .limit(1);
      final list = d as List;
      if (!mounted || list.isEmpty) return;
      setState(() => _c = Map<String, dynamic>.from(list.first as Map));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return const SizedBox.shrink();
    final start = DateTime.tryParse((c['starts_at'] ?? '').toString())?.toLocal();
    final batch = ((c['academy_batches'] as Map?)?['name'] ?? '').toString();
    final when = start == null ? '' : '${ymd(start)}  ${TimeOfDay.fromDateTime(start).format(context)}';
    return Appear(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AqaColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AqaColors.gold.withValues(alpha: 0.7)),
        ),
        child: Row(children: [
          const Icon(Icons.videocam, color: AqaColors.green, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('live.next'),
                  style: const TextStyle(color: AqaColors.goldDark, fontSize: 12, fontWeight: FontWeight.w700)),
              Text((c['title'] ?? '').toString(), style: display(context, 17)),
              Text([batch, when].where((e) => e.isNotEmpty).join('  ·  '), style: const TextStyle(fontSize: 12.5)),
            ]),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 42), padding: const EdgeInsets.symmetric(horizontal: 16)),
            onPressed: () => openUrl((c['meet_url'] ?? '').toString()),
            child: Text(context.tr('live.join')),
          ),
        ]),
      ),
    );
  }
}

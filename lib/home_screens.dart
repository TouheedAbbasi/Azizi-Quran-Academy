import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'push.dart';
import 'roles.dart';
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

  static const _tints = [AqaColors.green, Color(0xFF9A6B1C), Color(0xFF2E7D6B), AqaColors.gold];

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.12,
                children: [
                  for (var i = 0; i < items.length; i++) _tile(context, items[i], _tints[i % _tints.length]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 10, 8, 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AqaColors.green, AqaColors.greenDark]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: AqaColors.cream, border: Border.all(color: AqaColors.gold, width: 2)),
            child: ClipOval(child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('greet'), style: const TextStyle(color: AqaColors.gold, fontSize: 12.5)),
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AqaColors.cream, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                      color: AqaColors.gold.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
                  child: Text(context.tr('role.${role.name}'),
                      style: const TextStyle(color: AqaColors.gold, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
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
          if (role != AppRole.admin)
            PopupMenuButton<String>(
              iconColor: AqaColors.cream,
              onSelected: (_) => _deleteAccount(context),
              itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(context.tr('acct.delete')))],
            ),
        ],
      ),
    );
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

  Widget _tile(BuildContext context, _Item item, Color tint) {
    return Card(
      elevation: 1.5,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final page = _page(item);
          if (page != null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => page));
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text('${context.tr('tile.${item.title}')}: ${context.tr('soon')}')));
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: tint.withValues(alpha: 0.14),
                child: Icon(item.icon, color: tint, size: 28),
              ),
              const SizedBox(height: 10),
              Text(context.tr('tile.${item.title}'),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
            ],
          ),
        ),
      ),
    );
  }
}

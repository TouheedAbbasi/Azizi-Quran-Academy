import 'package:flutter/material.dart';
import 'l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';
import 'management_screens.dart';
import 'study_material_screen.dart';
import 'approvals_screen.dart';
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
  _Item('Approvals', Icons.how_to_reg_outlined, 5),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app.name')),
        actions: [
          const LangMenuButton(),
          IconButton(
            tooltip: context.tr('logout'),
            icon: const Icon(Icons.logout),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Image.asset('assets/logo.png', height: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('greet'),
                            style: Theme.of(context).textTheme.bodyMedium),
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(context.tr('role.${role.name}')),
                          backgroundColor: AqaColors.gold.withValues(alpha: 0.2),
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              for (final item in _items)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      final Widget? page = switch (item.title) {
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
                      if (page != null) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text('${context.tr('tile.${item.title}')}: ${context.tr('soon')}'),
                          ));
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 34, color: AqaColors.green),
                        const SizedBox(height: 8),
                        Text(context.tr('tile.${item.title}'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

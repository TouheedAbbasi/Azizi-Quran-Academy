import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'roles.dart';
import 'theme.dart';
import 'management_screens.dart';
import 'study_material_screen.dart';

class _Item {
  const _Item(this.title, this.icon, this.phase);
  final String title;
  final IconData icon;
  final int phase;
}

const _adminItems = [
  _Item('Students', Icons.school_outlined, 2),
  _Item('Teachers', Icons.person_outline, 2),
  _Item('Courses & Batches', Icons.menu_book_outlined, 2),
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
  _Item('My Batches', Icons.groups_outlined, 2),
  _Item('Attendance', Icons.fact_check_outlined, 3),
  _Item('Study Material', Icons.picture_as_pdf_outlined, 4),
  _Item('Notifications', Icons.notifications_none, 5),
  _Item('Live Classes', Icons.videocam_outlined, 6),
];

const _studentItems = [
  _Item('My Courses', Icons.menu_book_outlined, 2),
  _Item('Attendance', Icons.fact_check_outlined, 3),
  _Item('Fees', Icons.payments_outlined, 3),
  _Item('Quran & Books', Icons.picture_as_pdf_outlined, 4),
  _Item('Certificates', Icons.workspace_premium_outlined, 5),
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
        title: const Text('Azizi Quran Academy'),
        actions: [
          IconButton(
            tooltip: 'Log out',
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
                        Text('Assalamu Alaikum',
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
                          label: Text(roleLabel(role)),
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
                      if (item.phase == 2) {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ManagementHub(role: role),
                        ));
                      } else if (item.phase == 4) {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => StudyMaterialScreen(role: role),
                        ));
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text('${item.title}: coming in Phase ${item.phase}'),
                          ));
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 34, color: AqaColors.green),
                        const SizedBox(height: 8),
                        Text(item.title,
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

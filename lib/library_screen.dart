import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'l10n.dart';
import 'login_screen.dart';
import 'motion.dart';
import 'signup_screen.dart';
import 'theme.dart';
import 'typography.dart';

Future<List<Map<String, dynamic>>> fetchBooks() async {
  try {
    final d = await Supabase.instance.client
        .from('academy_materials')
        .select('title, description')
        .eq('category', 'course_material')
        .eq('is_published', true)
        .order('sort_order');
    return List<Map<String, dynamic>>.from(d as List);
  } catch (_) {
    return [];
  }
}

void showBooksLoginDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr('lib.read')),
      content: Text(ctx.tr('lib.login')),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
          },
          child: Text(ctx.tr('more.register')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
          },
          child: Text(ctx.tr('more.student')),
        ),
      ],
    ),
  );
}

Widget bookRow(BuildContext context, Map<String, dynamic> b, int i) => Appear(
      index: i,
      child: InkWell(
        onTap: () => showBooksLoginDialog(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(children: [
            const Icon(Icons.auto_stories_outlined, color: AqaColors.gold, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text((b['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                if ((b['description'] ?? '').toString().isNotEmpty)
                  Text((b['description'] ?? '').toString(),
                      style: const TextStyle(fontFamily: 'NotoNaskh', fontSize: 15, height: 1.7)),
              ]),
            ),
            const Icon(Icons.lock_outline, size: 18),
          ]),
        ),
      ),
    );

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('lib.title')), actions: const [LangMenuButton()]),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchBooks(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final books = snap.data ?? [];
          if (books.isEmpty) return Center(child: Text(context.tr('lib.empty')));
          return ListView(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(context.tr('lib.login'), style: const TextStyle(height: 1.5)),
            ),
            const Divider(),
            for (var i = 0; i < books.length; i++) ...[bookRow(context, books[i], i), const Divider()],
          ]);
        },
      ),
    );
  }
}

/// Home section: the first few books.
class BooksPreview extends StatelessWidget {
  const BooksPreview({super.key, required this.onMore});
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: fetchBooks(),
      builder: (context, snap) {
        final books = snap.data ?? [];
        if (books.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 32, 12, 10),
            child: Row(children: [
              Expanded(child: Text(context.tr('lib.title'), style: display(context, 23))),
              TextButton(onPressed: onMore, child: Text(context.tr('see_all'))),
            ]),
          ),
          const Divider(),
          for (var i = 0; i < books.length && i < 4; i++) ...[bookRow(context, books[i], i), const Divider()],
        ]);
      },
    );
  }
}

import 'package:flutter/material.dart';

import 'examples/complex_page.dart';
import 'examples/guideline_chain_page.dart';
import 'examples/login_page.dart';
import 'examples/product_list_page.dart';
import 'examples/scroll_page.dart';

void main() {
  runApp(const ConstraintLayoutDemoApp());
}

class ConstraintLayoutDemoApp extends StatelessWidget {
  const ConstraintLayoutDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter ConstraintLayout',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const _DemoHome(),
    );
  }
}

class _DemoHome extends StatelessWidget {
  const _DemoHome();

  static const _pages = [
    _PageEntry(
      title: 'Product Shop',
      icon: Icons.storefront_outlined,
      description:
          'Full e-commerce UI — filter bar via spread chain, grid cards with '
          'zIndex badges, guideline image split, sibling centering, and '
          'bottomToBottom cart button. Tap a card for the detail page.',
      page: ProductListPage(),
    ),
    _PageEntry(
      title: 'Login Page',
      icon: Icons.lock_outline,
      description:
          'Classic login form — parent/sibling anchors, full-width inputs '
          'via matchConstraint, end-aligned "Forgot?" button.',
      page: LoginPage(),
    ),
    _PageEntry(
      title: 'Scrollable Profile',
      icon: Icons.person_outline,
      description:
          'SingleChildScrollView + wrap-content height. Two-column form '
          'layout via a vertical Guideline at 38%.',
      page: ScrollPage(),
    ),
    _PageEntry(
      title: 'Product Card',
      icon: Icons.shopping_bag_outlined,
      description:
          'Overlapping zIndex layers, aspect-ratio thumbnail, sibling '
          'vertical centering, bias dots demo, chain demo.',
      page: ComplexPage(),
    ),
    _PageEntry(
      title: 'Guideline + Chain',
      icon: Icons.grid_view_outlined,
      description:
          'Vertical guideline for form column alignment + horizontal packed '
          'chain for a centered button group.',
      page: GuidelineChainPage(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter ConstraintLayout'),
        backgroundColor: theme.colorScheme.inversePrimary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _pages.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final entry = _pages[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(entry.icon, color: theme.colorScheme.primary),
              ),
              title: Text(entry.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                entry.description,
                style: TextStyle(
                    color: Colors.grey[600], fontSize: 12, height: 1.4),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => entry.page),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PageEntry {
  const _PageEntry({
    required this.title,
    required this.icon,
    required this.description,
    required this.page,
  });

  final String title;
  final IconData icon;
  final String description;
  final Widget page;
}

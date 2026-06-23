import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/router/app_router.dart';
import '../../core/extensions/theme_extensions.dart';

class _Cat {
  final String name;
  final IconData icon;
  final Color color;
  final int count;
  const _Cat(this.name, this.icon, this.color, this.count);
}

const _cats = [
  _Cat('Fashion', Icons.checkroom_outlined, Color(0xFF6C5CE7), 128),
  _Cat('Electronics', Icons.devices_outlined, Color(0xFF00B894), 86),
  _Cat('Home & Garden', Icons.home_outlined, Color(0xFFE17055), 203),
  _Cat('Sports', Icons.sports_soccer, Color(0xFF0984E3), 94),
  _Cat('Beauty', Icons.face_retouching_natural, Color(0xFFE84393), 67),
  _Cat('Books', Icons.menu_book_outlined, Color(0xFFFDAA15), 312),
  _Cat('Toys', Icons.toys_outlined, Color(0xFF00CEC9), 156),
  _Cat('Automotive', Icons.directions_car_outlined, Color(0xFF636E72), 43),
  _Cat('Health', Icons.health_and_safety_outlined, Color(0xFF55EFC4), 89),
  _Cat('Food & Drink', Icons.restaurant_outlined, Color(0xFFFF7675), 71),
];

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _search = TextEditingController();
  List<_Cat> _visible = _cats;

  void _filter(String q) {
    setState(() {
      _visible = q.isEmpty
          ? _cats
          : _cats.where((c) => c.name.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Categories'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _search,
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _search.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _search.clear();
                          _filter('');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: _visible.isEmpty
          ? const Center(child: Text('No categories found'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _visible.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, i) => _CatCard(cat: _visible[i]),
            ),
    );
  }
}

class _CatCard extends StatelessWidget {
  const _CatCard({required this.cat});
  final _Cat cat;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.products),
      child: Container(
        decoration: BoxDecoration(
          color: cat.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cat.color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(cat.icon, color: cat.color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              cat.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text('${cat.count} products',
                style: TextStyle(
                    fontSize: 11, color: context.textSecondaryColor)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_view.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, this.service});

  final MealApiService? service;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final MealApiService _service = widget.service ?? MealApiService();
  late Future<List<Category>> _future = _service.getCategories();
  String _query = '';

  void _reload() {
    setState(() {
      _future = _service.getCategories();
    });
  }

  void _openMeals(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealsScreen(category: category.name, service: _service),
      ),
    );
  }

  void _openRandom() {
    Navigator.push(
      context,
      MaterialPageRoute(
        // Без mealId екранот вчитува рандом рецепт.
        builder: (_) => MealDetailScreen(service: _service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Рандом рецепт на денот',
            onPressed: _openRandom,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категорија...',
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) return ErrorView(onRetry: _reload);

                final categories = snapshot.data!
                    .where((c) =>
                        c.name.toLowerCase().contains(_query.toLowerCase()))
                    .toList();
                if (categories.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }
                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) => CategoryCard(
                    category: categories[index],
                    onTap: () => _openMeals(categories[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

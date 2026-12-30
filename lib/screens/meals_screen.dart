import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key, required this.category, required this.service});

  final String category;
  final MealApiService service;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _future = _load();
  String _query = '';
  Timer? _debounce;

  Future<List<Meal>> _load() => _query.isEmpty
      ? widget.service.getMealsByCategory(widget.category)
      : widget.service.searchMeals(_query, widget.category);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Се чека 400 ms по последната буква, за да нема повик за секоја буква.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = value.trim();
      _reload();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _openDetail(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MealDetailScreen(mealId: meal.id, service: widget.service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај јадење...',
            onChanged: _onSearchChanged,
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) return ErrorView(onRetry: _reload);

                final meals = snapshot.data!;
                if (meals.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (context, index) => MealCard(
                    meal: meals[index],
                    onTap: () => _openDetail(meals[index]),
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

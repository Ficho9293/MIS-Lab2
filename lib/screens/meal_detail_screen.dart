import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/meal_api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/ingredient_list.dart';
import '../widgets/network_photo.dart';

/// Детален рецепт. Ако [mealId] е null, се прикажува рандом рецепт.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({super.key, this.mealId, required this.service});

  final String? mealId;
  final MealApiService service;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<MealDetail> _future = _load();

  Future<MealDetail> _load() {
    final id = widget.mealId;
    return id == null
        ? widget.service.getRandomMeal()
        : widget.service.getMealById(id);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openYoutube(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Линкот не може да се отвори')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Рецепт на денот' : 'Рецепт'),
      ),
      body: FutureBuilder<MealDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return ErrorView(onRetry: _reload);
          return _buildRecipe(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _buildRecipe(BuildContext context, MealDetail meal) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(height: 260, child: NetworkPhoto(url: meal.imageUrl)),
        ),
        const SizedBox(height: 16),
        Text(meal.name, style: textTheme.headlineSmall),
        const SizedBox(height: 24),
        Text('Состојки', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        IngredientList(ingredients: meal.ingredients),
        const SizedBox(height: 24),
        Text('Инструкции', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(meal.instructions, style: textTheme.bodyLarge),
        if (meal.youtubeUrl != null) ...[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _openYoutube(meal.youtubeUrl!),
            icon: const Icon(Icons.play_circle),
            label: const Text('Гледај на YouTube'),
          ),
        ],
      ],
    );
  }
}

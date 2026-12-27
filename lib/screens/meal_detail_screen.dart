import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  // If there is no id, a random recipe is shown
  final String? mealId;

  const MealDetailScreen({super.key, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService apiService = ApiService();

  late Future<MealDetail> mealFuture;

  @override
  void initState() {
    super.initState();
    final id = widget.mealId;
    if (id == null) {
      mealFuture = apiService.getRandomMeal();
    } else {
      mealFuture = apiService.getMealDetail(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Random recipe' : 'Recipe'),
      ),
      body: FutureBuilder<MealDetail>(
        future: mealFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load the recipe.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return buildRecipe(snapshot.data!);
        },
      ),
    );
  }

  Widget buildRecipe(MealDetail meal) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            meal.image,
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.broken_image)),
          ),
          const SizedBox(height: 16),
          Text(meal.name, style: textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text('Ingredients', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final ingredient in meal.ingredients) Text('• $ingredient'),
          const SizedBox(height: 16),
          Text('Instructions', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(meal.instructions),
          const SizedBox(height: 16),
          if (meal.youtubeUrl.isNotEmpty)
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Watch on YouTube'),
              onPressed: () {
                launchUrl(
                  Uri.parse(meal.youtubeUrl),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
        ],
      ),
    );
  }
}

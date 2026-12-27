import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService apiService = ApiService();

  List<Meal> allMeals = [];
  List<Meal> shownMeals = [];
  bool isLoading = true;
  bool hasError = false;
  String query = '';

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  Future<void> loadMeals() async {
    try {
      final meals = await apiService.getMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() {
        allMeals = meals;
        shownMeals = meals;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> search(String value) async {
    final text = value.trim().toLowerCase();
    query = text;

    if (text.isEmpty) {
      setState(() {
        shownMeals = allMeals;
      });
      return;
    }

    List<Meal> found = [];
    try {
      found = await apiService.searchMeals(text);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Online search failed.')));
    }

    // Ignore the result if the user typed something else in the meantime
    if (!mounted || text != query) return;

    // The API searches all categories and returns at most 25 meals,
    // so we keep only this category and also check the names ourselves.
    final foundIds = found.map((meal) => meal.id).toSet();
    setState(() {
      shownMeals = allMeals
          .where(
            (meal) =>
                foundIds.contains(meal.id) ||
                meal.name.toLowerCase().contains(text),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (hasError) {
      return const Center(child: Text('Could not load meals.'));
    }

    return Column(
      children: [
        SearchField(label: 'Search meals', onChanged: search),
        Expanded(
          child: shownMeals.isEmpty
              ? const Center(child: Text('No meals found.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: shownMeals.length,
                  itemBuilder: (context, index) {
                    return MealCard(meal: shownMeals[index]);
                  },
                ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Category>> categoriesFuture;
  String query = '';

  @override
  void initState() {
    super.initState();
    categoriesFuture = apiService.getCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MealDetailScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Category>>(
        future: categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load categories.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = snapshot.data!
              .where((c) => c.name.toLowerCase().contains(query))
              .toList();

          return Column(
            children: [
              SearchField(
                label: 'Search categories',
                onChanged: (value) {
                  setState(() {
                    query = value.trim().toLowerCase();
                  });
                },
              ),
              Expanded(
                child: categories.isEmpty
                    ? const Center(child: Text('No categories found.'))
                    : ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          return CategoryCard(category: categories[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

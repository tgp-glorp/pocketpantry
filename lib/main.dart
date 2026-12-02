import 'package:material_ui/material_ui.dart';

import 'package:pocketpantry/objects/food.dart';
import 'package:pocketpantry/Views/addFoodView.dart';
import 'package:pocketpantry/Views/FoodDetailsView.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

void main() {
  runApp(const PocketPantry());
}

class PocketPantry extends StatelessWidget {
  const PocketPantry({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<Food> foodStored = [];
  bool isLoading = true;

  static const String storageKey = 'foods';

  void sortFood() {
    foodStored.sort((a, b) {
      int nameComparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());

      if (nameComparison != 0) {
        return nameComparison;
      }

      return a.getDaysLeft().compareTo(b.getDaysLeft());
    });
  }

  Color getStatusColor(Food food) {
    switch (food.getStatus()) {
      case "Expired":
        return Colors.red;
      case "Soon":
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  Future<void> saveFoods() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedFoods = jsonEncode(
      foodStored.map((food) => food.toMap()).toList(),
    );

    await prefs.setString(storageKey, encodedFoods);
  }

  Future<void> loadFoods() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedFoods = prefs.getString(storageKey);

      if (savedFoods != null) {
        final List<dynamic> decodedFoods = jsonDecode(savedFoods);

        foodStored = decodedFoods.map((item) {
          return Food.fromMap(Map<String, dynamic>.from(item));
        }).toList();
      }

      sortFood();
    } catch (e) {
      debugPrint('Error loading foods: $e');
      foodStored = [];
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> addFood() async {
    final newFood = await Navigator.push<Food>(
      context,
      MaterialPageRoute(builder: (context) => AddFoodView()),
    );
    if(!mounted){
      return;
    }
    if (newFood != null) {
      setState(() {
        foodStored.add(newFood);
        sortFood();
      });
      await saveFoods();
    }
  }

  Future<void> openFoodDetails(Food food) async {
    final shouldDelete = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => FoodDetailsView(food: food)),
    );

    if (!mounted) return;

    if (shouldDelete == true) {
      setState(() {
        foodStored.remove(food);
      });
    } else {
      setState(() {
        sortFood();
      });
    }
    await saveFoods();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: Text(
          "PocketPantry (${foodStored.length})",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : foodStored.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.kitchen_outlined,
                    size: 75,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Your pantry is empty.",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Add some food to get started!",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: foodStored.length,
              itemBuilder: (context, index) {
                final food = foodStored[index];
                final statusColor = getStatusColor(food);

                return Card(
                  color: Colors.white,
                  elevation: 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),

                    leading: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fastfood_outlined,
                        color: Color(0xFF388E3C),
                      ),
                    ),

                    title: Text(
                      food.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        "${food.getExpiryText()} · ${food.storageLocation}",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        food.getStatus(),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    onTap: () {
                      openFoodDetails(food);
                    },
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ? null : addFood,
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:pocketpantry/objects/food.dart';
import 'package:pocketpantry/Views/addFoodView.dart';
void main() {
  runApp(const PocketPantry());
}

class PocketPantry extends StatelessWidget {
  const PocketPantry({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "PocketPantry",
      home: HomeScreen(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  
  List<Food> foodStored = [
    Food(
      name: "Milk",
      expiryDate: DateTime.now().add(const Duration(days: 2)),
      storageLocation: "Fridge",
    ),
    Food(
      name: "Bread",
      expiryDate: DateTime.now().add(const Duration(days: 5)),
      storageLocation: "Pantry",
    ),
    Food(
      name: "Yogurt",
      expiryDate: DateTime.now().subtract(const Duration(days: 1)),
      storageLocation: "Fridge",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("PocketPantry")),
      body: foodStored.isEmpty
          ? Center(
              child: Text(
                "Your pantry is empty",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: foodStored.length,
              itemBuilder: (context, index) {
                Food food = foodStored[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: ListTile(
                    title: Text(food.name),
                    subtitle: Text(
                      "${food.getExpiryText()} -${food.storageLocation}",
                    ),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: food.getStatus() == "Expired"
                            ? Colors.red.shade200
                            : food.getStatus() == "OK"
                            ? Colors.green.shade200
                            : Colors.orange.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        food.getStatus(),
                        style: TextStyle(
                          color: food.getStatus() == "Expired"
                              ? Colors.red.shade900
                              : food.getStatus() == "OK"
                              ? Colors.green.shade900
                              : Colors.orange.shade900,
                        ),
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newFood=await
          Navigator.push<Food>(context, 
          MaterialPageRoute(builder: (context)=>const AddFoodView()));

          if(newFood!=null){
            setState(() {
              foodStored.add(newFood);
            });
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

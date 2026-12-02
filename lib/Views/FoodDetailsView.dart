
import 'package:material_ui/material_ui.dart';
import 'package:pocketpantry/objects/food.dart';
import 'package:pocketpantry/Views/addFoodView.dart';

class FoodDetailsView extends StatefulWidget {
  final Food food;

  const FoodDetailsView({super.key, required this.food});

  @override
  State<FoodDetailsView> createState() => FoodDetailsViewState();
}

class FoodDetailsViewState extends State<FoodDetailsView> {
  Future<void> deleteFood(BuildContext context) async {
    final deleteCheck = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete ${widget.food.name}?"),
        content: const Text("Are you sure you want to delete this item?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (deleteCheck == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${widget.food.ID}"),
            const SizedBox(height: 12),

            Text(
              widget.food.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),

            Text(
              "Expiry date: ${widget.food.expiryDate.day}/${widget.food.expiryDate.month}/${widget.food.expiryDate.year}",
            ),
            const SizedBox(height: 12),

            Text(widget.food.getExpiryText()),
            const SizedBox(height: 12),

            Text("Status: ${widget.food.getStatus()}"),
            const SizedBox(height: 12),

            Text("Storage location: ${widget.food.storageLocation}"),

            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final updatedFood = await Navigator.push<Food>(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddFoodView(food: widget.food),
                        ),
                      );

                      if (updatedFood != null && context.mounted) {
                        setState(() {});
                      }
                    },
                    child: const Text("Edit"),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      deleteFood(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Delete"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

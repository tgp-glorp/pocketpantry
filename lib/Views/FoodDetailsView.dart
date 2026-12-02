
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

  Color get statusColor {
    switch (widget.food.getStatus()) {
      case "Expired":
        return Colors.red;
      case "Soon":
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  Future<void> deleteFood(BuildContext context) async {
    final deleteCheck = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete ${widget.food.name}?"),
        content: const Text(
          "Are you sure you want to delete this item?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (deleteCheck == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget infoCard(IconData icon, String label, String value) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.green.shade700),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final status = food.getStatus();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text("Food Details"),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // Main food information
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.fastfood_outlined,
                      size: 42,
                      color: Colors.green.shade700,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    food.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Food ID: ${food.ID}",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Food Information",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            infoCard(
              Icons.calendar_month_outlined,
              "Expiry date",
              "${food.expiryDate.day}/${food.expiryDate.month}/${food.expiryDate.year}",
            ),

            infoCard(
              Icons.timer_outlined,
              "Expiry status",
              food.getExpiryText(),
            ),

            infoCard(
              Icons.kitchen_outlined,
              "Storage location",
              food.storageLocation,
            ),

            const SizedBox(height: 28),

            // Edit button
            ElevatedButton.icon(
              onPressed: () async {
                final updatedFood = await Navigator.push<Food>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddFoodView(food: food),
                  ),
                );

                if (updatedFood != null && context.mounted) {
                  setState(() {});
                }
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text("Edit Food"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Delete button
            OutlinedButton.icon(
              onPressed: () => deleteFood(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text("Delete Food"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

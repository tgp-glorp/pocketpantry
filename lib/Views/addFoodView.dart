import 'package:material_ui/material_ui.dart';
import 'package:pocketpantry/objects/food.dart';

class AddFoodView extends StatefulWidget {
  const AddFoodView({super.key});

  @override
  State<AddFoodView> createState() => AddFoodState();
}

class AddFoodState extends State<AddFoodView> {
  final TextEditingController _nameController = TextEditingController();

  DateTime? _expiryDate;
  String _storageLocation = "Fridge";
  final _formKey = GlobalKey<FormState>();

  void _saveFood() {
    final isValid = _formKey.currentState!.validate();

    if (!isValid) {
      return;
    }

    if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an expiry date.")),
      );
      return;
    }

    final newFood = Food(
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      storageLocation: _storageLocation,
    );

    Navigator.pop(context, newFood);
  }

  Future<void> setDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      setState(() {
        _expiryDate = selectedDate;
      });
    }
  }

  @override
  void dispose(){
    _nameController.dispose();
    super.dispose();
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add food")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: "Food Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Food name cannot be empty";
                  }
                  if (value.trim().length > 40) {
                    return "Food name cannot exceed 40 characters";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              OutlinedButton(
                onPressed: setDate,
                child: Text(
                  _expiryDate == null
                      ? "Select expiry date"
                      : "Expiry: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}",
                ),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: _storageLocation,
                items: const [
                  DropdownMenuItem(value: "Fridge", child: Text("Fridge")),
                  DropdownMenuItem(value: "Freezer", child: Text("Freezer")),
                  DropdownMenuItem(value: "Pantry", child: Text("Pantry")),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _storageLocation = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _saveFood,
                child: const Text("Save Food"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

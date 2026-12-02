
import 'package:material_ui/material_ui.dart';
import 'package:pocketpantry/objects/food.dart';

class AddFoodView extends StatefulWidget {
  final Food? food;

  const AddFoodView({super.key, this.food});

  @override
  State<AddFoodView> createState() => AddFoodViewState();
}

class AddFoodViewState extends State<AddFoodView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  DateTime? _expiryDate;
  String _storageLocation = "Fridge";
  String? _dateError;

  @override
  void initState() {
    super.initState();

    // If we're editing, fill the form with the existing values.
    if (widget.food != null) {
      _nameController.text = widget.food!.name;
      _expiryDate = widget.food!.expiryDate;
      _storageLocation = widget.food!.storageLocation;
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now,
      firstDate: widget.food == null
          ? DateTime(now.year, now.month, now.day)
          : DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _expiryDate = selectedDate;
        _dateError = null;
      });
    }
  }

  void _saveFood() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_expiryDate == null) {
      setState(() {
        _dateError = "Please select an expiry date.";
      });
      return;
    }

    if (widget.food != null) {
      // Update the existing food.
      widget.food!.name = _nameController.text.trim();
      widget.food!.expiryDate = _expiryDate!;
      widget.food!.storageLocation = _storageLocation;

      Navigator.pop(context, widget.food);
    } else {
      // Create a new food.
      final newFood = Food(
        name: _nameController.text.trim(),
        expiryDate: _expiryDate!,
        storageLocation: _storageLocation,
      );

      Navigator.pop(context, newFood);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.food == null ? "Add Food" : "Edit Food"),
      ),
      body: SingleChildScrollView(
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
                  labelText: "Food name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please enter a food name.";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              OutlinedButton(
                onPressed: _selectDate,
                child: Text(
                  _expiryDate == null
                      ? "Select expiry date"
                      : "Expiry: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}",
                ),
              ),

              if (_dateError != null)
                Text(
                  _dateError!,
                  style: const TextStyle(color: Colors.red),
                ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: _storageLocation,
                decoration: const InputDecoration(
                  labelText: "Storage location",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Fridge",
                    child: Text("Fridge"),
                  ),
                  DropdownMenuItem(
                    value: "Freezer",
                    child: Text("Freezer"),
                  ),
                  DropdownMenuItem(
                    value: "Pantry",
                    child: Text("Pantry"),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _storageLocation = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _saveFood,
                child: Text(
                  widget.food == null ? "Add Food" : "Save Changes",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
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
  final TextEditingController _barcodeController = TextEditingController();

  DateTime? _expiryDate;
  String _storageLocation = "Fridge";
  String? _dateError;
  String? _lookupError;
  bool _isLookingUp = false;

  @override
  void initState() {
    super.initState();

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

  Future<void> _lookupBarcode() async {
    final barcode = _barcodeController.text.trim();

    if (barcode.isEmpty) {
      setState(() {
        _lookupError = "Please enter a barcode.";
      });
      return;
    }

    setState(() {
      _isLookingUp = true;
      _lookupError = null;
    });

    try {
      final url = Uri.parse(
        "https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name",
      );

      final response = await http.get(url).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 404) {
        if (mounted) {
          setState(() {
            _lookupError = "Product not found";
          });
        }
        return;
      }

      if (response.statusCode != 200) {
        throw Exception();
      }

      final data = jsonDecode(response.body);
      final productName = data["product"]?["product_name"];

      if (data["status"] == 0 ||
          productName == null ||
          productName.toString().trim().isEmpty) {
        if (mounted) {
          setState(() {
            _lookupError = "Product not found";
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _nameController.text = productName.toString();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _lookupError = "No connection, try again";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLookingUp = false;
        });
      }
    }
  }

  void _saveFood() {
    if (!_formKey.currentState!.validate()) return;

    if (_expiryDate == null) {
      setState(() {
        _dateError = "Please select an expiry date.";
      });
      return;
    }

    if (widget.food != null) {
      widget.food!.name = _nameController.text.trim();
      widget.food!.expiryDate = _expiryDate!;
      widget.food!.storageLocation = _storageLocation;

      Navigator.pop(context, widget.food);
    } else {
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
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: Text(widget.food == null ? "Add Food" : "Edit Food"),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Food Information",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Card(
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        maxLength: 40,
                        decoration: const InputDecoration(
                          labelText: "Food name",
                          prefixIcon: Icon(Icons.fastfood_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter a food name.";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: _barcodeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Barcode (optional)",
                          prefixIcon: Icon(Icons.qr_code_scanner),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isLookingUp ? null : _lookupBarcode,
                          icon: _isLookingUp
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.search),
                          label: Text(
                            _isLookingUp ? "Looking up..." : "Look up product",
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                        ),
                      ),

                      if (_lookupError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _lookupError!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "Expiry & Storage",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Card(
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          _expiryDate == null
                              ? "Select expiry date"
                              : "Expiry: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}",
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          foregroundColor: Colors.green.shade700,
                        ),
                      ),

                      if (_dateError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _dateError!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],

                      const SizedBox(height: 20),

                      DropdownButtonFormField<String>(
                        value: _storageLocation,
                        decoration: const InputDecoration(
                          labelText: "Storage location",
                          prefixIcon: Icon(Icons.kitchen_outlined),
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
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              ElevatedButton.icon(
                onPressed: _saveFood,
                icon: const Icon(Icons.check),
                label: Text(
                  widget.food == null ? "Add Food" : "Save Changes",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

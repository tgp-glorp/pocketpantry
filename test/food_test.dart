
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketpantry/objects/food.dart';

void main() {
  // Use today's date as the reference for all tests.
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  group('Food status tests', () {
    test('Food expired yesterday should be Expired', () {
      final food = Food(
        name: 'Milk',
        expiryDate: today.subtract(const Duration(days: 1)),
        storageLocation: 'Fridge',
      );

      expect(food.getStatus(), 'Expired');
    });

    test('Food expiring today should be Soon', () {
      final food = Food(
        name: 'Milk',
        expiryDate: today,
        storageLocation: 'Fridge',
      );

      expect(food.getStatus(), 'Soon');
    });

    test('Food expiring in 2 days should be Soon', () {
      final food = Food(
        name: 'Milk',
        expiryDate: today.add(const Duration(days: 2)),
        storageLocation: 'Fridge',
      );

      expect(food.getStatus(), 'Soon');
    });

    test('Food expiring in 3 days should be OK', () {
      final food = Food(
        name: 'Milk',
        expiryDate: today.add(const Duration(days: 3)),
        storageLocation: 'Fridge',
      );

      expect(food.getStatus(), 'OK');
    });
  });

  group('Food sorting tests', () {
    test('Foods should be sorted alphabetically, with same-name foods '
        'sorted by fewest days left first', () {
      final foods = [
        Food(
          name: 'Banana',
          expiryDate: today.add(const Duration(days: 3)),
          storageLocation: 'Pantry',
        ),
        Food(
          name: 'apple',
          expiryDate: today.add(const Duration(days: 3)),
          storageLocation: 'Fridge',
        ),
        Food(
          name: 'Carrot',
          expiryDate: today.add(const Duration(days: 1)),
          storageLocation: 'Fridge',
        ),
        Food(
          name: 'Apple',
          expiryDate: today.add(const Duration(days: 1)),
          storageLocation: 'Freezer',
        ),
      ];

      Food.sortFoods(foods);

      expect(
        foods.map((food) => food.name).toList(),
        ['Apple', 'apple', 'Banana', 'Carrot'],
      );

      // Confirm that the first Apple expires sooner than the second.
      expect(foods[0].getDaysLeft(), 1);
      expect(foods[1].getDaysLeft(), 3);
    });
  });
}

class Food {
  int ID;
  String name;
  DateTime expiryDate;
  String storageLocation;
  static const int soonThreshold = 2;
  static int idCounter = 1;
  Food({
    required this.name,
    required this.expiryDate,
    required this.storageLocation,
  }) : this.ID = idCounter++;

  int getDaysLeft() {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final expiryDateUTC = DateTime.utc(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );
    final daysLeft = expiryDateUTC.difference(today).inDays;
    return daysLeft;
  }

  String getStatus() {
    int daysLeft = getDaysLeft();

    if (daysLeft < 0) {
      return "Expired";
    } else if (daysLeft > soonThreshold) {
      return "OK";
    }
    return "Soon";
  }

  String getExpiryText() {
    final daysLeft = getDaysLeft();

    if (daysLeft < 0) {
      return "Expired ${daysLeft.abs()} days ago";
    } else if (daysLeft == 0) {
      return "Expires today";
    } else if (daysLeft == 1) {
      return "Expires tomorrow";
    }

    return "Expires in $daysLeft days";
  }


  //Json mapping
  Map<String, dynamic> toMap() {
    return {
      'ID': ID,
      'name': name,
      'expiryDate': expiryDate.toIso8601String(),
      'storageLocation': storageLocation,
    };
  }

  // Recreate a Food object from saved data.
  factory Food.fromMap(Map<String, dynamic> map) {
    final food = Food(
      name: map['name'],
      expiryDate: DateTime.parse(map['expiryDate']),
      storageLocation: map['storageLocation'],
    );

    food.ID = map['ID'];

    if (food.ID >= idCounter) {
      idCounter = food.ID + 1;
    }

    return food;
  }

  static void sortFoods(List<Food> foods) {
  foods.sort((a, b) {
    int nameComparison =
        a.name.toLowerCase().compareTo(b.name.toLowerCase());

    if (nameComparison != 0) {
      return nameComparison;
    }

    return a.getDaysLeft().compareTo(b.getDaysLeft());
  });
}
  
}

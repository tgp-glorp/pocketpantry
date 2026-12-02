class Food{
  int ID;
  String name;
  DateTime expiryDate;
  String storageLocation;
  static const int soonThreshold=2;
  static int idCounter=1;
  Food({
    required this.name,
    required this.expiryDate,
    required this.storageLocation,
  }):this.ID=idCounter++;

  int getDaysLeft(){
    final now=DateTime.now();
    final today=DateTime.utc(now.year,now.month,now.day);
    final expiryDateUTC=DateTime.utc(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day
    );
    final daysLeft=expiryDateUTC.difference(today).inDays;
    return daysLeft;
  }

  String getStatus(){
    int daysLeft=getDaysLeft();

    if(daysLeft<0){
      return "Expired";
    }
    else if(daysLeft>soonThreshold){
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

}
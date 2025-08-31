// models/expense.dart

class Expense {
  final int? id;
  final String description;
  final double value;
  final DateTime date;

  Expense({
    this.id,
    required this.description,
    required this.value,
    required this.date,
  });


  Map<String, dynamic> toMapForDb() {
    return {
      'id': id,
      'description': description,
      'value': value,
      'date': date.toIso8601String(),
    };
  }
  
  // O fromMap continua igual
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      description: map['description'],
      value: map['value'],
      date: DateTime.parse(map['date']),
    );
  }
}
class ExpenseCategoryModel {
  final int? id;
  final String name;

  ExpenseCategoryModel({
    this.id,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory ExpenseCategoryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseCategoryModel(
      id: map['id'],
      name: map['name'],
    );
  }

  ExpenseCategoryModel copyWith({int? id, String? name}) {
    return ExpenseCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}

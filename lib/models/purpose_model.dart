class PurposeModel {
  final int? id;
  final String name;

  PurposeModel({this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory PurposeModel.fromMap(Map<String, dynamic> map) =>
      PurposeModel(id: map['id'] as int?, name: map['name'] as String);

  PurposeModel copyWith({int? id, String? name}) =>
      PurposeModel(id: id ?? this.id, name: name ?? this.name);
}

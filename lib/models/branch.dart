class Branch {
  final String id;
  final String name;

  Branch({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory Branch.fromJson(Map<String, dynamic> json) =>
      Branch(id: json['id'], name: json['name']);

  factory Branch.fromFirestore(Map<String, dynamic> json, String id) =>
      Branch(id: id, name: json['name']);
}

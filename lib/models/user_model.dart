class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
  });

  final int id;
  final String name;
  final String email;
  final String city;

  factory User.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    final city = address is Map<String, dynamic>
        ? address['city']?.toString() ?? ''
        : json['city']?.toString() ?? '';

    return User(
      id: _parseId(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      city: city,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'address': {'city': city},
  };

  User copyWith({String? name, String? email, String? city}) => User(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    city: city ?? this.city,
  );
}

int _parseId(dynamic value) {
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('ID User tidak valid: $value');
  }
  return parsed;
}

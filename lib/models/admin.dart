class Admin {
  const Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  final int id;
  final String name;
  final String email;
  final String department;

  factory Admin.fromJson(Map<String, dynamic> json) {
    final company = json['company'];
    final department =
        json['department']?.toString() ??
        1(
          company is Map<String, dynamic>
              ? company['name']?.toString() ?? ''
              : '',
        );

    return Admin(
      id: _parseAdminId(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: department,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'department': department,
  };
}

int _parseAdminId(dynamic value) {
  if (value is int) return value;
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('ID Admin tidak valid: $value');
  }
  return parsed;
}

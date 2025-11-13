class AppUser {
  final String? id; // Make id nullable for now, or generate it
  final String? name;
  final String? phone;
  final String? email;
  final DateTime? registrationDate;
  final String? role; // Added role
  final bool? isActive; // Added isActive

  AppUser({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.registrationDate,
    this.role,
    this.isActive,
  });

  // Factory constructor for creating a new AppUser from a map
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      registrationDate: json['registrationDate'] != null
          ? DateTime.parse(json['registrationDate'] as String)
          : null,
      role: json['role'] as String?,
      isActive: json['isActive'] as bool?,
    );
  }

  // Method for converting an AppUser to a map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'registrationDate': registrationDate?.toIso8601String(),
      'role': role,
      'isActive': isActive,
    };
  }

  // copyWith method to create a new instance with updated values
  AppUser copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    DateTime? registrationDate,
    String? role,
    bool? isActive,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      registrationDate: registrationDate ?? this.registrationDate,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}

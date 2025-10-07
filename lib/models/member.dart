class Member {
  String? id;
  String name;
  String email;
  String phone;
  String address;
  DateTime dateOfBirth;
  String membershipPlan;
  DateTime membershipStartDate;
  DateTime membershipEndDate;
  bool isActive;
  DateTime createdAt;
  DateTime updatedAt;

  Member({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.dateOfBirth,
    required this.membershipPlan,
    required this.membershipStartDate,
    required this.membershipEndDate,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert Member to Map for MongoDB
  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'membershipPlan': membershipPlan,
      'membershipStartDate': membershipStartDate.toIso8601String(),
      'membershipEndDate': membershipEndDate.toIso8601String(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Member from Map (MongoDB document)
  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['_id']?.toString(),
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      dateOfBirth: DateTime.parse(map['dateOfBirth']),
      membershipPlan: map['membershipPlan'] ?? '',
      membershipStartDate: DateTime.parse(map['membershipStartDate']),
      membershipEndDate: DateTime.parse(map['membershipEndDate']),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Update member data
  Member copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    String? membershipPlan,
    DateTime? membershipStartDate,
    DateTime? membershipEndDate,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      membershipPlan: membershipPlan ?? this.membershipPlan,
      membershipStartDate: membershipStartDate ?? this.membershipStartDate,
      membershipEndDate: membershipEndDate ?? this.membershipEndDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'Member{id: $id, name: $name, email: $email, phone: $phone, membershipPlan: $membershipPlan, isActive: $isActive}';
  }
}
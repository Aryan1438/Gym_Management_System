class Fee {
  String? id;
  String memberId;
  double amount;
  DateTime dueDate;
  DateTime? paidDate;
  String paymentStatus; // 'pending', 'paid', 'overdue'
  String feeType; // 'membership', 'registration', 'personal_training', etc.
  String? description;
  String? paymentMethod; // 'cash', 'card', 'online', etc.
  DateTime createdAt;
  DateTime updatedAt;

  Fee({
    this.id,
    required this.memberId,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    this.paymentStatus = 'pending',
    required this.feeType,
    this.description,
    this.paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert Fee to Map for storage
  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'memberId': memberId,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'paymentStatus': paymentStatus,
      'feeType': feeType,
      'description': description,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Fee from Map
  factory Fee.fromMap(Map<String, dynamic> map) {
    return Fee(
      id: map['_id'] as String?,
      memberId: map['memberId'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDate: DateTime.parse(map['dueDate']),
      paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
      paymentStatus: map['paymentStatus'] ?? 'pending',
      feeType: map['feeType'] ?? '',
      description: map['description'],
      paymentMethod: map['paymentMethod'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Update fee data
  Fee copyWith({
    String? id,
    String? memberId,
    double? amount,
    DateTime? dueDate,
    DateTime? paidDate,
    String? paymentStatus,
    String? feeType,
    String? description,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Fee(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      feeType: feeType ?? this.feeType,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Check if fee is overdue
  bool get isOverdue {
    return paymentStatus == 'pending' && DateTime.now().isAfter(dueDate);
  }

  // Check if fee is paid
  bool get isPaid {
    return paymentStatus == 'paid';
  }

  @override
  String toString() {
    return 'Fee{id: $id, memberId: $memberId, amount: $amount, dueDate: $dueDate, paymentStatus: $paymentStatus, feeType: $feeType}';
  }
}
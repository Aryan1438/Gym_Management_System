class Attendance {
  String? id;
  String memberId;
  DateTime checkInTime;
  DateTime? checkOutTime;
  String status; // 'checked_in', 'checked_out'
  String? notes;
  DateTime createdAt;
  DateTime updatedAt;

  Attendance({
    this.id,
    required this.memberId,
    required this.checkInTime,
    this.checkOutTime,
    this.status = 'checked_in',
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert Attendance to Map for storage
  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'memberId': memberId,
      'checkInTime': checkInTime.toIso8601String(),
      'checkOutTime': checkOutTime?.toIso8601String(),
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Attendance from Map
  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['_id'] as String?,
      memberId: map['memberId'] as String,
      checkInTime: DateTime.parse(map['checkInTime']),
      checkOutTime: map['checkOutTime'] != null 
          ? DateTime.parse(map['checkOutTime']) 
          : null,
      status: map['status'] ?? 'checked_in',
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Update attendance data
  Attendance copyWith({
    String? id,
    String? memberId,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Calculate duration if checked out
  Duration? get duration {
    if (checkOutTime != null) {
      return checkOutTime!.difference(checkInTime);
    }
    return null;
  }

  // Get duration as string
  String get durationString {
    final dur = duration;
    if (dur != null) {
      final hours = dur.inHours;
      final minutes = dur.inMinutes.remainder(60);
      return '${hours}h ${minutes}m';
    }
    return 'Still checked in';
  }

  @override
  String toString() {
    return 'Attendance{id: $id, memberId: $memberId, checkInTime: $checkInTime, status: $status}';
  }
}
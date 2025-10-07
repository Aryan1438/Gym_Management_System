import '../models/member.dart';
import '../models/fee.dart';
import '../models/attendance.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  DatabaseHelper._internal() {
    _loadDemoData();
  }

  static DatabaseHelper get instance {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  // In-memory storage
  final List<Member> _members = [];
  final List<Fee> _fees = [];
  final List<Attendance> _attendance = [];

  // Member operations
  Future<String> createMember(Member member) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newMember = member.copyWith(
      id: id,
      createdAt: DateTime.now(),
    );
    _members.add(newMember);
    return id;
  }

  Future<List<Member>> getMembers() async {
    return List.from(_members);
  }

  Future<Member?> getMemberById(dynamic id) async {
    try {
      return _members.firstWhere((m) => m.id.toString() == id.toString());
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateMember(Member member) async {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index != -1) {
      _members[index] = member.copyWith(updatedAt: DateTime.now());
      return true;
    }
    return false;
  }

  Future<bool> deleteMember(dynamic memberId) async {
    final initialLength = _members.length;
    _members.removeWhere((m) => m.id.toString() == memberId.toString());
    return _members.length < initialLength;
  }

  // Statistics
  Future<int> getMemberCount() async {
    return _members.length;
  }

  Future<int> getActiveMemberCount() async {
    return _members.where((m) => m.isActive).length;
  }

  Future<double> getTotalUnpaidFeesAmount() async {
    double total = 0.0;
    for (final fee in _fees) {
      if (!fee.isPaid) {
        total += fee.amount;
      }
    }
    return total;
  }

  // Search
  Future<List<Member>> searchMembers(String query) async {
    if (query.isEmpty) return getMembers();
    
    final lowercaseQuery = query.toLowerCase();
    return _members.where((member) =>
        member.name.toLowerCase().contains(lowercaseQuery) ||
        member.email.toLowerCase().contains(lowercaseQuery) ||
        member.phone.contains(query)
    ).toList();
  }

  // Fee operations
  Future<String> createFee(Fee fee) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newFee = fee.copyWith(
      id: id,
      createdAt: DateTime.now(),
    );
    _fees.add(newFee);
    return id;
  }

  Future<List<Fee>> getFees() async {
    return List.from(_fees);
  }

  Future<List<Fee>> getFeesByMemberId(dynamic memberId) async {
    return _fees.where((f) => f.memberId.toString() == memberId.toString()).toList();
  }

  Future<List<Fee>> getOverdueFees() async {
    return _fees.where((f) => f.isOverdue).toList();
  }

  Future<bool> updateFee(Fee fee) async {
    final index = _fees.indexWhere((f) => f.id == fee.id);
    if (index != -1) {
      _fees[index] = fee.copyWith(updatedAt: DateTime.now());
      return true;
    }
    return false;
  }

  // Attendance operations
  Future<String> createAttendance(Attendance attendance) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newAttendance = attendance.copyWith(
      id: id,
      createdAt: DateTime.now(),
    );
    _attendance.add(newAttendance);
    return id;
  }

  Future<List<Attendance>> getAttendance() async {
    return List.from(_attendance);
  }

  Future<List<Attendance>> getAttendanceByMemberId(dynamic memberId) async {
    return _attendance.where((a) => a.memberId.toString() == memberId.toString()).toList();
  }

  Future<List<Attendance>> getAttendanceByDate(DateTime date) async {
    return _attendance.where((a) => 
      a.checkInTime.year == date.year && 
      a.checkInTime.month == date.month && 
      a.checkInTime.day == date.day
    ).toList();
  }

  Future<List<Attendance>> getAttendanceByDateRange(DateTime startDate, DateTime endDate) async {
    return _attendance.where((a) => 
      a.checkInTime.isAfter(startDate.subtract(const Duration(days: 1))) &&
      a.checkInTime.isBefore(endDate.add(const Duration(days: 1)))
    ).toList();
  }

  Future<bool> checkOutMember(String memberId) async {
    // Find the latest check-in without check-out for this member
    final recentAttendance = _attendance
        .where((a) => a.memberId == memberId && a.checkOutTime == null)
        .toList();
    
    if (recentAttendance.isNotEmpty) {
      // Sort by check-in time and get the most recent
      recentAttendance.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
      final latestAttendance = recentAttendance.first;
      
      // Update with check-out time
      final index = _attendance.indexWhere((a) => a.id == latestAttendance.id);
      if (index != -1) {
        _attendance[index] = latestAttendance.copyWith(
          checkOutTime: DateTime.now(),
          status: 'checked_out',
          updatedAt: DateTime.now(),
        );
        return true;
      }
    }
    return false;
  }

  // Demo data loader
  void _loadDemoData() {
    // Add demo members
    final demoMembers = [
      Member(
        id: '1',
        name: 'John Smith',
        email: 'john.smith@email.com',
        phone: '+1234567890',
        address: '123 Main St, City',
        dateOfBirth: DateTime(1990, 5, 15),
        membershipPlan: 'Premium',
        membershipStartDate: DateTime.now().subtract(const Duration(days: 30)),
        membershipEndDate: DateTime.now().add(const Duration(days: 335)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Member(
        id: '2',
        name: 'Sarah Johnson',
        email: 'sarah.j@email.com',
        phone: '+1987654321',
        address: '456 Oak Ave, Town',
        dateOfBirth: DateTime(1995, 8, 22),
        membershipPlan: 'Basic',
        membershipStartDate: DateTime.now().subtract(const Duration(days: 15)),
        membershipEndDate: DateTime.now().add(const Duration(days: 350)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Member(
        id: '3',
        name: 'Mike Wilson',
        email: 'mike.w@email.com',
        phone: '+1555123456',
        address: '789 Pine Rd, Village',
        dateOfBirth: DateTime(1988, 12, 3),
        membershipPlan: 'Standard',
        membershipStartDate: DateTime.now().subtract(const Duration(days: 60)),
        membershipEndDate: DateTime.now().add(const Duration(days: 305)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      Member(
        id: '4',
        name: 'Emily Davis',
        email: 'emily.d@email.com',
        phone: '+1777888999',
        address: '321 Elm St, Downtown',
        dateOfBirth: DateTime(1992, 3, 18),
        membershipPlan: 'Premium',
        membershipStartDate: DateTime.now().subtract(const Duration(days: 45)),
        membershipEndDate: DateTime.now().add(const Duration(days: 320)),
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      Member(
        id: '5',
        name: 'Robert Brown',
        email: 'robert.b@email.com',
        phone: '+1333444555',
        address: '987 Maple Ave, Uptown',
        dateOfBirth: DateTime(1985, 11, 28),
        membershipPlan: 'Basic',
        membershipStartDate: DateTime.now().subtract(const Duration(days: 90)),
        membershipEndDate: DateTime.now().add(const Duration(days: 275)),
        isActive: false,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ];

    _members.addAll(demoMembers);

    // Add demo fees
    final demoFees = [
      Fee(
        id: '1',
        memberId: '1',
        amount: 50.0,
        feeType: 'Monthly Membership',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        paymentStatus: 'pending',
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
        updatedAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
      Fee(
        id: '2',
        memberId: '2',
        amount: 30.0,
        feeType: 'Monthly Membership',
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
        paymentStatus: 'paid',
        paidDate: DateTime.now().subtract(const Duration(days: 2)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Fee(
        id: '3',
        memberId: '3',
        amount: 40.0,
        feeType: 'Monthly Membership',
        dueDate: DateTime.now().add(const Duration(days: 15)),
        paymentStatus: 'pending',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Fee(
        id: '4',
        memberId: '4',
        amount: 50.0,
        feeType: 'Monthly Membership',
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        paymentStatus: 'overdue',
        createdAt: DateTime.now().subtract(const Duration(days: 40)),
        updatedAt: DateTime.now().subtract(const Duration(days: 40)),
      ),
      Fee(
        id: '5',
        memberId: '1',
        amount: 25.0,
        feeType: 'Personal Training',
        dueDate: DateTime.now().add(const Duration(days: 7)),
        paymentStatus: 'paid',
        paidDate: DateTime.now().subtract(const Duration(days: 3)),
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Fee(
        id: '6',
        memberId: '5',
        amount: 30.0,
        feeType: 'Monthly Membership',
        dueDate: DateTime.now().subtract(const Duration(days: 20)),
        paymentStatus: 'overdue',
        createdAt: DateTime.now().subtract(const Duration(days: 50)),
        updatedAt: DateTime.now().subtract(const Duration(days: 50)),
      ),
    ];

    _fees.addAll(demoFees);

    // Add demo attendance
    final today = DateTime.now();
    final demoAttendance = [
      Attendance(
        id: '1',
        memberId: '1',
        checkInTime: today.subtract(const Duration(hours: 2)),
        checkOutTime: today.subtract(const Duration(hours: 1)),
        createdAt: today.subtract(const Duration(hours: 2)),
        updatedAt: today.subtract(const Duration(hours: 1)),
      ),
      Attendance(
        id: '2',
        memberId: '2',
        checkInTime: today.subtract(const Duration(hours: 3)),
        checkOutTime: today.subtract(const Duration(hours: 2)),
        createdAt: today.subtract(const Duration(hours: 3)),
        updatedAt: today.subtract(const Duration(hours: 2)),
      ),
      Attendance(
        id: '3',
        memberId: '1',
        checkInTime: today.subtract(const Duration(days: 1, hours: 1)),
        checkOutTime: today.subtract(const Duration(days: 1)),
        createdAt: today.subtract(const Duration(days: 1, hours: 1)),
        updatedAt: today.subtract(const Duration(days: 1)),
      ),
      Attendance(
        id: '4',
        memberId: '3',
        checkInTime: today.subtract(const Duration(days: 1, hours: 3)),
        checkOutTime: today.subtract(const Duration(days: 1, hours: 2)),
        createdAt: today.subtract(const Duration(days: 1, hours: 3)),
        updatedAt: today.subtract(const Duration(days: 1, hours: 2)),
      ),
      Attendance(
        id: '5',
        memberId: '4',
        checkInTime: today.subtract(const Duration(days: 2, hours: 2)),
        checkOutTime: today.subtract(const Duration(days: 2, hours: 1)),
        createdAt: today.subtract(const Duration(days: 2, hours: 2)),
        updatedAt: today.subtract(const Duration(days: 2, hours: 1)),
      ),
      Attendance(
        id: '6',
        memberId: '2',
        checkInTime: today.subtract(const Duration(days: 3, hours: 4)),
        checkOutTime: today.subtract(const Duration(days: 3, hours: 3)),
        createdAt: today.subtract(const Duration(days: 3, hours: 4)),
        updatedAt: today.subtract(const Duration(days: 3, hours: 3)),
      ),
      Attendance(
        id: '7',
        memberId: '1',
        checkInTime: today.subtract(const Duration(days: 4, hours: 1)),
        checkOutTime: today.subtract(const Duration(days: 4)),
        createdAt: today.subtract(const Duration(days: 4, hours: 1)),
        updatedAt: today.subtract(const Duration(days: 4)),
      ),
      Attendance(
        id: '8',
        memberId: '3',
        checkInTime: today.subtract(const Duration(days: 5, hours: 2)),
        checkOutTime: today.subtract(const Duration(days: 5, hours: 1)),
        createdAt: today.subtract(const Duration(days: 5, hours: 2)),
        updatedAt: today.subtract(const Duration(days: 5, hours: 1)),
      ),
    ];

    _attendance.addAll(demoAttendance);
  }
}
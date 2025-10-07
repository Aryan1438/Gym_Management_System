import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_helper.dart';
import '../models/member.dart';
import '../models/fee.dart';
import '../models/attendance.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isLoading = true;
  
  // Data variables
  List<Member> _members = [];
  List<Fee> _fees = [];
  List<Attendance> _attendance = [];
  
  // Stats variables
  int _totalMembers = 0;
  int _activeMembers = 0;
  int _inactiveMembers = 0;
  double _totalRevenue = 0;
  double _pendingPayments = 0;
  double _overduePayments = 0;
  int _todayAttendance = 0;
  int _thisWeekAttendance = 0;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Load all data
      _members = await DatabaseHelper.instance.getMembers();
      _fees = await DatabaseHelper.instance.getFees();
      _attendance = await DatabaseHelper.instance.getAttendance();
      
      // Calculate statistics
      _calculateStats();
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading reports data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  void _calculateStats() {
    // Member stats
    _totalMembers = _members.length;
    _activeMembers = _members.where((m) => m.isActive).length;
    _inactiveMembers = _totalMembers - _activeMembers;
    
    // Fee stats
    double totalRevenue = 0;
    double pendingPayments = 0;
    double overduePayments = 0;
    
    for (final fee in _fees) {
      if (fee.isPaid) {
        totalRevenue += fee.amount;
      } else {
        pendingPayments += fee.amount;
        if (fee.isOverdue) {
          overduePayments += fee.amount;
        }
      }
    }
    
    _totalRevenue = totalRevenue;
    _pendingPayments = pendingPayments;
    _overduePayments = overduePayments;
    
    // Attendance stats
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    
    _todayAttendance = _attendance.where((a) => 
      a.checkInTime.year == today.year &&
      a.checkInTime.month == today.month &&
      a.checkInTime.day == today.day
    ).length;
    
    _thisWeekAttendance = _attendance.where((a) => 
      a.checkInTime.isAfter(startOfWeek)
    ).length;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Text(
                    'Overview',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildSummaryCards(),
                  
                  const SizedBox(height: 32),
                  
                  // Member Report
                  _buildMemberReport(),
                  
                  const SizedBox(height: 32),
                  
                  // Financial Report
                  _buildFinancialReport(),
                  
                  const SizedBox(height: 32),
                  
                  // Attendance Report
                  _buildAttendanceReport(),
                  
                  const SizedBox(height: 32),
                  
                  // Recent Activity
                  _buildRecentActivity(),
                ],
              ),
            ),
    );
  }
  
  Widget _buildSummaryCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Members',
                _totalMembers.toString(),
                Icons.people,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Active Members',
                _activeMembers.toString(),
                Icons.person,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Revenue',
                '\$${_totalRevenue.toStringAsFixed(2)}',
                Icons.attach_money,
                Colors.teal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Pending Payments',
                '\$${_pendingPayments.toStringAsFixed(2)}',
                Icons.payment,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMemberReport() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.people, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Member Analytics',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _activeMembers.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('Active'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _inactiveMembers.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const Text('Inactive'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _totalMembers > 0 
                            ? '${((_activeMembers / _totalMembers) * 100).toStringAsFixed(1)}%'
                            : '0%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text('Active Rate'),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            Text(
              'Membership Plans',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            ..._buildMembershipPlanBreakdown(),
          ],
        ),
      ),
    );
  }
  
  List<Widget> _buildMembershipPlanBreakdown() {
    final planCounts = <String, int>{};
    for (final member in _members) {
      planCounts[member.membershipPlan] = (planCounts[member.membershipPlan] ?? 0) + 1;
    }
    
    return planCounts.entries.map((entry) => 
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(entry.key),
            Text(
              '${entry.value} members',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ).toList();
  }
  
  Widget _buildFinancialReport() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Financial Report',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildFinancialRow('Total Revenue', _totalRevenue, Colors.green),
            _buildFinancialRow('Pending Payments', _pendingPayments, Colors.orange),
            _buildFinancialRow('Overdue Payments', _overduePayments, Colors.red),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            Text(
              'Fee Types Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            ..._buildFeeTypeBreakdown(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFinancialRow(String label, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
  
  List<Widget> _buildFeeTypeBreakdown() {
    final feeTypeTotals = <String, double>{};
    for (final fee in _fees.where((f) => f.isPaid)) {
      feeTypeTotals[fee.feeType] = (feeTypeTotals[fee.feeType] ?? 0) + fee.amount;
    }
    
    return feeTypeTotals.entries.map((entry) => 
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(entry.key),
            Text(
              '\$${entry.value.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ).toList();
  }
  
  Widget _buildAttendanceReport() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Attendance Report',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _todayAttendance.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text('Today'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _thisWeekAttendance.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('This Week'),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _attendance.length.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const Text('Total'),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            Text(
              'Average Daily Attendance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            Text(
              _calculateAverageAttendance(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _calculateAverageAttendance() {
    if (_attendance.isEmpty) return '0 visits/day';
    
    final uniqueDays = _attendance
        .map((a) => DateTime(a.checkInTime.year, a.checkInTime.month, a.checkInTime.day))
        .toSet()
        .length;
    
    if (uniqueDays == 0) return '0 visits/day';
    
    final average = _attendance.length / uniqueDays;
    return '${average.toStringAsFixed(1)} visits/day';
  }
  
  Widget _buildRecentActivity() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: Colors.indigo),
                const SizedBox(width: 8),
                Text(
                  'Recent Activity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Recent attendance
            ..._attendance
                .take(5)
                .map((attendance) => _buildActivityItem(
                  icon: Icons.login,
                  title: 'Check-in',
                  subtitle: _getMemberName(attendance.memberId),
                  time: DateFormat('MMM dd, HH:mm').format(attendance.checkInTime),
                  color: Colors.green,
                ))
                .toList(),
            
            if (_attendance.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'And ${_attendance.length - 5} more activities...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
  
  String _getMemberName(String memberId) {
    final member = _members.firstWhere(
      (m) => m.id == memberId,
      orElse: () => Member(
        name: 'Unknown Member',
        email: '',
        phone: '',
        address: '',
        dateOfBirth: DateTime.now(),
        membershipPlan: '',
        membershipStartDate: DateTime.now(),
        membershipEndDate: DateTime.now(),
      ),
    );
    return member.name;
  }
}
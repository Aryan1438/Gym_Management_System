import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/member.dart';
import '../models/fee.dart';
import '../models/attendance.dart';
import '../services/database_helper.dart';
import 'member_form_screen.dart';

class MemberDetailScreen extends StatefulWidget {
  final Member member;

  const MemberDetailScreen({super.key, required this.member});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Member _member;
  List<Fee> _memberFees = [];

  List<Attendance> _memberAttendance = [];
  bool _isLoading = true;
  

  @override
  void initState() {
    super.initState();
    _member = widget.member;
    _tabController = TabController(length: 3, vsync: this);
    _loadMemberData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMemberData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load latest member data
      final latestMember = await DatabaseHelper.instance.getMemberById(_member.id!);
      if (latestMember != null) {
        _member = latestMember;
      }

      // Load member fees
      final fees = await DatabaseHelper.instance.getFeesByMemberId(_member.id!);
      
      // Load member attendance
      final attendance = await DatabaseHelper.instance.getAttendanceByMemberId(_member.id!);

      setState(() {
        _memberFees = fees;
        _memberAttendance = attendance;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading member data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _checkInMember() async {
    try {
      final attendance = Attendance(
        memberId: _member.id!,
        checkInTime: DateTime.now(),
      );
      
      await DatabaseHelper.instance.createAttendance(attendance);
      _loadMemberData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_member.name} checked in successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking in: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _checkOutMember() async {
    try {
      final success = await DatabaseHelper.instance.checkOutMember(_member.id!);
      
      if (success) {
        _loadMemberData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_member.name} checked out successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No active check-in found'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Member Status Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: _member.isActive ? Colors.green : Colors.grey,
                    child: Text(
                      _member.name.isNotEmpty ? _member.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _member.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _member.isActive 
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _member.isActive ? 'ACTIVE MEMBER' : 'INACTIVE MEMBER',
                            style: TextStyle(
                              color: _member.isActive ? Colors.green[700] : Colors.grey[700],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Quick Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _member.isActive ? _checkInMember : null,
                  icon: const Icon(Icons.login),
                  label: const Text('Check In'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _member.isActive ? _checkOutMember : null,
                  icon: const Icon(Icons.logout),
                  label: const Text('Check Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Personal Information
          _buildInfoSection('Personal Information', [
            _buildInfoRow('Email', _member.email, Icons.email),
            _buildInfoRow('Phone', _member.phone, Icons.phone),
            _buildInfoRow('Address', _member.address, Icons.location_on),
            _buildInfoRow(
              'Date of Birth',
              DateFormat('MMM dd, yyyy').format(_member.dateOfBirth),
              Icons.cake,
            ),
          ]),
          
          const SizedBox(height: 16),
          
          // Membership Information
          _buildInfoSection('Membership Information', [
            _buildInfoRow('Plan', _member.membershipPlan, Icons.card_membership),
            _buildInfoRow(
              'Start Date',
              DateFormat('MMM dd, yyyy').format(_member.membershipStartDate),
              Icons.play_arrow,
            ),
            _buildInfoRow(
              'End Date',
              DateFormat('MMM dd, yyyy').format(_member.membershipEndDate),
              Icons.stop,
            ),
            _buildInfoRow(
              'Days Remaining',
              _member.membershipEndDate.isAfter(DateTime.now())
                  ? '${_member.membershipEndDate.difference(DateTime.now()).inDays} days'
                  : 'Expired',
              Icons.timer,
            ),
          ]),
          
          const SizedBox(height: 16),
          
          // Account Information
          _buildInfoSection('Account Information', [
            _buildInfoRow(
              'Member Since',
              DateFormat('MMM dd, yyyy').format(_member.createdAt),
              Icons.person_add,
            ),
            _buildInfoRow(
              'Last Updated',
              DateFormat('MMM dd, yyyy • hh:mm a').format(_member.updatedAt),
              Icons.update,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildFeesTab() {
    final pendingFees = _memberFees.where((fee) => fee.paymentStatus == 'pending').toList();
    final paidFees = _memberFees.where((fee) => fee.paymentStatus == 'paid').toList();
    final overdueFees = _memberFees.where((fee) => fee.isOverdue).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fee Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Pending',
                  pendingFees.length.toString(),
                  Colors.orange,
                  Icons.pending_actions,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  'Overdue',
                  overdueFees.length.toString(),
                  Colors.red,
                  Icons.warning,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  'Paid',
                  paidFees.length.toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Fees List
          if (_memberFees.isEmpty)
            const Center(
              child: Column(
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No fees recorded',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _memberFees.length,
              itemBuilder: (context, index) {
                final fee = _memberFees[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: fee.isPaid
                          ? Colors.green
                          : fee.isOverdue
                              ? Colors.red
                              : Colors.orange,
                      child: Icon(
                        fee.isPaid
                            ? Icons.check
                            : fee.isOverdue
                                ? Icons.warning
                                : Icons.pending,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      fee.feeType.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Amount: \$${fee.amount.toStringAsFixed(2)}'),
                        Text('Due: ${DateFormat('MMM dd, yyyy').format(fee.dueDate)}'),
                        if (fee.description != null)
                          Text('Note: ${fee.description}'),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(
                        fee.paymentStatus.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: fee.isPaid
                          ? Colors.green.withOpacity(0.1)
                          : fee.isOverdue
                              ? Colors.red.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: fee.isPaid
                            ? Colors.green[700]
                            : fee.isOverdue
                                ? Colors.red[700]
                                : Colors.orange[700],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTab() {
    // Sort attendance by check-in time (most recent first)
    final sortedAttendance = List<Attendance>.from(_memberAttendance)
      ..sort((a, b) => b.checkInTime.compareTo(a.checkInTime));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Attendance Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        _memberAttendance.length.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text('Total Visits'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        _memberAttendance
                            .where((a) => a.checkInTime.isAfter(
                                DateTime.now().subtract(const Duration(days: 30))))
                            .length
                            .toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('This Month'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        _memberAttendance
                            .where((a) => a.status == 'checked_in')
                            .length
                            .toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const Text('Currently In'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          if (sortedAttendance.isEmpty)
            const Center(
              child: Column(
                children: [
                  Icon(Icons.access_time, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No attendance records',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedAttendance.length,
              itemBuilder: (context, index) {
                final attendance = sortedAttendance[index];
                final isCheckedIn = attendance.status == 'checked_in';
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isCheckedIn ? Colors.green : Colors.blue,
                      child: Icon(
                        isCheckedIn ? Icons.login : Icons.logout,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      DateFormat('MMM dd, yyyy').format(attendance.checkInTime),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check-in: ${DateFormat('hh:mm a').format(attendance.checkInTime)}',
                        ),
                        if (attendance.checkOutTime != null)
                          Text(
                            'Check-out: ${DateFormat('hh:mm a').format(attendance.checkOutTime!)}',
                          ),
                        if (attendance.duration != null)
                          Text('Duration: ${attendance.durationString}'),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(
                        isCheckedIn ? 'IN' : 'OUT',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: isCheckedIn
                          ? Colors.green.withOpacity(0.1)
                          : Colors.blue.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: isCheckedIn ? Colors.green[700] : Colors.blue[700],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_member.name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MemberFormScreen(member: _member),
                ),
              ).then((_) => _loadMemberData());
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: _loadMemberData,
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Info', icon: Icon(Icons.info)),
            Tab(text: 'Fees', icon: Icon(Icons.payment)),
            Tab(text: 'Attendance', icon: Icon(Icons.access_time)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildInfoTab(),
                _buildFeesTab(),
                _buildAttendanceTab(),
              ],
            ),
    );
  }
}
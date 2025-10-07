import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../models/member.dart';
import '../services/database_helper.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Attendance> _todayAttendance = [];
  List<Member> _members = [];
  bool _isLoading = true;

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
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final attendance = await DatabaseHelper.instance.getAttendanceByDateRange(
        startOfDay,
        endOfDay,
      );
      final members = await DatabaseHelper.instance.getMembers();

      setState(() {
        _todayAttendance = attendance;
        _members = members;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading attendance: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _quickCheckIn() async {
    // Show member selection dialog
    final selectedMember = await showDialog<Member>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Member to Check In'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _members.where((m) => m.isActive).length,
            itemBuilder: (context, index) {
              final activeMember = _members.where((m) => m.isActive).elementAt(index);
              return ListTile(
                leading: CircleAvatar(
                  child: Text(activeMember.name[0].toUpperCase()),
                ),
                title: Text(activeMember.name),
                subtitle: Text(activeMember.membershipPlan),
                onTap: () => Navigator.pop(context, activeMember),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedMember != null) {
      try {
        final attendance = Attendance(
          memberId: selectedMember.id!,
          checkInTime: DateTime.now(),
        );
        
        await DatabaseHelper.instance.createAttendance(attendance);
        _loadData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${selectedMember.name} checked in successfully'),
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
  }

  String _getMemberName(String memberId) {
    try {
      final member = _members.firstWhere((m) => m.id.toString() == memberId);
      return member.name;
    } catch (e) {
      return 'Unknown Member';
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final checkedInCount = _todayAttendance.where((a) => a.status == 'checked_in').length;
    final totalVisits = _todayAttendance.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: Colors.blue,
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
          : Column(
              children: [
                // Stats Card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            checkedInCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Currently In',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.white30,
                      ),
                      Column(
                        children: [
                          Text(
                            totalVisits.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Today\'s Visits',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Quick Check-in Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _quickCheckIn,
                      icon: const Icon(Icons.login),
                      label: const Text('Quick Check-in'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Today's Attendance List
                Expanded(
                  child: _todayAttendance.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No attendance records for today',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _todayAttendance.length,
                          itemBuilder: (context, index) {
                            final attendance = _todayAttendance[index];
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
                                  _getMemberName(attendance.memberId.toString()),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Check-in: ${_formatTime(attendance.checkInTime)}',
                                    ),
                                    if (attendance.checkOutTime != null)
                                      Text(
                                        'Check-out: ${_formatTime(attendance.checkOutTime!)}',
                                      ),
                                    if (attendance.duration != null)
                                      Text('Duration: ${attendance.durationString}'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Chip(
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
                                    if (isCheckedIn)
                                      IconButton(
                                        onPressed: () async {
                                          try {
                                            await DatabaseHelper.instance.checkOutMember(attendance.memberId);
                                            _loadData();
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Member checked out successfully'),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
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
                                        },
                                        icon: const Icon(Icons.logout, color: Colors.orange),
                                        tooltip: 'Check Out',
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
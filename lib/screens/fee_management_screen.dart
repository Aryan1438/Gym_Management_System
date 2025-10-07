import 'package:flutter/material.dart';
import '../models/fee.dart';
import '../services/database_helper.dart';

class FeeManagementScreen extends StatefulWidget {
  const FeeManagementScreen({super.key});

  @override
  State<FeeManagementScreen> createState() => _FeeManagementScreenState();
}

class _FeeManagementScreenState extends State<FeeManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Fee> _allFees = [];
  List<Fee> _pendingFees = [];
  List<Fee> _paidFees = [];
  List<Fee> _overdueFees = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadFees();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFees() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fees = await DatabaseHelper.instance.getFees();
      final overdueFees = await DatabaseHelper.instance.getOverdueFees();

      setState(() {
        _allFees = fees;
        _pendingFees = fees.where((fee) => fee.paymentStatus == 'pending').toList();
        _paidFees = fees.where((fee) => fee.paymentStatus == 'paid').toList();
        _overdueFees = overdueFees;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading fees: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markAsPaid(Fee fee) async {
    try {
      final updatedFee = fee.copyWith(
        paymentStatus: 'paid',
        paidDate: DateTime.now(),
      );
      
      await DatabaseHelper.instance.updateFee(updatedFee);
      _loadFees();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment recorded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating payment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildFeeList(List<Fee> fees, {String emptyMessage = 'No fees found'}) {
    if (fees.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: fees.length,
      itemBuilder: (context, index) {
        final fee = fees[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                Text('Due: ${_formatDate(fee.dueDate)}'),
                if (fee.description != null && fee.description!.isNotEmpty)
                  Text('Note: ${fee.description}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Chip(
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
                if (!fee.isPaid)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'pay') {
                        _markAsPaid(fee);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'pay',
                        child: ListTile(
                          leading: Icon(Icons.payment, color: Colors.green),
                          title: Text('Mark as Paid'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fee Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadFees,
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabs: [
            Tab(
              text: 'All (${_allFees.length})',
              icon: const Icon(Icons.list),
            ),
            Tab(
              text: 'Pending (${_pendingFees.length})',
              icon: const Icon(Icons.pending_actions),
            ),
            Tab(
              text: 'Overdue (${_overdueFees.length})',
              icon: const Icon(Icons.warning),
            ),
            Tab(
              text: 'Paid (${_paidFees.length})',
              icon: const Icon(Icons.check_circle),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildFeeList(_allFees, emptyMessage: 'No fees recorded'),
                _buildFeeList(_pendingFees, emptyMessage: 'No pending fees'),
                _buildFeeList(_overdueFees, emptyMessage: 'No overdue fees'),
                _buildFeeList(_paidFees, emptyMessage: 'No paid fees'),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add new fee feature coming soon!'),
            ),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
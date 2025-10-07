import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/member.dart';
import '../services/database_helper.dart';

class MemberFormScreen extends StatefulWidget {
  final Member? member; // null for new member, existing member for edit

  const MemberFormScreen({super.key, this.member});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  
  DateTime? _dateOfBirth;
  String _membershipPlan = 'Basic';
  DateTime? _membershipStartDate;
  DateTime? _membershipEndDate;
  bool _isActive = true;
  bool _isLoading = false;

  final List<String> _membershipPlans = [
    'Basic',
    'Premium',
    'VIP',
    'Student',
    'Senior',
    'Family'
  ];

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    
    // If editing existing member, populate fields
    if (widget.member != null) {
      _nameController.text = widget.member!.name;
      _emailController.text = widget.member!.email;
      _phoneController.text = widget.member!.phone;
      _addressController.text = widget.member!.address;
      _dateOfBirth = widget.member!.dateOfBirth;
      _membershipPlan = widget.member!.membershipPlan;
      _membershipStartDate = widget.member!.membershipStartDate;
      _membershipEndDate = widget.member!.membershipEndDate;
      _isActive = widget.member!.isActive;
    } else {
      // Set default dates for new member
      _membershipStartDate = DateTime.now();
      _membershipEndDate = DateTime.now().add(const Duration(days: 365));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, String dateType) async {
    final DateTime initialDate;
    final DateTime firstDate;
    final DateTime lastDate;

    switch (dateType) {
      case 'birth':
        initialDate = _dateOfBirth ?? DateTime.now().subtract(const Duration(days: 6570)); // 18 years ago
        firstDate = DateTime(1950);
        lastDate = DateTime.now();
        break;
      case 'start':
        initialDate = _membershipStartDate ?? DateTime.now();
        firstDate = DateTime.now().subtract(const Duration(days: 365));
        lastDate = DateTime.now().add(const Duration(days: 365));
        break;
      case 'end':
        initialDate = _membershipEndDate ?? DateTime.now().add(const Duration(days: 365));
        firstDate = _membershipStartDate ?? DateTime.now();
        lastDate = DateTime.now().add(const Duration(days: 3650)); // 10 years
        break;
      default:
        return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        switch (dateType) {
          case 'birth':
            _dateOfBirth = picked;
            break;
          case 'start':
            _membershipStartDate = picked;
            // Auto-adjust end date if it's before start date
            if (_membershipEndDate != null && _membershipEndDate!.isBefore(picked)) {
              _membershipEndDate = picked.add(const Duration(days: 365));
            }
            break;
          case 'end':
            _membershipEndDate = picked;
            break;
        }
      });
    }
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_membershipStartDate == null || _membershipEndDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select membership start and end dates'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final member = Member(
        id: widget.member?.id,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        membershipPlan: _membershipPlan,
        membershipStartDate: _membershipStartDate!,
        membershipEndDate: _membershipEndDate!,
        isActive: _isActive,
        createdAt: widget.member?.createdAt,
      );

      if (widget.member == null) {
        // Create new member
        await DatabaseHelper.instance.createMember(member);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Member created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Update existing member
        await DatabaseHelper.instance.updateMember(member);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Member updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving member: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Member' : 'Add New Member'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveMember,
              child: const Text(
                'SAVE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Information Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personal Information',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter member name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Email
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter email address';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Phone
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: Icon(Icons.phone),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Address
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Date of Birth
                      InkWell(
                        onTap: () => _selectDate(context, 'birth'),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _dateOfBirth != null
                                ? DateFormat('MMM dd, yyyy').format(_dateOfBirth!)
                                : 'Select date of birth',
                            style: TextStyle(
                              color: _dateOfBirth != null
                                  ? Theme.of(context).textTheme.bodyLarge?.color
                                  : Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Membership Information Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Membership Information',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Membership Plan
                      DropdownButtonFormField<String>(
                        value: _membershipPlan,
                        decoration: const InputDecoration(
                          labelText: 'Membership Plan',
                          prefixIcon: Icon(Icons.card_membership),
                          border: OutlineInputBorder(),
                        ),
                        items: _membershipPlans.map((plan) {
                          return DropdownMenuItem(
                            value: plan,
                            child: Text(plan),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _membershipPlan = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Membership Start Date
                      InkWell(
                        onTap: () => _selectDate(context, 'start'),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Membership Start Date',
                            prefixIcon: Icon(Icons.play_arrow),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _membershipStartDate != null
                                ? DateFormat('MMM dd, yyyy').format(_membershipStartDate!)
                                : 'Select start date',
                            style: TextStyle(
                              color: _membershipStartDate != null
                                  ? Theme.of(context).textTheme.bodyLarge?.color
                                  : Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Membership End Date
                      InkWell(
                        onTap: () => _selectDate(context, 'end'),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Membership End Date',
                            prefixIcon: Icon(Icons.stop),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            _membershipEndDate != null
                                ? DateFormat('MMM dd, yyyy').format(_membershipEndDate!)
                                : 'Select end date',
                            style: TextStyle(
                              color: _membershipEndDate != null
                                  ? Theme.of(context).textTheme.bodyLarge?.color
                                  : Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Active Status
                      SwitchListTile(
                        title: const Text('Active Member'),
                        subtitle: Text(_isActive 
                            ? 'Member can access gym facilities'
                            : 'Member access is disabled'),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          isEditing ? 'UPDATE MEMBER' : 'CREATE MEMBER',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
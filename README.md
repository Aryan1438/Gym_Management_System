# 🏋️ Gym Management System

A comprehensive Flutter-based Gym Management System for managing gym members, fees, attendance, and generating detailed reports.

## 📱 Features

### 🏠 Dashboard
- Real-time statistics overview
- Quick navigation to all modules
- Member count and activity status
- Financial summary with unpaid fees tracking

### 👥 Member Management
- Add, edit, and delete gym members
- Member profile management with detailed information
- Membership plan tracking (Premium, Basic, Standard)
- Member search functionality
- Active/Inactive status management

### 💰 Fee Management
- Track membership fees and payments
- Payment status monitoring (Paid, Pending, Overdue)
- Fee type categorization
- Payment history tracking
- Automated overdue fee detection

### ⏰ Attendance System
- Member check-in/check-out functionality
- Real-time attendance tracking
- Attendance history and duration calculation
- Date-wise attendance filtering
- Member activity monitoring

### 📊 Reports & Analytics
- **Overview Statistics**: Total/Active members, Revenue, Pending payments
- **Member Analytics**: Active/Inactive breakdown, membership plan distribution
- **Financial Reports**: Revenue breakdown by fee types, overdue tracking
- **Attendance Analytics**: Daily/weekly attendance, average calculations
- **Recent Activity**: Live feed of member check-ins and activities

## 🚀 Demo Data

The application comes pre-loaded with demo data for testing:

### Demo Members
- **John Smith** - Premium Plan ($50/month)
- **Sarah Johnson** - Basic Plan ($30/month)
- **Mike Wilson** - Standard Plan ($40/month)
- **Emily Davis** - Premium Plan ($50/month)
- **Robert Brown** - Basic Plan ($30/month) - Inactive

### Demo Features
- Multiple fee records with different payment statuses
- Recent attendance records with check-in/out times
- Mixed active and inactive members
- Various fee types including membership and personal training

## 🛠️ Technology Stack

- **Framework**: Flutter
- **Language**: Dart
- **State Management**: StatefulWidget
- **Data Storage**: In-memory storage (for demo purposes)
- **UI**: Material Design 3
- **Date Handling**: intl package

## 📱 Platforms Supported

- ✅ Windows (Desktop)
- ✅ Web (Chrome, Firefox, Edge)
- ✅ Android
- ✅ iOS
- ✅ macOS
- ✅ Linux

## 🏃‍♂️ Getting Started

### Prerequisites
- Flutter SDK (>=3.9.2)
- Dart SDK
- IDE (VS Code, Android Studio, or IntelliJ)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Aryan1438/Gym_Management_System.git
   cd Gym_Management_System
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

   Or for web:
   ```bash
   flutter run -d chrome
   ```

## 📁 Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models
│   ├── member.dart          # Member model
│   ├── fee.dart             # Fee model
│   └── attendance.dart      # Attendance model
├── screens/                  # UI screens
│   ├── home_screen.dart     # Dashboard screen
│   ├── member_list_screen.dart
│   ├── member_form_screen.dart
│   ├── member_detail_screen.dart
│   ├── fee_management_screen.dart
│   ├── attendance_screen.dart
│   └── reports_screen.dart  # Analytics and reports
├── services/                 # Business logic
│   └── database_helper.dart # Data management
└── widgets/                  # Reusable UI components
    └── database_status_widget.dart
```

## 🎯 Usage

### Adding a New Member
1. Navigate to the Members section from the dashboard
2. Click the "+" button to add a new member
3. Fill in the member details and select a membership plan
4. Save the member information

### Recording Attendance
1. Go to the Attendance section
2. Search for the member or browse the list
3. Click check-in when the member arrives
4. Click check-out when the member leaves

### Managing Fees
1. Access the Fee Management section
2. View all fees with their payment status
3. Update payment status as needed
4. Track overdue payments

### Viewing Reports
1. Navigate to the Reports section
2. View comprehensive analytics including:
   - Member statistics
   - Financial reports
   - Attendance analytics
   - Recent activity

## 🔮 Future Enhancements

- [ ] Database integration (SQLite/Firebase)
- [ ] User authentication and authorization
- [ ] Backup and restore functionality
- [ ] Email notifications for overdue fees
- [ ] Advanced reporting with charts
- [ ] Member photo management
- [ ] Equipment tracking
- [ ] Trainer management
- [ ] Class scheduling
- [ ] Mobile app push notifications

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Aryan**
- GitHub: [@Aryan1438](https://github.com/Aryan1438)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Material Design for the beautiful UI components
- Community contributors and testers

---

**Note**: This is a demo application with in-memory storage. For production use, consider implementing a proper database solution and user authentication system.

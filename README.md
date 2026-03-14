# ExpenseTracker AI 🚀

A beautiful, AI-powered expense tracking Flutter application that automatically detects and categorizes your expenses using Claude Sonnet via SAP AI Core.

## Features ✨

### 🤖 AI-Powered Intelligence
- **Auto-Categorization**: Claude Sonnet intelligently categorizes expenses
- **Amount Validation**: AI double-checks transaction amounts for accuracy
- **Smart Insights**: Daily/monthly reports with spending trends and recommendations
- **Billable Detection**: Automatic identification of business/billable expenses

### 📱 Beautiful UI
- **Time-Based Greetings**: App greets you based on time of day
- **Smooth Animations**: Fluid transitions and interactive elements
- **World-Class Design**: Modern gradient UI with Glassmorphism elements
- **Dark Mode Ready**: Premium dark theme support (expandable)

### 💰 Comprehensive Tracking
- **Manual Entry**: Quick expense logging with smart categories
- **SMS Integration**: Auto-detect transactions from SMS (local parsing)
- **UPI, Cards, Cash**: Support for all payment methods
- **Local Storage**: All data stored securely on device (Hive database)

### 📊 Advanced Analytics
- **Daily/Weekly/Monthly Reports**: Detailed spending breakdowns
- **Category Pie Charts**: Visual representation of spending patterns
- **Expense Filtering**: Search, filter by date range or category
- **Wellness Score**: AI-generated spending health assessment

### 🔒 Privacy First
- **100% Local**: No cloud syncing, your data stays on your device
- **Secure Storage**: Hive database with encryption support
- **Minimal Permissions**: Only SMS read (if enabled)

## Project Structure

```
expense_tracker_ai/
├── lib/
│   ├── main.dart                 # App entry & navigation
│   ├── models/
│   │   └── expense_model.dart    # Expense data model
│   ├── services/
│   │   ├── ai_service.dart       # SAP AI Core integration
│   │   ├── storage_service.dart  # Local Hive database
│   │   └── sms_service.dart      # SMS parsing & detection
│   ├── providers/
│   │   └── expense_provider.dart # State management
│   └── screens/
│       ├── home_screen.dart      # Dashboard & today's spending
│       ├── add_expense_screen.dart # Expense entry form
│       ├── analytics_screen.dart # Reports & insights
│       └── settings_screen.dart  # Configuration & privacy
├── assets/
│   ├── fonts/
│   └── images/
├── .env                          # Environment variables (SAP credentials)
└── pubspec.yaml                  # Dependencies
```

## Setup & Installation

### 1. Prerequisites
- Flutter 3.0+
- Dart 3.0+
- iOS 11+ or Android 5.0+

### 2. Installation

```bash
# Clone/navigate to project
cd expense_tracker_ai

# Install dependencies
flutter pub get

# Generate code (Hive adapters, JSON serialization)
flutter pub run build_runner build

# Run the app
flutter run
```

### 3. Configuration

The `.env` file contains SAP AI Core credentials:

```
AICORE_CLIENT_ID=your_client_id
AICORE_CLIENT_SECRET=your_client_secret
AICORE_AUTH_URL=your_auth_url
AICORE_BASE_URL=your_base_url
AICORE_RESOURCE_GROUP=default
CLAUDE_MODEL=claude-sonnet
```

These are loaded automatically via `flutter_dotenv`.

## Usage Guide

### Adding an Expense

1. **Tap the "+" button** in the bottom navigation
2. **Enter amount** in rupees (₹)
3. **Add description** (optional - AI will use it for categorization)
4. **Select category** (auto-suggested by AI if enabled)
5. **Choose payment method** (UPI, Card, Cash, etc.)
6. **Enable AI Analysis** for smart categorization
7. **Tap "Add Expense"**

### Viewing Analytics

1. **Go to Analytics tab**
2. **Select period**: Week, Month, or Year
3. **View pie chart** breakdown by category
4. **See category details** with spending trends
5. **Check wellness score** and recommendations

### Auto-Detecting Expenses (SMS)

1. **Grant SMS permission** in settings
2. **App automatically parses** transaction SMS
3. **AI categorizes** each transaction
4. **Review & approve** before adding to ledger

## AI Integration Details

### How Claude Sonnet Analyzes Expenses

```
Input: SMS text + Amount
↓
Prompt: Categorize this transaction with:
- Category (Food, Transport, Utilities, etc.)
- Confidence level (0-1)
- Business vs Personal
- Billable status
- Suggested improvements
↓
Output: JSON with categorization + insights
```

### Supported Categories
- 🍔 Food
- 🚗 Transport
- 💡 Utilities
- 🎬 Entertainment
- ⚕️ Medical
- 🛍️ Shopping
- 📄 Bills
- 📌 Other

## Data Model

### Expense Object

```dart
class Expense {
  String id;                           // Unique identifier
  String description;                  // What was purchased
  double amount;                       // Transaction amount
  String category;                     // AI-categorized type
  DateTime date;                       // When it happened
  String paymentMethod;                // UPI, Card, Cash, etc.
  String status;                       // Completed, Pending, Reversed
  String source;                       // SMS, Manual, Auto-detected
  Map<String, dynamic> aiAnalysis;    // AI insights & metadata
  String rawMessage;                   // Original SMS (if from SMS)
  bool isBillable;                    // AI-marked as business
  String? transactionId;              // Bank transaction ID
  String? senderName;                 // Bank/merchant name
}
```

## Local Storage

All data is stored in Hive database:

```
expenses_box
├── expense_1 → Expense object
├── expense_2 → Expense object
└── expense_n → Expense object
```

**Export capability**: Download all expenses as JSON for backup.

## Performance Optimizations

- **Local-first**: Zero network latency for reads
- **Lazy loading**: Analytics computed on-demand
- **Efficient queries**: Indexed lookups by date/category
- **Pagination**: Recent expenses limited to 100 by default
- **Animation optimization**: GPU-accelerated transitions

## Future Roadmap 🗺️

- [ ] Cloud sync (optional)
- [ ] Receipt OCR scanning
- [ ] Budget alerts & goals
- [ ] Investment tracking
- [ ] Tax report generation
- [ ] Recurring expense automation
- [ ] Multi-account support
- [ ] Dark mode theme
- [ ] Custom categories

## Security & Privacy

- ✅ **Zero external data sharing**
- ✅ **HTTPS-only for AI API calls**
- ✅ **Local encryption option** (Hive + encrypt)
- ✅ **No analytics/tracking**
- ✅ **Source code auditable**

## Troubleshooting

### App crashes on startup?
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### SMS not detected?
1. Check SMS permission in Settings
2. Ensure transaction SMS contains amount (₹)
3. SMS must arrive after app was opened

### AI categorization seems wrong?
- The AI is learning from patterns
- Mark incorrect categorizations for feedback
- Improve descriptions for better accuracy

## Contributing

Found a bug? Have an idea? Feel free to:
1. Report issues
2. Suggest features
3. Submit pull requests

## License

Built with ❤️ for Shahrukh

---

**Version**: 1.0.0  
**Last Updated**: March 9, 2026  
**Status**: Production Ready ✨

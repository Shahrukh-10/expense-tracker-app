# Changelog

All notable changes to the Expense Tracker AI app will be documented in this file.

## [2.1.0] - 2026-03-15 - Smart Insights & Security Update 🔒📊

### 📱 Home Screen Widgets (NEW!)

Five beautiful liquid morphism widgets for your home screen:

- **Quick Add (2×1)** - Tap to add expense instantly
- **Today's Summary (2×2)** - Today's spending + daily limit progress
- **Weekly Overview (4×2)** - Mini bar chart with week total
- **Streak Widget (2×1)** - Current streak with fire glow animation
- **Quick Stats (2×2)** - Today/Week/Month totals at a glance

#### Widget Features
- Glass effect with gradient borders
- Dark/Light mode auto-detection
- Real-time updates on expense changes
- Tap to open relevant screen

### 🔒 Security Features (NEW!)

#### App Lock (`lib/services/app_lock_service.dart`)
- 4-digit PIN setup and verification
- Biometric authentication (Face ID / Touch ID / Fingerprint)
- Auto-lock timer (1, 5, 15, 30 minutes)
- Lock on app close option

#### Lock Screen (`lib/screens/lock_screen.dart`)
- Beautiful PIN entry with dot indicators
- Shake animation on wrong PIN
- Biometric quick access button
- Secure storage for PIN

#### Privacy Features
- **Hide Amounts** - Toggle to show "••••••" instead of numbers
- **Incognito Expenses** - Hidden from main list, requires auth to view
- Formatted amounts respect privacy setting

### 📊 Financial Insights (NEW!)

New Insights Screen (`lib/screens/insights_screen.dart`) with:

#### Quick Stats
- 📈 Average Daily Spend
- 🏆 Biggest Expense
- 🔄 Most Frequent Category
- 🎯 Expense-Free Days

#### Advanced Analytics
- ⚡ **Spending Velocity** - Compare pace to last month
- ⚖️ **50/30/20 Analysis** - Needs/Wants/Savings split
- 🕐 **Time of Day Analysis** - When you spend most
- 📊 **Weekday vs Weekend** - Spending pattern comparison
- 💳 **Payment Method Split** - UPI/Card/Cash breakdown
- 🏪 **Merchant Ranking** - Top places you spend

### 🏅 Achievements System (NEW!)

Full gamification system with badges:

#### Achievement Types
- 🔥 **Streak** - Week Warrior, Month Master, Streak Legend
- 📝 **Tracking** - First Expense, Tracking Pro, Finance Guru
- 💰 **Budget** - Budget Planner, Under Budget
- 💵 **Savings** - No Spend Day, Frugal Week
- 📅 **Milestone** - Monthly Member, Quarterly Keeper
- ✨ **Special (Secret)** - Night Owl, Early Bird, Big Spender

#### Features
- Progress tracking for each achievement
- Unlock animations with confetti
- Achievement detail modal
- Filter by type and status

### 📝 Expense Model Enhancements

New fields added to Expense:
```dart
List<String> tags;      // Custom tags (reimbursable, shared, etc.)
String? receiptPath;    // Path to receipt image
bool isPinned;          // Pin to top of list
bool isIncognito;       // Hidden from main list
```

### 📦 New Dependencies

```yaml
home_widget: ^0.4.1        # Home screen widgets
local_auth: ^2.1.6         # Biometric authentication
flutter_secure_storage: ^9.0.0  # Secure PIN storage
image_picker: ^1.0.7       # Receipt photo capture
image_cropper: ^5.0.1      # Receipt image cropping
```

### 🆕 New Screens

| Screen | Purpose |
|--------|---------|
| `InsightsScreen` | Financial analytics & patterns |
| `AchievementsScreen` | Badges & gamification |
| `WidgetPreviewScreen` | Preview home widgets |
| `LockScreen` | PIN/Biometric entry |

### 🆕 New Services

| Service | Purpose |
|---------|---------|
| `HomeWidgetService` | Manage home screen widgets |
| `AppLockService` | Security & authentication |
| `AchievementService` | Badges & progress tracking |
| `InsightsService` | Financial calculations |

### 📋 Documentation

- **TEST_REPORT.md** - Comprehensive test results (192 tests)
- **NEW_FEATURES.md** - Detailed feature documentation
- **WIDGET_GUIDE.md** - Home widget setup guide

### 🐛 Bug Fixes

- Fixed AI Insights loading timeout
- Improved VPA merchant name extraction
- Added database indexing for filter performance
- Fixed streak notification scheduling

### 🧪 Testing

- 192 test cases executed
- 90.6% pass rate (174/192)
- Performance benchmarks met
- Edge cases covered

---

## [2.0.0] - 2026-03-15 - Premium UI Update 🎨

### 🎨 New Liquid Morphism Design System

This major update introduces a world-class premium UI inspired by Apple Card, Cred, and Revolut.

#### Theme System (`lib/theme/`)
- **`app_colors.dart`** - Complete color palette with:
  - Primary, success, danger, warning gradients
  - Dark theme colors (deep space background, glass effects)
  - Light theme colors (soft, premium feel)
  - Bank-specific colors (ICICI, HDFC, SBI, Axis, etc.)
  - Category colors for visual consistency
  - Glow color utilities

- **`app_theme.dart`** - Comprehensive theme with:
  - Glass morphism properties (opacity, blur, borders)
  - Consistent border radius system
  - Spacing constants
  - Shadow and glow utilities
  - Animation durations and curves
  - Complete text theme with Google Fonts (Poppins, Inter)
  - Full Material 3 dark and light themes

#### Glass Morphism Widgets (`lib/widgets/glass/`)
- **`glass_card.dart`** - Frosted glass container with gradient borders
- **`glass_button.dart`** - Glowing buttons with press animations
- **`glass_chip.dart`** - Filter chips, amount chips, category chips
- **`glass_bottom_sheet.dart`** - Modal sheets with backdrop blur
- **`glass_app_bar.dart`** - Transparent app bar with blur on scroll

#### Animated Widgets (`lib/widgets/animated/`)
- **`liquid_background.dart`** - Floating orbs/blobs animation
- **`animated_gradient.dart`** - Shifting gradient backgrounds
- **`glow_container.dart`** - Pulsing glow effects

#### Premium Components (`lib/widgets/premium/`)
- **`premium_balance_card.dart`** - Hero card with 3D tilt effect
- **`premium_transaction_tile.dart`** - Slidable transactions with swipe actions
- **`premium_progress_bar.dart`** - Liquid fill progress bars (linear & circular)
- **`premium_streak_card.dart`** - Animated streak badges with confetti
- **`daily_limit_widget.dart`** - Circular progress with shake/pulse animations
- **`duplicate_dialog.dart`** - Side-by-side comparison dialog
- **`undo_snackbar.dart`** - Glass snackbar with countdown timer

#### State Widgets (`lib/widgets/states/`)
- **`loading_state.dart`** - Shimmer loading effects
- **`empty_state.dart`** - Beautiful illustrated empty states
- **`error_state.dart`** - Friendly error messages

### 📱 New Screens

#### Splash Screen (`lib/screens/splash_screen.dart`)
- Animated logo with scale and pulse effects
- Loading progress indicator
- Liquid background animation
- Smooth transition to main app

#### Onboarding Screen (`lib/screens/onboarding_screen.dart`)
- 4 premium onboarding slides
- Page indicators with glow
- Skip and continue actions
- Color-coordinated per slide

#### Calendar Screen (`lib/screens/calendar_screen.dart`)
- **Heatmap visualization** - Color intensity by spending
- Glass day cells
- Smooth month transitions
- Day detail panel with transactions
- Legend for spending levels

#### Comparison Screen (`lib/screens/comparison_screen.dart`)
- Week/Month/Year comparison
- Animated bar charts
- Category breakdown
- AI-generated insights
- Percentage change indicators

### ✨ New Features

#### 1. Daily Spending Limit
- Beautiful circular progress with liquid fill animation
- Glowing warning when approaching limit (80%+)
- Shake animation when exceeded
- Compact and full widget variants

#### 2. Calendar View with Heatmap
- Green to red intensity based on spending
- Quick day selection
- Transaction list per day

#### 3. Swipe Actions on Transactions
- Swipe left to delete (red glow)
- Swipe right to edit (blue glow)
- Haptic feedback

#### 4. Spending Streaks
- Animated streak badge with fire emoji
- Confetti celebration on milestones (7, 14, 21, 30 days)
- Longest streak tracking
- Total savings display

#### 5. Comparison Mode
- Split screen period comparison
- Category-by-category breakdown
- Trend indicators (up/down)
- Smart insights

#### 6. Undo Delete
- Glass snackbar with countdown
- Visual undo button with glow
- 5-second restoration window

#### 7. Duplicate Detection
- Glass warning dialog
- Side-by-side transaction comparison
- "Add Anyway" confirmation

#### 8. Quick Amount Buttons
- Glass pill buttons for common amounts
- Glow on selection
- Customizable amounts

### 🏆 Play Store Ready

- Premium splash screen
- Onboarding flow
- Loading shimmer effects
- Beautiful empty states
- Friendly error messages
- Haptic feedback throughout
- 60fps animations
- Accessibility support ready

### 📦 Dependencies Added
- `vibration: ^2.0.0` - Haptic feedback
- `lottie: ^3.0.0` - Animation support

### 🔧 Technical Changes
- Centralized theme system
- Barrel exports for easy imports
- Consistent animation durations
- Performance-optimized glass effects

---

## [1.x.x] - Previous Versions

See git history for earlier changes.

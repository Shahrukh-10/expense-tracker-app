# Changelog

All notable changes to the Expense Tracker AI app will be documented in this file.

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

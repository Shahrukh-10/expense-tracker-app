# 📱 Home Screen Widgets Guide

**Expense Tracker AI** offers 5 beautiful home screen widgets to keep your finances at a glance!

---

## 🎨 Widget Overview

| Widget | Size | Purpose |
|--------|------|---------|
| Quick Add | 2×1 | Fast expense entry |
| Today's Summary | 2×2 | Daily spending + limit |
| Weekly Overview | 4×2 | Week chart + total |
| Streak Widget | 2×1 | Current streak display |
| Quick Stats | 2×2 | Today/Week/Month totals |

---

## 📲 How to Add Widgets

### Android

1. **Long press** on your home screen
2. Tap **"Widgets"** (or the + icon)
3. Search for **"Expense Tracker"**
4. Choose a widget size
5. **Drag** to your home screen
6. Release to place

### iOS

1. **Long press** on your home screen until apps jiggle
2. Tap the **"+"** button (top left)
3. Search for **"Expense Tracker"**
4. Swipe to see widget sizes
5. Tap **"Add Widget"**
6. Drag to position

---

## 🔥 Widget Details

### 1. Quick Add Widget (2×1)

**Best for:** Quick expense logging  
**Tap action:** Opens Add Expense screen

#### Design Elements
```
┌─────────────────────────────────┐
│  ⊕  │ Quick Add                 │
│     │ Tap to add expense        │
└─────────────────────────────────┘
```

**Features:**
- Glass effect background
- Purple gradient icon
- Instant tap response
- Works offline

---

### 2. Today's Summary Widget (2×2)

**Best for:** Daily budget tracking  
**Tap action:** Opens Home screen

#### Design Elements
```
┌─────────────────────────────────┐
│ 📅 Today                        │
│                                 │
│         ₹1,250                  │
│                                 │
│ ████████░░░░░░░░ 62%           │
│ of ₹2,000 limit                │
└─────────────────────────────────┘
```

**Features:**
- Today's total spent
- Progress bar (color-coded)
- Daily limit display
- Auto-updates hourly

**Progress Bar Colors:**
- 🟢 Green (0-79%): On track
- 🟡 Yellow (80-99%): Warning
- 🔴 Red (100%+): Over limit

---

### 3. Weekly Overview Widget (4×2)

**Best for:** Week-at-a-glance  
**Tap action:** Opens Calendar screen

#### Design Elements
```
┌─────────────────────────────────────────────────┐
│ 📊 This Week                          ₹8,450   │
│                                                 │
│     ▓▓    ▓▓▓▓▓                                │
│     ▓▓    ▓▓▓▓▓  ▓▓▓▓                          │
│ ░░  ▓▓    ▓▓▓▓▓  ▓▓▓▓  ░░  ▓▓▓▓▓▓▓            │
│ M   T    W     T    F   S    S                 │
└─────────────────────────────────────────────────┘
```

**Features:**
- 7-day mini bar chart
- Week total amount
- Current day highlighted
- Gradient bars

---

### 4. Streak Widget (2×1)

**Best for:** Motivation  
**Tap action:** Opens Home screen

#### Design Elements (Active Streak)
```
┌─────────────────────────────────┐
│  🔥 │ 7 days                    │
│     │ On fire! 🔥               │
└─────────────────────────────────┘
```

#### Design Elements (No Streak)
```
┌─────────────────────────────────┐
│  🔥 │ 0 days                    │
│     │ Start a streak            │
└─────────────────────────────────┘
```

**Features:**
- Current streak count
- Fire glow when active
- Amber/red gradient
- Pulse animation

---

### 5. Quick Stats Widget (2×2)

**Best for:** Key metrics overview  
**Tap action:** Opens Analytics screen

#### Design Elements
```
┌─────────────────────────────────┐
│ 📊 Quick Stats                  │
│                                 │
│ ● Today          ₹450          │
│ ● Week          ₹3,200         │
│ ● Month        ₹12,800         │
│                                 │
└─────────────────────────────────┘
```

**Features:**
- Three key metrics
- Color-coded indicators
- Formatted amounts (K/L for large)
- Clean minimal design

---

## 🌓 Dark/Light Mode

All widgets automatically match your device theme!

### Dark Mode
- Background: Deep navy glass effect
- Text: White with varying opacity
- Borders: Subtle white glow
- Progress bars: Vibrant gradients

### Light Mode
- Background: Frosted white glass
- Text: Dark gray
- Borders: Soft shadows
- Progress bars: Solid colors

---

## 🔄 Widget Updates

Widgets update automatically when:

1. **Expense added/edited/deleted**
2. **App opened** (background refresh)
3. **Hourly** (system scheduled)
4. **Pull to refresh** (manual, if supported)

### Forcing an Update
1. Open the Expense Tracker app
2. Navigate to Settings → Widgets
3. Tap "Refresh Widgets"

---

## 🎨 Design Language

### Liquid Morphism Style
All widgets follow the app's premium design:

- **Glass effect:** Subtle blur + transparency
- **Gradient borders:** Purple to indigo
- **Rounded corners:** 20px radius
- **Soft shadows:** Multiple layers
- **Smooth animations:** 60fps

### Color Palette

| Element | Dark Mode | Light Mode |
|---------|-----------|------------|
| Background | `#1E1E30` | `#FFFFFF` |
| Primary | `#667EEA` | `#667EEA` |
| Success | `#10B981` | `#10B981` |
| Warning | `#F59E0B` | `#F59E0B` |
| Danger | `#EF4444` | `#EF4444` |
| Text | `#F1F5F9` | `#1F2937` |

---

## 📐 Size Reference

### Android Widget Sizes
| Size | Cells | Approximate Dimensions |
|------|-------|------------------------|
| 2×1 | 2 wide × 1 tall | 146dp × 73dp |
| 2×2 | 2 wide × 2 tall | 146dp × 146dp |
| 4×2 | 4 wide × 2 tall | 292dp × 146dp |

### iOS Widget Sizes
| Size | Type | Approximate Dimensions |
|------|------|------------------------|
| Small | 2×2 | 155pt × 155pt |
| Medium | 4×2 | 329pt × 155pt |
| Large | 4×4 | 329pt × 345pt |

---

## ⚙️ Configuration

### In-App Settings
Navigate to: **Settings → Widgets**

Options:
- **Preview widgets** before adding
- **Refresh all widgets** manually
- **Choose default widget** for quick add
- **Widget theme override** (auto/dark/light)

---

## 🔧 Troubleshooting

### Widget Not Updating
1. Check if app is running in background
2. Ensure battery optimization is disabled for the app
3. Try removing and re-adding the widget
4. Force refresh from Settings → Widgets

### Widget Shows "Tap to Setup"
1. Open the Expense Tracker app
2. Grant any required permissions
3. Widget will update automatically

### Widget Appears Blank
1. Long press the widget
2. Tap "Reconfigure" or remove and re-add
3. Ensure you have at least one expense

### Widget Colors Wrong
1. Check your device theme setting
2. Try toggling dark/light mode in the app
3. Widget will update within a few seconds

---

## 💡 Widget Tips

### Best Practices
1. **Quick Add + Summary** combo is most popular
2. Place widgets on your **main home screen**
3. Use **Streak widget** for motivation
4. **Weekly Overview** great for tracking habits

### Recommended Layouts

#### Minimal Setup
```
┌─────────┐
│Quick Add│
└─────────┘
```

#### Standard Setup
```
┌─────────────────────┐
│   Today's Summary   │
└─────────────────────┘
┌─────────┬───────────┐
│Quick Add│  Streak   │
└─────────┴───────────┘
```

#### Power User Setup
```
┌─────────────────────────────────────┐
│         Weekly Overview             │
└─────────────────────────────────────┘
┌─────────────────────┬───────────────┐
│   Today's Summary   │  Quick Stats  │
└─────────────────────┴───────────────┘
┌─────────────────────┬───────────────┐
│     Quick Add       │    Streak     │
└─────────────────────┴───────────────┘
```

---

## 🔒 Privacy Note

Widgets display financial information on your home screen. Consider:

- Enable **Hide Amounts** in app settings for privacy
- Use **App Lock** to protect detailed data
- Widgets show **minimal info** by design
- No sensitive data (account numbers, etc.) shown

---

## 📱 Platform-Specific Notes

### Android
- Widgets resize dynamically
- Supports widget stacking
- Background service keeps widgets updated
- Works with most launchers

### iOS
- Fixed widget sizes (Small/Medium/Large)
- Widget gallery with previews
- WidgetKit integration
- Supports Smart Stack

---

## 🆘 Support

Having issues with widgets?

1. Check this guide first
2. Try the troubleshooting steps
3. Visit in-app: Settings → Help → Widgets
4. Contact support with widget screenshots

---

*Widgets designed with ❤️ for quick financial insights*

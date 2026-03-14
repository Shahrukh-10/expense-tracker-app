# Category Detection Logic — How It Works

## Overview

The ExpenseTracker AI uses a **two-tier category detection system** to intelligently categorize transactions:

1. **User-Learned Mappings** (highest priority)
2. **Built-in Default Patterns** (fallback)

---

## How a ₹20 Debit Gets Categorized as "Food"

When a transaction SMS is parsed, here's the exact flow:

### Step 1: Extract Merchant/Description

The SMS parser extracts the transaction description from the SMS body. For example:
- SMS: `"Your A/c XX1234 debited by Rs.20.00 on 14-Mar at Swiggy"`
- Extracted description: `"Swiggy"` or `"paid to Swiggy"`

### Step 2: Normalize the Merchant Name

The `CategoryLearningService._normalizeMerchantName()` method:
1. Converts to lowercase: `"swiggy"`
2. Removes payment prefixes: `"paid to "`, `"upi-"`, etc.
3. Removes company suffixes: `" pvt ltd"`, `" india"`, etc.
4. Removes special characters
5. Collapses multiple spaces

### Step 3: Check User-Learned Mappings First

```dart
// PRIORITY 1: User corrections take precedence
for (var entry in _categoryMappings.entries) {
  if (normalized.contains(entry.key) || lowerDesc.contains(entry.key)) {
    return entry.value;  // User-defined category wins!
  }
}
```

If the user previously corrected a "Swiggy" transaction to "Food", it's stored in SharedPreferences and will be used.

### Step 4: Fall Back to Default Patterns

```dart
// PRIORITY 2: Built-in patterns
static final Map<String, String> _defaultPatterns = {
  'swiggy': 'Food',
  'zomato': 'Food',
  'uber': 'Transport',
  // ... 100+ patterns
};

for (var entry in _defaultPatterns.entries) {
  if (lowerDesc.contains(entry.key)) {
    return entry.value;
  }
}
```

Since `"swiggy"` is in the default patterns → returns `"Food"`.

### Step 5: No Match = "Other"

If no pattern matches, the category defaults to `"Other"`.

---

## Default Pattern Categories

| Category | Example Patterns |
|----------|-----------------|
| **Food** | swiggy, zomato, dominos, mcdonalds, cafe, restaurant, bakery |
| **Transport** | uber, ola, rapido, metro, irctc, petrol, toll, fastag |
| **Shopping** | amazon, flipkart, myntra, croma, h&m, zara |
| **Groceries** | bigbasket, blinkit, zepto, dmart, jiomart |
| **Entertainment** | netflix, hotstar, spotify, bookmyshow, pvr |
| **Bills** | electricity, airtel, jio fiber, recharge, insurance |
| **Medical** | pharmeasy, netmeds, 1mg, apollo, hospital |
| **Education** | udemy, coursera, school, college, coaching |
| **Investment** | zerodha, groww, mutual fund, sip, fd |
| **Travel** | makemytrip, goibibo, oyo, airbnb, indigo |

---

## How Learning Works

When a user **manually changes** a transaction's category in the app:

1. `CategoryLearningService.learnMapping(merchantName, newCategory)` is called
2. The merchant name is normalized
3. Variations are generated (e.g., "biryani house" → ["biryani", "biryani house"])
4. All variations are stored in SharedPreferences
5. Future imports will use the learned mapping

### Example:

```dart
// User changes "ABC Biryani House" from "Other" to "Food"
await categoryService.learnMapping("ABC Biryani House", "Food");

// Now stored:
// "abc biryani house" → "Food"
// "abc" → "Food"
// "abc biryani" → "Food"
```

---

## Why It's NOT Random

The system is **deterministic**, not random:

1. **Exact string matching** — patterns must be found in the description
2. **Priority order** — user corrections always override defaults
3. **Persistent storage** — learned mappings survive app restarts
4. **Debug logging** — every match is logged for verification:
   ```
   CategoryLearning: Matched default pattern "swiggy" → "Food"
   ```

---

## Debugging Tips

1. **Check logs** for `"CategoryLearning:"` messages
2. **View learned mappings**: `categoryService.getAllMappings()`
3. **Clear learned data**: `categoryService.clearMappings()`
4. **Verify a prediction**: `categoryService.predictCategory("your description")`

---

## Common Questions

**Q: Why was my UPI transfer to a friend categorized as "Food"?**
A: If the friend's name contains a food-related keyword (e.g., "Amit Kitchen"), it may match. Solution: Change the category manually, and the app will learn it.

**Q: Can I add my own patterns?**
A: Yes! Just edit any transaction's category, and the app learns it automatically.

**Q: Why doesn't "XYZ Store" match Shopping?**
A: The word "store" isn't in default patterns. Edit one transaction, and future ones will be categorized correctly.

---

*Last updated: 2026-03-14*

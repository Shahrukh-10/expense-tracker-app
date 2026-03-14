/// AI Service for expense categorization and analysis
/// Simplified version - removed personality/chat features to reduce API costs
/// Focuses only on: transaction categorization, expense analysis

class AIService {
  /// Analyze SMS/transaction for expense categorization
  /// Uses local smart categorization to avoid API costs
  Future<Map<String, dynamic>> analyzeExpense(String rawMessage, double amount) async {
    return _smartCategorize(rawMessage, amount);
  }

  /// Smart local categorization based on keywords and patterns
  /// No API calls - instant, free, and accurate for most cases
  Map<String, dynamic> _smartCategorize(String text, double amount) {
    final lowerText = text.toLowerCase();

    // Category detection with comprehensive keyword matching
    String category = 'Other';
    String paymentMethod = 'UPI';
    bool isBusiness = false;
    bool isBillable = false;

    // ============================================================
    // FOOD & DINING
    // ============================================================
    final foodKeywords = [
      // Restaurants & Chains
      'swiggy', 'zomato', 'dominos', 'pizza hut', 'mcdonalds', 'burger king',
      'kfc', 'subway', 'starbucks', 'cafe coffee day', 'ccd', 'barista',
      'dunkin', 'baskin robbins', 'haldiram', 'barbeque nation', 'mainland china',
      // Generic food terms
      'restaurant', 'cafe', 'food', 'hotel', 'dhaba', 'biryani', 'pizza',
      'burger', 'chicken', 'mutton', 'fish', 'meal', 'lunch', 'dinner',
      'breakfast', 'snacks', 'tea', 'coffee', 'juice', 'bakery', 'sweet',
      'mithai', 'ice cream', 'dosa', 'idli', 'thali', 'paratha',
      'momos', 'chowmein', 'noodles', 'chinese', 'mughlai', 'south indian',
      'north indian', 'continental', 'italian', 'mexican', 'thai',
      // Quick service
      'canteen', 'mess', 'tiffin', 'dabba', 'dum', 'irani',
    ];
    
    if (foodKeywords.any((k) => lowerText.contains(k))) {
      category = 'Food';
    }

    // ============================================================
    // TRANSPORT & TRAVEL
    // ============================================================
    final transportKeywords = [
      // Ride sharing
      'uber', 'ola', 'rapido', 'meru', 'autowala',
      // Public transport
      'metro', 'irctc', 'railways', 'bus', 'redbus', 'abhibus',
      // Fuel
      'petrol', 'diesel', 'fuel', 'hp petrol', 'bharat petroleum', 'iocl',
      'indian oil', 'reliance petrol', 'shell', 'essar',
      // Parking & Tolls
      'fastag', 'toll', 'parking', 'paytm fastag', 'netc',
      // Flights
      'makemytrip', 'goibibo', 'cleartrip', 'yatra', 'indigo', 'spicejet',
      'air india', 'vistara', 'akasa', 'flight', 'airline',
      // Car services
      'drivezy', 'zoomcar', 'revv', 'car rental',
      // Generic
      'travel', 'taxi', 'cab', 'auto', 'rickshaw', 'transport',
    ];
    
    if (category == 'Other' && transportKeywords.any((k) => lowerText.contains(k))) {
      category = 'Transport';
    }

    // ============================================================
    // EDUCATION (check before Shopping due to keyword overlap like 'purchase')
    // ============================================================
    final educationKeywords = [
      // Online learning - specific platforms first
      'coursera', 'udemy', 'unacademy', 'byjus', 'vedantu', 'toppr',
      'khan academy', 'skillshare', 'linkedin learning', 'pluralsight',
      'udacity', 'edx', 'codecademy', 'brilliant', 'masterclass',
      // Books & Stationery
      'amazon kindle', 'books', 'stationery', 'notebook', 'pencil',
      'crossword', 'sapna book', 'om book',
      // Schools & Colleges
      'school', 'college', 'university', 'tuition', 'coaching',
      'fees', 'admission', 'exam', 'test series',
      // Generic education terms
      'education', 'course', 'class', 'learn', 'study', 'training',
      'workshop', 'certification', 'tutorial',
    ];
    
    if (category == 'Other' && educationKeywords.any((k) => lowerText.contains(k))) {
      category = 'Education';
    }

    // ============================================================
    // SHOPPING (after Education to avoid false positives)
    // ============================================================
    final shoppingKeywords = [
      // E-commerce
      'amazon', 'flipkart', 'myntra', 'ajio', 'meesho', 'snapdeal',
      'shopclues', 'paytm mall', 'tata cliq', 'nykaa', 'purplle',
      'mamaearth', 'beardo', 'lenskart', 'firstcry', 'hopscotch',
      // Fashion
      'zara', 'h&m', 'pantaloons', 'lifestyle', 'shoppers stop',
      'westside', 'max fashion', 'reliance trends', 'fbb', 'big bazaar',
      'dmart', 'more supermarket', 'spencer', 'star bazaar',
      // Electronics
      'croma', 'reliance digital', 'vijay sales', 'poorvika',
      'mobile', 'laptop', 'electronics',
      // Grocery
      'bigbasket', 'grofers', 'blinkit', 'zepto', 'instamart',
      'jiomart', 'grocery', 'supermarket', 'kirana',
      // Generic (less priority than specific category keywords)
      'shop', 'store', 'mall', 'purchase', 'mart', 'retail',
    ];
    
    if (category == 'Other' && shoppingKeywords.any((k) => lowerText.contains(k))) {
      category = 'Shopping';
    }

    // ============================================================
    // BILLS & UTILITIES
    // ============================================================
    final billsKeywords = [
      // Electricity
      'electricity', 'electric', 'bescom', 'tata power', 'adani electricity',
      'bses', 'cesc', 'mseb', 'torrent power', 'kseb',
      // Gas
      'gas', 'indane', 'hp gas', 'bharat gas', 'mahanagar gas', 'igl',
      'png', 'piped gas', 'lpg', 'cylinder',
      // Water
      'water', 'jal board', 'water supply',
      // Internet & Phone
      'airtel', 'jio', 'vodafone', 'vi ', 'bsnl', 'idea', 'mtnl',
      'broadband', 'wifi', 'internet', 'postpaid', 'prepaid',
      'act fibernet', 'hathway', 'tata sky', 'dish tv', 'd2h',
      // DTH & Cable
      'dth', 'cable', 'tv recharge', 'sun direct',
      // Insurance
      'lic', 'insurance', 'premium', 'hdfc life', 'icici prudential',
      'sbi life', 'max life', 'bajaj allianz', 'policy',
      // Other bills
      'bill', 'utility', 'municipal', 'property tax', 'house tax',
      'maintenance', 'society', 'rent',
    ];
    
    if (category == 'Other' && billsKeywords.any((k) => lowerText.contains(k))) {
      category = 'Bills';
    }

    // ============================================================
    // ENTERTAINMENT
    // ============================================================
    final entertainmentKeywords = [
      // Streaming
      'netflix', 'amazon prime', 'hotstar', 'disney', 'zee5', 'sony liv',
      'voot', 'mubi', 'aha', 'jiocinema', 'apple tv', 'youtube premium',
      'spotify', 'gaana', 'wynk', 'jiosaavn', 'apple music',
      // Gaming
      'steam', 'playstation', 'xbox', 'nintendo', 'gaming', 'pubg',
      'free fire', 'cod', 'game', 'valorant',
      // Movies & Events
      'bookmyshow', 'paytm movies', 'pvr', 'inox', 'cinepolis',
      'movie', 'cinema', 'theatre', 'concert', 'event', 'show',
      // Generic
      'entertainment', 'fun', 'party', 'club', 'pub', 'bar',
      'sports', 'gym', 'fitness', 'cult fit', 'gold gym',
    ];
    
    if (category == 'Other' && entertainmentKeywords.any((k) => lowerText.contains(k))) {
      category = 'Entertainment';
    }

    // ============================================================
    // HEALTH & MEDICAL
    // ============================================================
    final healthKeywords = [
      // Pharmacies
      'apollo pharmacy', 'medplus', 'netmeds', 'pharmeasy', '1mg',
      'tata 1mg', 'pharmacy', 'medical', 'medicine', 'drug',
      // Hospitals & Clinics
      'hospital', 'clinic', 'doctor', 'apollo hospital', 'fortis',
      'max healthcare', 'medanta', 'aiims', 'manipal', 'narayana',
      // Services
      'pathology', 'lab', 'diagnostic', 'thyrocare', 'dr lal',
      'metropolis', 'srl', 'health checkup', 'test',
      // Insurance claims
      'health insurance', 'mediclaim', 'cashless',
      // Wellness
      'ayurveda', 'homeopathy', 'yoga', 'meditation',
      'physiotherapy', 'dental', 'eye', 'optical',
    ];
    
    if (category == 'Other' && healthKeywords.any((k) => lowerText.contains(k))) {
      category = 'Medical';
    }

    // ============================================================
    // SMART MERCHANT NAME DETECTION
    // ============================================================
    // Common shop/store patterns that indicate shopping
    final shopPatterns = RegExp(
      r'(store|shop|mart|bazaar|traders|enterprises|solutions|services|pvt|ltd|llp|inc|corp)',
      caseSensitive: false,
    );
    
    // Tea/Coffee shops
    final teaCoffeePatterns = RegExp(
      r'(tea|chai|coffee|cafe|irani|dum|tapri|adda|stall)',
      caseSensitive: false,
    );
    
    // Restaurant patterns
    final restaurantPatterns = RegExp(
      r'(kitchen|foods|eatery|dhaba|bhojanalaya|mess|canteen|tiffin|meals|corner|point|junction|house|palace|darbar)',
      caseSensitive: false,
    );
    
    if (category == 'Other') {
      if (teaCoffeePatterns.hasMatch(lowerText)) {
        category = 'Food';
      } else if (restaurantPatterns.hasMatch(lowerText)) {
        category = 'Food';
      } else if (shopPatterns.hasMatch(lowerText)) {
        category = 'Shopping';
      }
    }
    
    // ============================================================
    // TRANSFERS (Person-to-person)
    // ============================================================
    final transferKeywords = [
      'transfer', 'neft', 'imps', 'rtgs', 'sent to', 'paid to',
      'upi transfer', 'bank transfer',
    ];
    
    // Person name pattern - typically 2-3 words, all caps or title case, no special chars
    final personNamePattern = RegExp(r'^[A-Z][a-z]+ [A-Z][a-z]+( [A-Z][a-z]+)?$');
    final allCapsName = RegExp(r'^[A-Z ]+ [A-Z ]+$');
    
    // Check if description looks like a person name (not a business)
    bool looksLikePersonName(String desc) {
      final trimmed = desc.trim();
      // Person names are usually 2-4 words without business suffixes
      if (trimmed.split(' ').length >= 2 && trimmed.split(' ').length <= 4) {
        if (!shopPatterns.hasMatch(trimmed)) {
          // Doesn't have business keywords
          return personNamePattern.hasMatch(trimmed) || allCapsName.hasMatch(trimmed);
        }
      }
      return false;
    }
    
    // If still 'Other' and looks like a person-to-person transfer
    if (category == 'Other' && transferKeywords.any((k) => lowerText.contains(k))) {
      category = 'Transfer';
    }
    
    // If still 'Other' and amount is small (< 500), likely personal transfer or small purchase
    if (category == 'Other' && amount > 0 && amount < 100) {
      category = 'Transfer'; // Small amounts are usually person-to-person
    }

    // ============================================================
    // PAYMENT METHOD DETECTION
    // ============================================================
    if (lowerText.contains('card') || lowerText.contains('credit card') || 
        lowerText.contains('debit card')) {
      paymentMethod = 'Card';
    } else if (lowerText.contains('neft') || lowerText.contains('rtgs') || 
               lowerText.contains('imps')) {
      paymentMethod = 'Bank Transfer';
    } else if (lowerText.contains('cash') || lowerText.contains('atm')) {
      paymentMethod = 'Cash';
    } else if (lowerText.contains('wallet') || lowerText.contains('paytm') || 
               lowerText.contains('phonepe') || lowerText.contains('gpay')) {
      paymentMethod = 'Wallet';
    } else if (lowerText.contains('upi') || lowerText.contains('@')) {
      paymentMethod = 'UPI';
    }

    // ============================================================
    // BUSINESS EXPENSE DETECTION
    // ============================================================
    final businessKeywords = [
      'office', 'corporate', 'business', 'enterprise', 'professional',
      'consulting', 'client', 'invoice', 'vendor', 'supplier',
      'conference', 'meeting', 'work', 'official',
    ];
    
    if (businessKeywords.any((k) => lowerText.contains(k))) {
      isBusiness = true;
      isBillable = true;
    }

    // Amount-based category refinement
    if (category == 'Food' && amount > 2000) {
      // Expensive food might be dining out or party
      isBusiness = false; // Likely personal unless other indicators
    }

    return {
      'category': category,
      'confidence': 0.85, // Local categorization confidence
      'description': _generateDescription(lowerText, category),
      'paymentMethod': paymentMethod,
      'isBusiness': isBusiness,
      'isBillable': isBillable,
      'amountValidation': {
        'isAccurate': true,
        'suggestedAmount': null,
      }
    };
  }

  /// Generate a brief description based on the message content
  String _generateDescription(String text, String category) {
    // Extract merchant/recipient name if possible
    final patterns = [
      RegExp(r'to\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s+on|\s+at|\.|\n)', caseSensitive: false),
      RegExp(r'at\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s+on|\s+for|\.|\n)', caseSensitive: false),
      RegExp(r'from\s+([A-Za-z][A-Za-z0-9\s]+?)(?:\s*\(|\.|\n)', caseSensitive: false),
    ];
    
    for (var pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final name = match.group(1)?.trim();
        if (name != null && name.length > 2 && name.length < 30) {
          return name;
        }
      }
    }
    
    // Fallback to category-based description
    return '$category expense';
  }

  /// Get monthly report with basic insights
  /// No API calls - generates reports locally
  Future<Map<String, dynamic>> generateReport(List<Map<String, dynamic>> expenses, String period) async {
    if (expenses.isEmpty) {
      return _getDefaultReport();
    }

    // Calculate totals
    final total = expenses.fold<double>(0, (sum, exp) => sum + (exp['amount'] ?? 0));
    
    // Group by category
    final categoryTotals = <String, double>{};
    for (var exp in expenses) {
      final category = exp['category'] ?? 'Other';
      categoryTotals[category] = (categoryTotals[category] ?? 0) + (exp['amount'] ?? 0);
    }
    
    // Sort categories by amount
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Generate insights
    final topCategory = sortedCategories.isNotEmpty ? sortedCategories.first.key : 'None';
    final topCategoryAmount = sortedCategories.isNotEmpty ? sortedCategories.first.value : 0.0;
    final topCategoryPercent = total > 0 ? (topCategoryAmount / total * 100).toStringAsFixed(1) : '0';
    
    // Generate recommendations
    final recommendations = <String>[];
    if (sortedCategories.isNotEmpty) {
      if (topCategory == 'Food' && (topCategoryAmount / total) > 0.3) {
        recommendations.add('Consider cooking at home more to save on food expenses');
      }
      if (topCategory == 'Entertainment' && (topCategoryAmount / total) > 0.2) {
        recommendations.add('Entertainment spending is high - consider free alternatives');
      }
      if (topCategory == 'Shopping' && (topCategoryAmount / total) > 0.25) {
        recommendations.add('Shopping is your top expense - make a wishlist before buying');
      }
    }
    
    if (recommendations.isEmpty) {
      recommendations.add('Track expenses regularly for better insights');
    }
    
    // Calculate wellness score (simple heuristic)
    int wellnessScore = 70;
    if (categoryTotals.containsKey('Food') && (categoryTotals['Food']! / total) < 0.3) {
      wellnessScore += 10;
    }
    if (categoryTotals.containsKey('Entertainment') && (categoryTotals['Entertainment']! / total) < 0.15) {
      wellnessScore += 10;
    }
    if (expenses.length >= 10) {
      wellnessScore += 10; // Bonus for regular tracking
    }
    wellnessScore = wellnessScore.clamp(0, 100);

    return {
      'summary': 'Total spending: ₹${total.toStringAsFixed(2)}. Top category: $topCategory ($topCategoryPercent%)',
      'trends': [
        'Your top spending category is $topCategory',
        if (sortedCategories.length > 1) 'Second highest: ${sortedCategories[1].key}',
      ],
      'recommendations': recommendations,
      'savings_opportunity': total * 0.1, // Suggest 10% savings target
      'priority_actions': [
        'Review $topCategory expenses for potential savings',
      ],
      'wellness_score': wellnessScore,
      'category_breakdown': categoryTotals,
    };
  }

  Map<String, dynamic> _getDefaultReport() => {
    'summary': 'No expenses recorded yet',
    'trends': [],
    'recommendations': ['Start tracking your expenses to get insights'],
    'savings_opportunity': 0,
    'priority_actions': [],
    'wellness_score': 50,
    'category_breakdown': {},
  };
}

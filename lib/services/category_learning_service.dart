import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Smart Category Learning Service
/// Learns merchant → category mappings from user corrections
/// and applies them during auto-import
class CategoryLearningService {
  static const String _storageKey = 'category_mappings';
  static const String _merchantPatternsKey = 'merchant_patterns';
  
  late SharedPreferences _prefs;
  
  // In-memory cache of patterns
  Map<String, String> _categoryMappings = {};
  
  // Pre-defined patterns for common merchants
  static final Map<String, String> _defaultPatterns = {
    // Food & Dining
    'swiggy': 'Food',
    'zomato': 'Food',
    'dominos': 'Food',
    'pizza hut': 'Food',
    'mcdonalds': 'Food',
    'mcd': 'Food',
    'kfc': 'Food',
    'burger king': 'Food',
    'starbucks': 'Food',
    'cafe coffee': 'Food',
    'ccd': 'Food',
    'dunkin': 'Food',
    'subway': 'Food',
    'baskin': 'Food',
    'haldiram': 'Food',
    'barbeque nation': 'Food',
    'bbq': 'Food',
    'restaurant': 'Food',
    'cafe': 'Food',
    'hotel': 'Food',
    'dhaba': 'Food',
    'biryani': 'Food',
    'eat': 'Food',
    'food': 'Food',
    'kitchen': 'Food',
    'bakery': 'Food',
    
    // Transport
    'uber': 'Transport',
    'ola': 'Transport',
    'rapido': 'Transport',
    'metro': 'Transport',
    'irctc': 'Transport',
    'railway': 'Transport',
    'indian rail': 'Transport',
    'redbus': 'Transport',
    'abhibus': 'Transport',
    'petrol': 'Transport',
    'diesel': 'Transport',
    'fuel': 'Transport',
    'hp petrol': 'Transport',
    'iocl': 'Transport',
    'indian oil': 'Transport',
    'bpcl': 'Transport',
    'bharat petroleum': 'Transport',
    'parking': 'Transport',
    'fastag': 'Transport',
    'toll': 'Transport',
    
    // Shopping
    'amazon': 'Shopping',
    'flipkart': 'Shopping',
    'myntra': 'Shopping',
    'ajio': 'Shopping',
    'meesho': 'Shopping',
    'snapdeal': 'Shopping',
    'nykaa': 'Shopping',
    'firstcry': 'Shopping',
    'bigbasket': 'Groceries',
    'blinkit': 'Groceries',
    'zepto': 'Groceries',
    'instamart': 'Groceries',
    'jiomart': 'Groceries',
    'dmart': 'Groceries',
    'reliance': 'Shopping',
    'croma': 'Shopping',
    'vijay sales': 'Shopping',
    'decathlon': 'Shopping',
    'h&m': 'Shopping',
    'zara': 'Shopping',
    'uniqlo': 'Shopping',
    'shoppers stop': 'Shopping',
    'lifestyle': 'Shopping',
    'westside': 'Shopping',
    'central': 'Shopping',
    'pantaloons': 'Shopping',
    'max fashion': 'Shopping',
    
    // Entertainment
    'netflix': 'Entertainment',
    'amazon prime': 'Entertainment',
    'prime video': 'Entertainment',
    'hotstar': 'Entertainment',
    'disney': 'Entertainment',
    'spotify': 'Entertainment',
    'youtube': 'Entertainment',
    'bookmyshow': 'Entertainment',
    'paytm insider': 'Entertainment',
    'pvr': 'Entertainment',
    'inox': 'Entertainment',
    'cinepolis': 'Entertainment',
    'multiplex': 'Entertainment',
    'movie': 'Entertainment',
    'cinema': 'Entertainment',
    'game': 'Entertainment',
    'playstation': 'Entertainment',
    'xbox': 'Entertainment',
    'steam': 'Entertainment',
    
    // Bills & Utilities
    'electricity': 'Bills',
    'power': 'Bills',
    'bescom': 'Bills',
    'tata power': 'Bills',
    'adani electricity': 'Bills',
    'water bill': 'Bills',
    'gas bill': 'Bills',
    'indane': 'Bills',
    'hp gas': 'Bills',
    'bharatgas': 'Bills',
    'lpg': 'Bills',
    'broadband': 'Bills',
    'internet': 'Bills',
    'wifi': 'Bills',
    'jio fiber': 'Bills',
    'airtel': 'Bills',
    'vodafone': 'Bills',
    'vi ': 'Bills',
    'bsnl': 'Bills',
    'recharge': 'Bills',
    'mobile recharge': 'Bills',
    'dth': 'Bills',
    'tata sky': 'Bills',
    'dish tv': 'Bills',
    
    // Medical & Healthcare
    'pharmeasy': 'Medical',
    'netmeds': 'Medical',
    '1mg': 'Medical',
    'apollo': 'Medical',
    'medplus': 'Medical',
    'pharmacy': 'Medical',
    'chemist': 'Medical',
    'medical': 'Medical',
    'hospital': 'Medical',
    'clinic': 'Medical',
    'doctor': 'Medical',
    'diagnostic': 'Medical',
    'lab': 'Medical',
    'pathology': 'Medical',
    'dentist': 'Medical',
    
    // Education
    'udemy': 'Education',
    'coursera': 'Education',
    'skillshare': 'Education',
    'unacademy': 'Education',
    'byjus': 'Education',
    'vedantu': 'Education',
    'school': 'Education',
    'college': 'Education',
    'university': 'Education',
    'tuition': 'Education',
    'coaching': 'Education',
    'book': 'Education',
    'amazon kindle': 'Education',
    
    // Investment
    'zerodha': 'Investment',
    'groww': 'Investment',
    'upstox': 'Investment',
    'angel': 'Investment',
    'icici direct': 'Investment',
    'hdfc securities': 'Investment',
    'mutual fund': 'Investment',
    'sip': 'Investment',
    'stock': 'Investment',
    'share': 'Investment',
    'nps': 'Investment',
    'ppf': 'Investment',
    'fixed deposit': 'Investment',
    'fd': 'Investment',
    'rd': 'Investment',
    
    // Travel
    'makemytrip': 'Travel',
    'mmt': 'Travel',
    'goibibo': 'Travel',
    'cleartrip': 'Travel',
    'yatra': 'Travel',
    'oyo': 'Travel',
    'treebo': 'Travel',
    'fab hotels': 'Travel',
    'airbnb': 'Travel',
    'indigo': 'Travel',
    'spicejet': 'Travel',
    'air india': 'Travel',
    'vistara': 'Travel',
    'akasa': 'Travel',
    'airline': 'Travel',
    'flight': 'Travel',
    
    // Insurance
    'insurance': 'Bills',
    'lic': 'Bills',
    'icici prudential': 'Bills',
    'hdfc life': 'Bills',
    'max life': 'Bills',
    'star health': 'Bills',
    'policy': 'Bills',
  };
  
  /// Initialize the service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadMappings();
  }
  
  /// Load saved mappings from storage
  Future<void> _loadMappings() async {
    try {
      final data = _prefs.getString(_storageKey);
      if (data != null) {
        final decoded = jsonDecode(data) as Map<String, dynamic>;
        _categoryMappings = decoded.map((key, value) => MapEntry(key, value as String));
      }
      print('CategoryLearning: Loaded ${_categoryMappings.length} custom mappings');
    } catch (e) {
      print('CategoryLearning: Error loading mappings: $e');
      _categoryMappings = {};
    }
  }
  
  /// Save mappings to storage
  Future<void> _saveMappings() async {
    try {
      await _prefs.setString(_storageKey, jsonEncode(_categoryMappings));
      print('CategoryLearning: Saved ${_categoryMappings.length} custom mappings');
    } catch (e) {
      print('CategoryLearning: Error saving mappings: $e');
    }
  }
  
  /// Learn a new mapping from user correction
  /// Called when user manually changes the category of a transaction
  Future<void> learnMapping(String merchantName, String category) async {
    if (merchantName.isEmpty || category.isEmpty) return;
    
    // Normalize the merchant name
    final normalizedMerchant = _normalizeMerchantName(merchantName);
    
    if (normalizedMerchant.isEmpty) return;
    
    // Store the mapping
    _categoryMappings[normalizedMerchant] = category;
    
    // Also store common variations
    final variations = _generateVariations(normalizedMerchant);
    for (var variation in variations) {
      if (variation.length >= 3) {
        _categoryMappings[variation] = category;
      }
    }
    
    await _saveMappings();
    print('CategoryLearning: Learned "$normalizedMerchant" → "$category"');
  }
  
  /// Normalize a merchant name for consistent matching
  String _normalizeMerchantName(String name) {
    // Remove common prefixes/suffixes
    var normalized = name.toLowerCase().trim();
    
    // Remove payment-related prefixes
    final prefixesToRemove = [
      'paid to ', 'payment to ', 'sent to ', 'transfer to ',
      'upi-', 'upi/', 'upi ', 'neft-', 'imps-', 'neft ', 'imps ',
    ];
    
    for (var prefix in prefixesToRemove) {
      if (normalized.startsWith(prefix)) {
        normalized = normalized.substring(prefix.length);
      }
    }
    
    // Remove common suffixes
    final suffixesToRemove = [
      ' pvt ltd', ' private limited', ' limited', ' ltd',
      ' inc', ' llp', ' llc', ' corp', ' corporation',
      ' india', ' technologies', ' solutions', ' services',
    ];
    
    for (var suffix in suffixesToRemove) {
      if (normalized.endsWith(suffix)) {
        normalized = normalized.substring(0, normalized.length - suffix.length);
      }
    }
    
    // Remove special characters but keep spaces
    normalized = normalized.replaceAll(RegExp(r'[^\w\s]'), ' ');
    
    // Collapse multiple spaces
    normalized = normalized.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    return normalized;
  }
  
  /// Generate variations of a merchant name for broader matching
  List<String> _generateVariations(String name) {
    final variations = <String>[];
    
    // Split into words
    final words = name.split(' ');
    
    // Add first word (usually the brand name)
    if (words.isNotEmpty && words[0].length >= 3) {
      variations.add(words[0]);
    }
    
    // Add first two words
    if (words.length >= 2) {
      variations.add('${words[0]} ${words[1]}');
    }
    
    return variations;
  }
  
  /// Predict category for a transaction description
  /// Returns null if no prediction can be made
  String? predictCategory(String description) {
    if (description.isEmpty) return null;
    
    final normalized = _normalizeMerchantName(description);
    final lowerDesc = description.toLowerCase();
    
    // First, check user-learned mappings (highest priority)
    for (var entry in _categoryMappings.entries) {
      if (normalized.contains(entry.key) || lowerDesc.contains(entry.key)) {
        print('CategoryLearning: Matched user pattern "${entry.key}" → "${entry.value}"');
        return entry.value;
      }
    }
    
    // Then check default patterns
    for (var entry in _defaultPatterns.entries) {
      if (lowerDesc.contains(entry.key)) {
        print('CategoryLearning: Matched default pattern "${entry.key}" → "${entry.value}"');
        return entry.value;
      }
    }
    
    return null;
  }
  
  /// Get all learned mappings (for debugging/display)
  Map<String, String> getAllMappings() {
    return Map.unmodifiable(_categoryMappings);
  }
  
  /// Get count of learned mappings
  int get learnedMappingsCount => _categoryMappings.length;
  
  /// Clear all learned mappings
  Future<void> clearMappings() async {
    _categoryMappings.clear();
    await _prefs.remove(_storageKey);
  }
  
  /// Remove a specific mapping
  Future<void> removeMapping(String merchantPattern) async {
    _categoryMappings.remove(merchantPattern.toLowerCase());
    await _saveMappings();
  }
}

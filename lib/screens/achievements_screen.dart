import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/achievement_model.dart';
import '../services/achievement_service.dart';

/// Achievements/Badges screen
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AchievementType? _selectedType;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      body: Consumer<AchievementService>(
        builder: (context, achievementService, _) {
          return CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: 200,
                floating: false,
                pinned: true,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                            : [const Color(0xFF667EEA), const Color(0xFF764BA2)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Achievements',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    Text(
                                      '${achievementService.totalUnlocked}/${achievementService.totalAchievements} unlocked',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ).animate().fadeIn(duration: 500.ms),
                            const SizedBox(height: 20),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: achievementService.totalAchievements > 0
                                    ? achievementService.totalUnlocked / achievementService.totalAchievements
                                    : 0,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFBBF24)),
                                minHeight: 8,
                              ),
                            ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Tab bar
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabBarDelegate(
                  TabBar(
                    controller: _tabController,
                    labelColor: isDark ? Colors.white : const Color(0xFF1F2937),
                    unselectedLabelColor: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                    indicatorColor: const Color(0xFF667EEA),
                    indicatorWeight: 3,
                    tabs: const [
                      Tab(text: 'All'),
                      Tab(text: 'Unlocked'),
                      Tab(text: 'Locked'),
                    ],
                  ),
                  isDark: isDark,
                ),
              ),
              
              // Type filter chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildTypeChip(null, 'All', isDark, achievementService),
                        ...AchievementType.values.map(
                          (type) => _buildTypeChip(type, achievementService.getTypeDisplayName(type), isDark, achievementService),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms),
              ),
              
              // Achievement grid
              SliverToBoxAdapter(
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    List<Achievement> achievements;
                    switch (_tabController.index) {
                      case 1:
                        achievements = achievementService.unlockedAchievements;
                        break;
                      case 2:
                        achievements = achievementService.lockedAchievements;
                        break;
                      default:
                        achievements = achievementService.achievements.where((a) => !a.isSecret || a.isUnlocked).toList();
                    }
                    
                    if (_selectedType != null) {
                      achievements = achievements.where((a) => a.type == _selectedType).toList();
                    }
                    
                    if (achievements.isEmpty) {
                      return _buildEmptyState(isDark);
                    }
                    
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: achievements.length,
                        itemBuilder: (context, index) {
                          return _buildAchievementCard(achievements[index], isDark, achievementService)
                              .animate(delay: Duration(milliseconds: 50 * index))
                              .fadeIn(duration: 400.ms)
                              .slideY(begin: 0.1);
                        },
                      ),
                    );
                  },
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildTypeChip(AchievementType? type, String label, bool isDark, AchievementService service) {
    final isSelected = _selectedType == type;
    final color = type != null ? service.getTypeBadgeColor(type) : const Color(0xFF667EEA);
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? LinearGradient(colors: [color, color.withOpacity(0.8)]) : null,
            color: isSelected ? null : (isDark ? const Color(0xFF1E1E30) : Colors.white),
            borderRadius: BorderRadius.circular(20),
            border: isSelected ? null : Border.all(
              color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ] : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF6B7280)),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildAchievementCard(Achievement achievement, bool isDark, AchievementService service) {
    final isUnlocked = achievement.isUnlocked;
    final typeColor = service.getTypeBadgeColor(achievement.type);
    
    return GestureDetector(
      onTap: () => _showAchievementDetail(achievement, isDark, service),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E1E30), const Color(0xFF252540)]
                : [Colors.white, const Color(0xFFF8F9FC)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? achievement.color.withOpacity(0.3)
                : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
            width: 1.5,
          ),
          boxShadow: [
            if (isUnlocked)
              BoxShadow(
                color: achievement.color.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Badge icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: isUnlocked
                    ? LinearGradient(colors: [achievement.color, achievement.color.withOpacity(0.7)])
                    : null,
                color: isUnlocked ? null : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                shape: BoxShape.circle,
                boxShadow: isUnlocked ? [
                  BoxShadow(
                    color: achievement.color.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ] : null,
              ),
              child: Icon(
                achievement.icon,
                color: isUnlocked ? Colors.white : (isDark ? Colors.white38 : const Color(0xFFD1D5DB)),
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            
            // Name
            Text(
              achievement.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isUnlocked
                    ? (isDark ? Colors.white : const Color(0xFF1F2937))
                    : (isDark ? Colors.white38 : const Color(0xFF9CA3AF)),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            
            // Type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                service.getTypeDisplayName(achievement.type),
                style: TextStyle(
                  color: typeColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            
            // Progress (if not unlocked)
            if (!isUnlocked && achievement.requiredValue > 1) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: achievement.progress,
                  backgroundColor: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(achievement.color.withOpacity(0.6)),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${achievement.currentValue}/${achievement.requiredValue}',
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(60),
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 80,
            color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
          ),
          const SizedBox(height: 16),
          Text(
            'No achievements yet',
            style: TextStyle(
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Keep tracking to unlock badges!',
            style: TextStyle(
              color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  
  void _showAchievementDetail(Achievement achievement, bool isDark, AchievementService service) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E30) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            
            // Badge
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: achievement.isUnlocked
                    ? LinearGradient(colors: [achievement.color, achievement.color.withOpacity(0.7)])
                    : null,
                color: achievement.isUnlocked ? null : (isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB)),
                shape: BoxShape.circle,
                boxShadow: achievement.isUnlocked ? [
                  BoxShadow(
                    color: achievement.color.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ] : null,
              ),
              child: Icon(
                achievement.icon,
                color: achievement.isUnlocked ? Colors.white : (isDark ? Colors.white38 : const Color(0xFFD1D5DB)),
                size: 48,
              ),
            ).animate().scale(begin: const Offset(0.8, 0.8), duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 20),
            
            // Name
            Text(
              achievement.name,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            // Type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: service.getTypeBadgeColor(achievement.type).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                service.getTypeDisplayName(achievement.type),
                style: TextStyle(
                  color: service.getTypeBadgeColor(achievement.type),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Description
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            
            // Progress or unlocked date
            if (achievement.isUnlocked && achievement.unlockedAt != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: achievement.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: achievement.color.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: achievement.color, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Unlocked ${_formatDate(achievement.unlockedAt!)}',
                      style: TextStyle(
                        color: achievement.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
            else if (!achievement.isUnlocked && achievement.requiredValue > 1)
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: achievement.progress,
                      backgroundColor: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                      valueColor: AlwaysStoppedAnimation<Color>(achievement.color),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${achievement.currentValue} / ${achievement.requiredValue}',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final bool isDark;
  
  _SliverTabBarDelegate(this.tabBar, {required this.isDark});
  
  @override
  double get minExtent => tabBar.preferredSize.height;
  
  @override
  double get maxExtent => tabBar.preferredSize.height;
  
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark ? const Color(0xFF0F0F1E) : const Color(0xFFF8F9FC),
      child: tabBar,
    );
  }
  
  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}

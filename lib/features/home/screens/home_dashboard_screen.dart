import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/constants.dart';
import '../../../core/services/quote_service.dart';
import '../../../providers/stats_providers.dart';
import '../../../providers/ui_mode_provider.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/mode_switcher_bar.dart';
import '../../focus_mode/screens/focus_editor_screen.dart';
import '../../timeline_mode/screens/timeline_screen.dart';
import '../../insights_mode/screens/insights_dashboard_screen.dart';
import '../../search/screens/search_filter_screen.dart';
import '../../calendar/screens/calendar_view_screen.dart';
import '../../settings/screens/settings_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final uiMode = ref.watch(uiModeProvider);
    final stats = ref.watch(userStatsProvider);
    final quote = QuoteService.getTodayQuote();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Dashboard Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_getGreeting(), style: theme.textTheme.bodyMedium),
                          const Text(
                            'Chronicle',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Streak Counter Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(25),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 4),
                                Text(
                                  '${stats.currentStreak} d',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const SearchFilterScreen()),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.calendar_month_outlined),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const CalendarViewScreen()),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Today's Quote Card
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.format_quote_rounded, color: theme.primaryColor, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '"${quote.text}"',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '— ${quote.author}',
                                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // THREE MODE SWITCHER PILL BAR
                  const ModeSwitcherBar(),
                ],
              ),
            ),

            // Dynamic Body Section Based on Selected Mode
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildModeScreen(uiMode),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeScreen(AppUiMode mode) {
    switch (mode) {
      case AppUiMode.focus:
        return const FocusEditorScreen();
      case AppUiMode.timeline:
        return const TimelineScreen();
      case AppUiMode.insights:
        return const InsightsDashboardScreen();
    }
  }
}

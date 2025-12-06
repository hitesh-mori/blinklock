import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/custom_rule.dart';
import '../../widgets/rule_card.dart';
import '../../widgets/rule_dialog.dart';

class RulesTab extends StatefulWidget {
  final List<CustomRule> customRules;
  final bool isMonitoring;
  final Function(CustomRule) onRuleAdded;
  final Function(CustomRule) onRuleUpdated;
  final Function(CustomRule) onRuleDeleted;
  final Future<void> Function() onCheckAccessibility;
  final Future<Map<dynamic, dynamic>?> Function() onPickRingtone;

  const RulesTab({
    super.key,
    required this.customRules,
    required this.isMonitoring,
    required this.onRuleAdded,
    required this.onRuleUpdated,
    required this.onRuleDeleted,
    required this.onCheckAccessibility,
    required this.onPickRingtone,
  });

  @override
  State<RulesTab> createState() => _RulesTabState();
}

class _RulesTabState extends State<RulesTab> {
  final TextEditingController _rulesSearchController = TextEditingController();
  String _rulesSearchQuery = '';

  @override
  void dispose() {
    _rulesSearchController.dispose();
    super.dispose();
  }

  List<CustomRule> get _filteredRules {
    if (_rulesSearchQuery.isEmpty) return widget.customRules;
    final query = _rulesSearchQuery.toLowerCase();
    return widget.customRules.where((rule) {
      return rule.name.toLowerCase().contains(query) ||
          rule.triggers.any((t) => t.toLowerCase().contains(query)) ||
          rule.action.toLowerCase().contains(query);
    }).toList();
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _handleRuleAction(VoidCallback action) {
    if (widget.isMonitoring) {
      _showSnackbar('Please stop monitoring to change rules');
    } else {
      action();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Header with search bar inside
        Container(
          decoration: BoxDecoration(
            color: AppColors.primaryMedium,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Column(
                children: [
                  // Title row
                  Row(
                    children: [
                      const Text(
                        'Custom Rules',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${widget.customRules.where((r) => r.isEnabled).length} active',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => _handleRuleAction(
                          () => showRuleDialog(
                            context,
                            onSave: (newRule) {
                              widget.onRuleAdded(newRule);
                              _showSnackbar('Rule created: ${newRule.name}');
                            },
                            onCheckAccessibility: widget.onCheckAccessibility,
                            onPickRingtone: widget.onPickRingtone,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search bar inside header
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: const BoxDecoration(color: Colors.white),
                      child: TextField(
                        controller: _rulesSearchController,
                        onChanged: (value) {
                          setState(() => _rulesSearchQuery = value);
                        },
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search rules...',
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 15,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Colors.grey[500],
                            size: 22,
                          ),
                          suffixIcon: _rulesSearchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    color: Colors.grey[500],
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    _rulesSearchController.clear();
                                    setState(() => _rulesSearchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Rules list
        Expanded(
          child: widget.customRules.isEmpty
              ? _buildEmptyRulesState(isDark)
              : _filteredRules.isEmpty
              ? _buildNoSearchResultsState(isDark)
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.manual,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  itemCount: _filteredRules.length,
                  itemBuilder: (context, index) {
                    final rule = _filteredRules[index];
                    return RuleCard(
                      rule: rule,
                      isDark: isDark,
                      onToggle: (value) => _handleRuleAction(() {
                        setState(() => rule.isEnabled = value);
                        widget.onRuleUpdated(rule);
                      }),
                      onEdit: () => _handleRuleAction(
                        () => showRuleDialog(
                          context,
                          rule: rule,
                          onSave: (newRule) {
                            widget.onRuleUpdated(newRule);
                            _showSnackbar('Rule updated');
                          },
                          onCheckAccessibility: widget.onCheckAccessibility,
                          onPickRingtone: widget.onPickRingtone,
                        ),
                      ),
                      onDelete: () => _handleRuleAction(() {
                        widget.onRuleDeleted(rule);
                      }),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyRulesState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_fix_high_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No custom rules yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to create your first rule',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSearchResultsState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No rules found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search term',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

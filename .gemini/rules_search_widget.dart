// Search Bar for Custom Rules Screen
// Add this to _MainScreenState

final TextEditingController _rulesSearchController = TextEditingController();
String _rulesSearchQuery = '';

@override
void dispose() {
  _rulesSearchController.dispose();
  // ... other dispose code
  super.dispose();
}

Widget _buildRulesSearchBar(bool isDark) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    ),
    child: Row(
      children: [
        Icon(
          Icons.search,
          color: isDark
              ? AppColors.textDarkSecondary
              : AppColors.textLightSecondary,
          size: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _rulesSearchController,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? AppColors.textDark : AppColors.textLight,
            ),
            decoration: InputDecoration(
              hintText: 'Search rules...',
              hintStyle: TextStyle(
                color: isDark
                    ? AppColors.textDarkSecondary
                    : AppColors.textLightSecondary,
              ),
              border: InputBorder.none,
              isDense: true,
            ),
            onChanged: (value) {
              setState(() {
                _rulesSearchQuery = value.toLowerCase();
              });
            },
          ),
        ),
        if (_rulesSearchQuery.isNotEmpty)
          IconButton(
            icon: Icon(
              Icons.clear,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textLightSecondary,
              size: 20,
            ),
            onPressed: () {
              _rulesSearchController.clear();
              setState(() {
                _rulesSearchQuery = '';
              });
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    ),
  );
}

// Filter rules based on search
List<CustomRule> get _filteredRules {
  if (_rulesSearchQuery.isEmpty) {
    return _customRules;
  }
  return _customRules.where((rule) {
    return rule.name.toLowerCase().contains(_rulesSearchQuery) ||
        rule.trigger.toLowerCase().contains(_rulesSearchQuery) ||
        rule.action.toLowerCase().contains(_rulesSearchQuery);
  }).toList();
}

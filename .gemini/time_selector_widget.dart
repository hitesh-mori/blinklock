// Modern Flexible Time Selector Widget
// Add this to _MainScreenState

String _timeUnit = 'Seconds'; // or 'Minutes', 'Hours'
int _timeValue = 5;

Widget _buildFlexibleTimeSelector(bool isDark) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.timer_outlined,
              color: AppColors.primaryMedium,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              'Response Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Time unit selector and value input
        Row(
          children: [
            // Unit Dropdown
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _timeUnit,
                    isExpanded: true,
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    dropdownColor: isDark
                        ? const Color(0xFF334155)
                        : Colors.white,
                    items: ['Hours', 'Minutes', 'Seconds'].map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: _isMonitoring
                        ? null
                        : (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _timeUnit = newValue;
                                _updateThresholdSeconds();
                              });
                            }
                          },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Number Input
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  enabled: !_isMonitoring,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    isDense: true,
                  ),
                  controller: TextEditingController(
                    text: _timeValue.toString(),
                  ),
                  onChanged: (value) {
                    final intValue = int.tryParse(value);
                    if (intValue != null && intValue > 0) {
                      setState(() {
                        _timeValue = intValue;
                        _updateThresholdSeconds();
                      });
                    }
                  },
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Display calculated total
        Center(
          child: Text(
            'Total: ${_thresholdSeconds}s',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.primaryMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

void _updateThresholdSeconds() async {
  int totalSeconds;
  switch (_timeUnit) {
    case 'Hours':
      totalSeconds = _timeValue * 3600;
      break;
    case 'Minutes':
      totalSeconds = _timeValue * 60;
      break;
    case 'Seconds':
    default:
      totalSeconds = _timeValue;
      break;
  }

  setState(() {
    _thresholdSeconds = totalSeconds;
  });

  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('threshold_seconds', totalSeconds);
}

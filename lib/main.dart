import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

// Custom Hijri Date implementation
class HijriDate {
  final int year;
  final int month;
  final int day;
  
  HijriDate({required this.year, required this.month, required this.day});
  
  // Get day of week (0=Sunday, 1=Monday, etc.)
  int get dayOfWeek {
    // Simple calculation - in reality this would be more complex
    final gregorian = toGregorian();
    return gregorian.weekday % 7; // DateTime.weekday returns 1-7 (1=Monday)
  }
  
  // Get length of current month
  int get lengthOfMonth {
    // Simplified - real implementation would account for leap years
    if (month == 12) return 29; // Dhul Hijjah
    if ([1, 3, 5, 7, 9, 11].contains(month)) return 30;
    return 29;
  }
  
  // Create from Gregorian date
  static HijriDate fromGregorian(DateTime gregorian) {
    // Simplified conversion - real implementation would be more accurate
    final julianDay = _toJulianDay(gregorian);
    final hijriDay = _julianDayToHijri(julianDay);
    return HijriDate(
      year: hijriDay['year']!,
      month: hijriDay['month']!,
      day: hijriDay['day']!,
    );
  }
  
  // Convert to Gregorian date
  DateTime toGregorian() {
    // Simplified conversion
    final julianDay = _hijriToJulianDay(year, month, day);
    return _fromJulianDay(julianDay);
  }
  
  // Create a clone
  HijriDate clone() {
    return HijriDate(year: year, month: month, day: day);
  }
  
  // Static helper methods for date conversion
  static int _toJulianDay(DateTime date) {
    final a = (14 - date.month) ~/ 12;
    final y = date.year + 4800 - a;
    final m = date.month + 12 * a - 3;
    return date.day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
  }
  
  static DateTime _fromJulianDay(int jd) {
    final a = jd + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + m ~/ 10;
    return DateTime(year, month, day);
  }
  
  static Map<String, int> _julianDayToHijri(int jd) {
    // Simplified conversion - approximate
    final int hijriEpoch = 1948439; // Approximate
    final daysSinceEpoch = jd - hijriEpoch;
    final cycles = daysSinceEpoch ~/ 10631; // 30-year cycle
    final remainingDays = daysSinceEpoch % 10631;
    
    final yearInCycle = (remainingDays ~/ 354);
    final year = 1 + cycles * 30 + yearInCycle;
    final int dayOfYear = remainingDays % 354;
    
    int month = 1;
    int day = dayOfYear;
    final monthLengths = [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29];
    
    for (int i = 0; i < monthLengths.length; i++) {
      if (day <= monthLengths[i]) {
        month = i + 1;
        break;
      }
      day -= monthLengths[i];
    }
    
    return {'year': year, 'month': month, 'day': day};
  }
  
  static int _hijriToJulianDay(int year, int month, int day) {
    // Simplified conversion
    final hijriEpoch = 1948439;
    final cycles = (year - 1) ~/ 30;
    final yearInCycle = (year - 1) % 30;
    final daysInCycles = cycles * 10631;
    final daysInYears = yearInCycle * 354;
    
    final monthLengths = [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29];
    int daysInMonths = 0;
    for (int i = 0; i < month - 1; i++) {
      daysInMonths += monthLengths[i];
    }
    
    return hijriEpoch + daysInCycles + daysInYears + daysInMonths + day - 1;
  }
  
  static HijriDate now() {
    return HijriDate.fromGregorian(DateTime.now());
  }
}

void main() {
  // Initialize Arabic locale for date formatting
  initializeDateFormatting('ar', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hijri Calendar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Arial', // You can change to a better Arabic font
      ),
      // English localization
      locale: const Locale('en', 'US'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'SA'), // Arabic (Saudi Arabia)
        Locale('en', 'US'), // English (US)
      ],
      home: const HijriCalendarApp(),
    );
  }
}

class HijriCalendarApp extends StatefulWidget {
  const HijriCalendarApp({super.key});

  @override
  State<HijriCalendarApp> createState() => _HijriCalendarAppState();
}

class _HijriCalendarAppState extends State<HijriCalendarApp> {
  HijriDate? _selectedHijriDate;
  DateTime? _selectedGregorianDate;

  @override
  void initState() {
    super.initState();
    // Set initial date to today
    _selectedGregorianDate = DateTime.now();
    _selectedHijriDate = HijriDate.fromGregorian(_selectedGregorianDate!);
  }

  // Convert Gregorian to Hijri
  void _convertToHijri(DateTime gregorianDate) {
    setState(() {
      _selectedGregorianDate = gregorianDate;
      _selectedHijriDate = HijriDate.fromGregorian(gregorianDate);
    });
  }

  // Convert Hijri to Gregorian
  void _convertToGregorian(HijriDate hijriDate) {
    setState(() {
      _selectedHijriDate = hijriDate;
      _selectedGregorianDate = hijriDate.toGregorian();
    });
  }

  // Show Gregorian date picker
  Future<void> _showGregorianDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedGregorianDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('en', 'US'),
      helpText: 'Select Gregorian Date',
      cancelText: 'Cancel',
      confirmText: 'OK',
      fieldLabelText: 'Date',
      fieldHintText: 'MM/DD/YYYY',
      errorFormatText: 'Invalid format',
      errorInvalidText: 'Invalid date',
    );

    if (picked != null) {
      _convertToHijri(picked);
    }
  }

  // Show Hijri date picker (custom implementation)
  Future<void> _showHijriDatePicker() async {
    final HijriDate? picked = await showDialog<HijriDate>(
      context: context,
      builder: (BuildContext context) {
        return HijriDatePickerDialog(
          initialDate: _selectedHijriDate ?? HijriDate.now(),
          onDateSelected: (HijriDate date) {
            Navigator.of(context).pop(date);
          },
        );
      },
    );

    if (picked != null) {
      _convertToGregorian(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hijri Calendar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.calendar_month,
                    size: 48,
                    color: Colors.green,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Date Conversion',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    'Between Gregorian and Hijri Calendars',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Gregorian Section
            _buildDateCard(
              title: 'Gregorian Calendar',
              date: _selectedGregorianDate != null
                  ? DateFormat('dd/MM/yyyy', 'en').format(_selectedGregorianDate!)
                  : 'Select Date',
              icon: Icons.calendar_today,
              color: Colors.blue,
              onTap: _showGregorianDatePicker,
            ),
            const SizedBox(height: 16),

            // Hijri Section
            _buildDateCard(
              title: 'Hijri Calendar',
              date: _selectedHijriDate != null
                  ? '${_selectedHijriDate!.day} ${_getHijriMonthName(_selectedHijriDate!.month)} ${_selectedHijriDate!.year} AH'
                  : 'Select Date',
              icon: Icons.mosque,
              color: Colors.green,
              onTap: _showHijriDatePicker,
            ),
            const SizedBox(height: 16),
            
            // Hijri Year Selector
            _buildYearSelectorCard(),
            const SizedBox(height: 24),

            // Conversion Info
            if (_selectedHijriDate != null && _selectedGregorianDate != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Conversion Information:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gregorian: ${DateFormat('EEEE, MMMM dd, yyyy', 'en').format(_selectedGregorianDate!)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Hijri: ${_selectedHijriDate!.day} ${_getHijriMonthName(_selectedHijriDate!.month)} ${_selectedHijriDate!.year} AH',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Day: ${_getHijriDayName(_selectedHijriDate!.dayOfWeek)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard({
    required String title,
    required String date,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildYearSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_view_month, size: 32, color: Colors.orange),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hijri Year Selector',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                DropdownButton<int>(
                  value: _selectedHijriDate?.year,
                  hint: Text('Select Year'),
                  isExpanded: true,
                  underline: Container(),
                  items: List.generate(100, (index) {
                    int year = (_selectedHijriDate?.year ?? 1447) - 50 + index;
                    return DropdownMenuItem(
                      value: year,
                      child: Text('$year AH'),
                    );
                  }),
                  onChanged: (int? newValue) {
                    if (newValue != null && _selectedHijriDate != null) {
                      setState(() {
                        _selectedHijriDate = HijriDate(
                          year: newValue,
                          month: _selectedHijriDate!.month,
                          day: _selectedHijriDate!.day,
                        );
                        _selectedGregorianDate = _selectedHijriDate!.toGregorian();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getHijriMonthName(int month) {
    const months = [
      'Muharram', 'Safar', 'Rabi\' al-Awwal', 'Rabi\' al-Thani',
      'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Sha\'ban',
      'Ramadan', 'Shawwal', 'Dhu al-Qa\'dah', 'Dhu al-Hijjah'
    ];
    return months[month - 1];
  }

  String _getHijriDayName(int dayOfWeek) {
    const days = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday'
    ];
    // HijriCalendar.dayOfWeek returns 1-7 (1=Sunday)
    return days[(dayOfWeek - 1) % 7];
  }
}

// Custom Hijri Date Picker Dialog
class HijriDatePickerDialog extends StatefulWidget {
  final HijriDate initialDate;
  final Function(HijriDate) onDateSelected;

  const HijriDatePickerDialog({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
  });

  @override
  State<HijriDatePickerDialog> createState() => _HijriDatePickerDialogState();
}

class _HijriDatePickerDialogState extends State<HijriDatePickerDialog> {
  late HijriDate _currentDate;
  late HijriDate _selectedDate;
  bool _showYearPicker = false;

  static const int _minYear = 1300;
  static const int _maxYear = 1600;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.initialDate.clone();
    _selectedDate = widget.initialDate.clone();
  }

  void _changeMonth(int delta) {
    setState(() {
      int newMonth = _currentDate.month + delta;
      int newYear = _currentDate.year;
      
      if (newMonth > 12) {
        newMonth = 1;
        newYear = _currentDate.year + 1;
      } else if (newMonth < 1) {
        newMonth = 12;
        newYear = _currentDate.year - 1;
      }
      
      _currentDate = HijriDate(
        year: newYear,
        month: newMonth,
        day: 1,
      );
    });
  }

  void _changeYear(int delta) {
    setState(() {
      int newYear = _currentDate.year + delta;
      if (newYear >= _minYear && newYear <= _maxYear) {
        _currentDate = HijriDate(
          year: newYear,
          month: _currentDate.month,
          day: 1,
        );
      }
    });
  }

  void _selectYear(int year) {
    setState(() {
      _currentDate = HijriDate(
        year: year,
        month: _currentDate.month,
        day: 1,
      );
      _showYearPicker = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Hijri Date'),
      content: SizedBox(
        width: 300,
        height: 400,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: _showYearPicker 
                      ? () => _changeYear(-1)
                      : () => _changeMonth(-1),
                ),
                GestureDetector(
                  onTap: () => setState(() => _showYearPicker = !_showYearPicker),
                  child: Text(
                    _showYearPicker 
                        ? '${_currentDate.year} AH'
                        : '${_getHijriMonthName(_currentDate.month)} ${_currentDate.year} AH',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios),
                  onPressed: _showYearPicker 
                      ? () => _changeYear(1)
                      : () => _changeMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: _showYearPicker ? _buildYearPicker() : _buildCalendarGrid(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            widget.onDateSelected(_selectedDate);
          },
          child: const Text('OK'),
        ),
      ],
    );
  }

  Widget _buildYearPicker() {
    final years = List.generate(
      _maxYear - _minYear + 1,
      (index) => _minYear + index,
    );

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 2,
      ),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final isSelected = year == _currentDate.year;

        return GestureDetector(
          onTap: () => _selectYear(year),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected ? Colors.green : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.green : Colors.grey[300]!,
              ),
            ),
            child: Center(
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = _currentDate.lengthOfMonth;
    final firstDayOfMonth = HijriDate(
      year: _currentDate.year,
      month: _currentDate.month,
      day: 1,
    ).dayOfWeek;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: 42, // 6 weeks
      itemBuilder: (context, index) {
        final dayNumber = index - firstDayOfMonth + 1;
        
        if (dayNumber <= 0 || dayNumber > daysInMonth) {
          return const SizedBox();
        }

        final isSelected = dayNumber == _selectedDate.day &&
            _currentDate.month == _selectedDate.month &&
            _currentDate.year == _selectedDate.year;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = HijriDate(
                year: _currentDate.year,
                month: _currentDate.month,
                day: dayNumber.toInt(),
              );
            });
          },
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected ? Colors.green : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getHijriMonthName(int month) {
    const months = [
      'Muharram', 'Safar', 'Rabi\' al-Awwal', 'Rabi\' al-Thani',
      'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Sha\'ban',
      'Ramadan', 'Shawwal', 'Dhu al-Qa\'dah', 'Dhu al-Hijjah'
    ];
    return months[month - 1];
  }
}

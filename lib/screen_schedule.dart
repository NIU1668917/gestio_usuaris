// lib/screen_schedule.dart
import 'package:flutter/material.dart';
import 'data.dart';

class ScreenSchedule extends StatefulWidget {
  final UserGroup userGroup;
  const ScreenSchedule({Key? key, required this.userGroup}) : super(key: key);

  @override
  State<ScreenSchedule> createState() => _ScreenScheduleState();
}

class _ScreenScheduleState extends State<ScreenSchedule> {
  late DateTime _fromDate;
  late DateTime _toDate;
  late TimeOfDay _fromTime;
  late TimeOfDay _toTime;
  late List<bool> _weekdaysSelected; // index 0 = Monday .. 6 = Sunday

  // Color principal - ajústalo si quieres otro tono exacto
  static const Color _appBlue = Color(0xFF0D6EA8);

  @override
  void initState() {
    super.initState();
    final sched = widget.userGroup.schedule;
    if (sched is Schedule) {
      _fromDate = sched.fromDate;
      _toDate = sched.toDate;
      _fromTime = sched.fromTime;
      _toTime = sched.toTime;
      _weekdaysSelected = List<bool>.generate(7, (i) => sched.weekdays.contains(i + 1));
    } else {
      final now = DateTime.now();
      _fromDate = now;
      _toDate = now.add(const Duration(days: 365));
      _fromTime = const TimeOfDay(hour: 0, minute: 0);
      _toTime = const TimeOfDay(hour: 23, minute: 59);
      _weekdaysSelected = List<bool>.filled(7, true);
    }
  }

  // ----------------------
  // Date pickers (calendar)
  // ----------------------
  Future<void> _pickFromDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _fromDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: _dialogThemeBuilder,
    );
    if (d != null) {
      // behavior requested (slide 22):
      // If user selects a fromDate that is AFTER toDate -> show alert and DO NOT change toDate.
      if (d.isAfter(_toDate)) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (c) => AlertDialog(
            title: const Text('Range date'),
            content: const SingleChildScrollView(
              child: ListBody(
                children: [
                  Text('The Form Date is after the To Date.'),
                  SizedBox(height: 8),
                  Text('Please, select a new date range.'),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('Accept'),
                onPressed: () => Navigator.of(c).pop(),
              ),
            ],
          ),
        );
        // do not apply the picked date (user must pick a valid one)
        return;
      }

      setState(() {
        _fromDate = d;
        // Do NOT auto-change _toDate to _fromDate
      });
    }
  }

  Future<void> _pickToDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _toDate,
      firstDate: _fromDate,
      lastDate: DateTime(2100),
      builder: _dialogThemeBuilder,
    );
    if (d != null) {
      setState(() => _toDate = d);
    }
  }

  // ----------------------
  // Time pickers (force dial) - versiones corregidas
  // ----------------------
  Future<void> _pickFromTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _fromTime,
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(primary: _appBlue),
          timePickerTheme: TimePickerThemeData(
            dialBackgroundColor: Colors.grey.shade100,
            hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            hourMinuteTextColor: Colors.black87,
            dialHandColor: _appBlue,
            dialTextColor: Colors.black87,
            dayPeriodTextColor: _appBlue,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        );
        return Theme(data: theme, child: child ?? const SizedBox.shrink());
      },
    );

    if (picked != null) {
      setState(() => _fromTime = picked);
    }
  }

  Future<void> _pickToTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _toTime,
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context).copyWith(
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(primary: _appBlue),
          timePickerTheme: TimePickerThemeData(
            dialBackgroundColor: Colors.grey.shade100,
            hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            hourMinuteTextColor: Colors.black87,
            dialHandColor: _appBlue,
            dialTextColor: Colors.black87,
            dayPeriodTextColor: _appBlue,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        );
        return Theme(data: theme, child: child ?? const SizedBox.shrink());
      },
    );

    if (picked != null) {
      setState(() => _toTime = picked);
    }
  }

  // ----------------------
  // Helpers & formatters
  // ----------------------
  String _fmtDate(DateTime d) => "${d.day}/${d.month}/${d.year}";
  String _fmtTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  void _toggleWeekday(int idx) => setState(() => _weekdaysSelected[idx] = !_weekdaysSelected[idx]);

  // Theme builder for date picker to align color
  Widget _dialogThemeBuilder(BuildContext context, Widget? child) {
    final ThemeData theme = Theme.of(context).copyWith(
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(primary: _appBlue),
      dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    );
    return Theme(data: theme, child: child ?? const SizedBox.shrink());
  }

  // ----------------------
  // Submit: validate and save into widget.userGroup.schedule
  // ----------------------
  void _onSubmit() {
    if (_toDate.isBefore(_fromDate)) {
      _showAlert('Date error', 'End date must be the same or after start date.');
      return;
    }
    // Compare times on a fixed day for ordering
    final dtFrom = DateTime(2000, 1, 1, _fromTime.hour, _fromTime.minute);
    final dtTo = DateTime(2000, 1, 1, _toTime.hour, _toTime.minute);
    if (!dtTo.isAfter(dtFrom)) {
      _showAlert('Time error', 'End time must be after start time.');
      return;
    }

    final selectedWeekdays = <int>[];
    for (int i = 0; i < 7; i++) if (_weekdaysSelected[i]) selectedWeekdays.add(i + 1);

    // Use the Schedule constructor you defined
    widget.userGroup.schedule = Schedule(selectedWeekdays, _fromDate, _toDate, _fromTime, _toTime);

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    setState(() {}); // remain on screen and refresh UI
  }

  void _showAlert(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('OK'))],
      ),
    );
  }

  // Small reusable row with label / value / circular icon button
  Widget _buildRow({required String label, required String value, required VoidCallback onTap, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          SizedBox(width: 72, child: Text(label, style: const TextStyle(fontSize: 16))),
          Expanded(child: Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
              child: Icon(icon, color: _appBlue, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // Weekday circle style
  Widget _weekdayCircle(String letter, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 20,
        backgroundColor: selected ? _appBlue : Colors.white,
        child: Text(letter, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ----------------------
  // Build UI
  // ----------------------
  @override
  Widget build(BuildContext context) {
    // Make local Theme so AppBar and date/time pickers align with app color
    return Theme(
      data: Theme.of(context).copyWith(
        appBarTheme: AppBarTheme(backgroundColor: _appBlue, foregroundColor: Colors.white),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue).copyWith(primary: _appBlue),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Schedule ${widget.userGroup.name}'),
          // no drawer -> back arrow appears automatically
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildRow(label: 'From', value: _fmtDate(_fromDate), onTap: _pickFromDate, icon: Icons.calendar_today),
              _buildRow(label: 'To', value: _fmtDate(_toDate), onTap: _pickToDate, icon: Icons.calendar_today),

              const SizedBox(height: 8),
              const Padding(padding: EdgeInsets.only(bottom: 6), child: Text('Weekdays', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              Center(
                child: Wrap(
                  spacing: 12,
                  children: [
                    _weekdayCircle('M', _weekdaysSelected[0], () => _toggleWeekday(0)),
                    _weekdayCircle('T', _weekdaysSelected[1], () => _toggleWeekday(1)),
                    _weekdayCircle('W', _weekdaysSelected[2], () => _toggleWeekday(2)),
                    _weekdayCircle('T', _weekdaysSelected[3], () => _toggleWeekday(3)),
                    _weekdayCircle('F', _weekdaysSelected[4], () => _toggleWeekday(4)),
                    _weekdayCircle('S', _weekdaysSelected[5], () => _toggleWeekday(5)),
                    _weekdayCircle('S', _weekdaysSelected[6], () => _toggleWeekday(6)),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _buildRow(label: 'From', value: _fmtTime(_fromTime), onTap: _pickFromTime, icon: Icons.access_time),
              _buildRow(label: 'To', value: _fmtTime(_toTime), onTap: _pickToTime, icon: Icons.access_time),

              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _appBlue,
                      elevation: 3,
                      shape: const StadiumBorder(),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    onPressed: _onSubmit,
                    child: const Text('Submit', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ]),
          ),
        ),
      ),
    );
  }
}

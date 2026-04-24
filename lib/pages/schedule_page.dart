import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/schedule.dart';
import '../models/barge.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({Key? key}) : super(key: key);

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final DataService _dataService = DataService();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Load both schedules and barges when page initializes
    _dataService.loadBarges();
    _dataService.loadSchedules();
  }

  // Delete schedule
  Future<void> _deleteSchedule(String scheduleId) async {
    try {
      await _dataService.deleteSchedule(scheduleId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Schedule deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Show add/edit dialog
  void _showScheduleDialog({Schedule? schedule}) {
    showDialog(
      context: context,
      builder: (context) => _ScheduleDialog(
        schedule: schedule,
        barges: _dataService.bargesCache,
        dataService: _dataService,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Schedule>>(
      stream: _dataService.schedulesStream,
      builder: (context, snapshotSchedules) {
        final allSchedules = snapshotSchedules.data ?? [];
        final filteredSchedules = _dataService.searchSchedules(_searchQuery);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Schedule Management',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00294D),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${filteredSchedules.length} of ${allSchedules.length} schedules',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showScheduleDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Schedule'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0066CC),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Search Bar
              TextField(
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search by port or barge...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE8EAED)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE8EAED)),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // List of Schedules
              if (snapshotSchedules.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshotSchedules.hasError)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEF5350)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Color(0xFFD32F2F),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Error loading schedules',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFD32F2F),
                        ),
                      ),
                    ],
                  ),
                )
              else if (filteredSchedules.isEmpty && allSchedules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB74D)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.schedule_outlined,
                        size: 48,
                        color: Color(0xFFFF6F00),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No schedules found',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF6F00),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create a schedule to get started',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ],
                  ),
                )
              else if (filteredSchedules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E5F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBA68C8)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 48,
                        color: Color(0xFF7B1FA2),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No results for "$_searchQuery"',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7B1FA2),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredSchedules.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final schedule = filteredSchedules[index];
                    return _buildScheduleCard(schedule);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // Build schedule card
  Widget _buildScheduleCard(Schedule schedule) {
    final dayColors = {
      'Monday': const Color(0xFF0066CC),
      'Tuesday': const Color(0xFF0066CC),
      'Wednesday': const Color(0xFF0066CC),
      'Thursday': const Color(0xFF0066CC),
      'Friday': const Color(0xFF0066CC),
      'Saturday': const Color(0xFF00BFA5),
      'Sunday': const Color(0xFFD32F2F),
    };

    final dayColor = dayColors[schedule.dayOfWeek] ?? const Color(0xFF0066CC);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
        border: Border.all(
          color: dayColor.withValues(alpha: 0.2),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          // Day badge
          Container(
            width: 100,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: dayColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  schedule.dayOfWeek.substring(0, 3).toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: dayColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  schedule.dayOfWeek,
                  style: TextStyle(
                    fontSize: 11,
                    color: dayColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),

          // Schedule details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule,
                        color: Color(0xFF0066CC), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      schedule.departureTime,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00294D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Color(0xFF00BFA5), size: 18),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Port',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF666666),
                                ),
                              ),
                              Text(
                                schedule.originPort,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF00294D),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.directions_boat,
                              color: Color(0xFFFF6F00), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Barge',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                Text(
                                  schedule.bargeName ?? 'Unknown',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF00294D),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),

          // Actions
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () => _showScheduleDialog(schedule: schedule),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0066CC),
                    side: const BorderSide(color: Color(0xFF0066CC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Schedule?'),
                        content: Text(
                          'Are you sure you want to delete this schedule for ${schedule.dayOfWeek}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _deleteSchedule(schedule.id);
                            },
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Dialog for adding/editing schedule
class _ScheduleDialog extends StatefulWidget {
  final Schedule? schedule;
  final List<Barge> barges;
  final DataService dataService;

  const _ScheduleDialog({
    required this.schedule,
    required this.barges,
    required this.dataService,
  });

  @override
  State<_ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends State<_ScheduleDialog> {
  late TextEditingController _departureTimeController;
  String _selectedBargeId = '';
  String _selectedPort = 'Sasa';
  String _selectedDay = 'Monday';
  bool _isSaving = false;

  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _departureTimeController =
        TextEditingController(text: widget.schedule?.departureTime ?? '');
    _selectedBargeId = widget.schedule?.bargeId ?? '';
    _selectedPort = widget.schedule?.originPort ?? 'Sasa';
    _selectedDay = widget.schedule?.dayOfWeek ?? 'Monday';

    // Set default barge if not set
    if (_selectedBargeId.isEmpty && widget.barges.isNotEmpty) {
      _selectedBargeId = widget.barges[0].id;
    }
  }

  @override
  void dispose() {
    _departureTimeController.dispose();
    super.dispose();
  }

  // Save schedule
  Future<void> _saveSchedule() async {
    if (_departureTimeController.text.isEmpty || _selectedBargeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please fill all fields')),
      );
      return;
    }

    // Validate time format
    if (!_isValidTimeFormat(_departureTimeController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please use HH:MM format')),
      );
      return;
    }

    try {
      setState(() => _isSaving = true);

      final schedule = Schedule(
        id: widget.schedule?.id ?? '',
        bargeId: _selectedBargeId,
        originPort: _selectedPort,
        departureTime: _departureTimeController.text,
        dayOfWeek: _selectedDay,
      );

      if (widget.schedule == null) {
        // Create new schedule
        await widget.dataService.createSchedule(schedule);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Schedule created successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Update existing schedule
        await widget.dataService.updateSchedule(widget.schedule!.id, schedule);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Schedule updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  bool _isValidTimeFormat(String time) {
    final regex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    return regex.hasMatch(time);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.schedule == null ? 'Add Schedule' : 'Edit Schedule'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedDay,
                decoration: InputDecoration(
                  labelText: 'Day of Week *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: _days.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() => _selectedDay = newValue);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _departureTimeController,
                decoration: InputDecoration(
                  labelText: 'Departure Time (HH:MM) *',
                  hintText: '14:30',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedPort,
                decoration: InputDecoration(
                  labelText: 'Port *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ['Sasa', 'Samal']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() => _selectedPort = newValue);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedBargeId.isEmpty && widget.barges.isNotEmpty
                    ? widget.barges[0].id
                    : _selectedBargeId,
                decoration: InputDecoration(
                  labelText: 'Barge *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items:
                    widget.barges.map<DropdownMenuItem<String>>((Barge barge) {
                  return DropdownMenuItem<String>(
                    value: barge.id,
                    child: Text(barge.name),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() => _selectedBargeId = newValue);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveSchedule,
          child: Text(_isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:chromashift/models/types.dart';
import 'package:chromashift/constants.dart';
import 'package:uuid/uuid.dart';

class EditSlotDialog extends StatefulWidget {
  final TimeSlot? slot;
  final bool isDarkMode;
  final Function(TimeSlot) onSave;

  const EditSlotDialog({
    super.key,
    this.slot,
    required this.isDarkMode,
    required this.onSave,
  });

  @override
  State<EditSlotDialog> createState() => _EditSlotDialogState();
}

class _EditSlotDialogState extends State<EditSlotDialog> {
  late TextEditingController _nameController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late TimePeriodType _selectedType;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.slot?.name ?? '');

    if (widget.slot != null) {
      _startTime = _parseTime(widget.slot!.startTime);
      _endTime = _parseTime(widget.slot!.endTime);
      _selectedType = widget.slot!.type;
    } else {
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      _endTime = const TimeOfDay(hour: 17, minute: 0);
      _selectedType = TimePeriodType.morning;
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: widget.isDarkMode
              ? ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: colorPersianOrange,
                    onPrimary: Colors.white,
                    surface: Color(0xFF0C252B),
                    onSurface: Colors.white,
                  ),
                )
              : ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: colorPersianOrange,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: textPrimaryLight,
                  ),
                ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryTextColor = widget.isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = widget.isDarkMode ? textSecondaryDark : textSecondaryLight;

    return AlertDialog(
      backgroundColor: widget.isDarkMode ? const Color(0xFF0C252B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.slot == null ? 'Add Period' : 'Edit Period',
        style: TextStyle(
          color: primaryTextColor,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: primaryTextColor),
                decoration: InputDecoration(
                  labelText: 'Period Name',
                  hintText: 'e.g. Work, Sunset, Focus',
                  labelStyle: TextStyle(color: secondaryTextColor),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: widget.isDarkMode ? borderDark : borderLight,
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: colorPersianOrange,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name for this period';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              Text(
                'Period Type',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TimePeriodType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return ChoiceChip(
                    label: Text(type.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedType = type);
                      }
                    },
                    selectedColor: colorPersianOrange.withValues(alpha: 0.2),
                    backgroundColor: widget.isDarkMode
                        ? const Color(0xFF071B20)
                        : const Color(0xFFF1F5F9),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? colorPersianOrange
                          : secondaryTextColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isSelected ? colorPersianOrange : (widget.isDarkMode ? borderDark : borderLight),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TimeSelector(
                    label: 'Starts at',
                    time: _startTime,
                    onTap: () => _selectTime(true),
                    isDarkMode: widget.isDarkMode,
                  ),
                  _TimeSelector(
                    label: 'Ends at',
                    time: _endTime,
                    onTap: () => _selectTime(false),
                    isDarkMode: widget.isDarkMode,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(color: secondaryTextColor),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorPersianOrange,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              if (_startTime.hour == _endTime.hour && _startTime.minute == _endTime.minute) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Start time and end time cannot be identical.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                return;
              }

              final newSlot = TimeSlot(
                id: widget.slot?.id ?? const Uuid().v4(),
                name: _nameController.text.trim(),
                startTime: _formatTime(_startTime),
                endTime: _formatTime(_endTime),
                type: _selectedType,
                isEnabled: widget.slot?.isEnabled ?? true,
                wallpapers: widget.slot?.wallpapers ?? [],
                activeWallpaperIndex: widget.slot?.activeWallpaperIndex ?? 0,
              );

              widget.onSave(newSlot);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _TimeSelector extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _TimeSelector({
    required this.label,
    required this.time,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF071B20) : const Color(0xFFF1F5F9),
              border: Border.all(
                color: isDarkMode ? borderDark : borderLight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: primaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

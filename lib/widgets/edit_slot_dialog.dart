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
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.slot?.name ?? '');

    if (widget.slot != null) {
      _startTime = _parseTime(widget.slot!.startTime);
      _endTime = _parseTime(widget.slot!.endTime);
    } else {
      _startTime = const TimeOfDay(hour: 9, minute: 0);
      _endTime = const TimeOfDay(hour: 17, minute: 0);
    }
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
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
          data:
              widget.isDarkMode
                  ? ThemeData.dark().copyWith(
                    colorScheme: ColorScheme.dark(
                      primary: colorPersianOrange,
                      onPrimary: Colors.white,
                      surface: colorGunmetal,
                      onSurface: Colors.white,
                    ),
                  )
                  : ThemeData.light().copyWith(
                    colorScheme: ColorScheme.light(
                      primary: colorCaribbeanCurrent,
                      onPrimary: Colors.white,
                      surface: Colors.white,
                      onSurface: Colors.black,
                    ),
                  ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (mounted) {
        setState(() {
          if (isStart) {
            _startTime = picked;
          } else {
            _endTime = picked;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor:
          widget.isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.slot == null ? 'Add Time Slot' : 'Edit Time Slot',
        style: TextStyle(
          color: widget.isDarkMode ? Colors.white : colorGunmetal,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              style: TextStyle(
                color: widget.isDarkMode ? Colors.white : Colors.black,
              ),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: TextStyle(
                  color:
                      widget.isDarkMode
                          ? Colors.white.withValues(alpha: 0.6)
                          : Colors.black54,
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color:
                        widget.isDarkMode
                            ? Colors.white.withValues(alpha: 0.3)
                            : Colors.black12,
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color:
                        widget.isDarkMode
                            ? colorPersianOrange
                            : colorCaribbeanCurrent,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TimeSelector(
                  label: 'Start Time',
                  time: _startTime,
                  onTap: () => _selectTime(true),
                  isDarkMode: widget.isDarkMode,
                ),
                _TimeSelector(
                  label: 'End Time',
                  time: _endTime,
                  onTap: () => _selectTime(false),
                  isDarkMode: widget.isDarkMode,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(
              color:
                  widget.isDarkMode
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.grey,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // Create or update slot
              final newSlot = TimeSlot(
                id: widget.slot?.id ?? const Uuid().v4(),
                name: _nameController.text,
                startTime: _formatTime(_startTime),
                endTime: _formatTime(_endTime),
                // Default to 'morning' type or maintain existing, purely for cosmetic if we used types for visuals
                type: widget.slot?.type ?? TimePeriodType.morning,
                isEnabled: widget.slot?.isEnabled ?? true,
                wallpapers: widget.slot?.wallpapers ?? [],
                activeWallpaperIndex: widget.slot?.activeWallpaperIndex ?? 0,
              );

              widget.onSave(newSlot);
              Navigator.of(context).pop();
            }
          },
          child: Text(
            'Save',
            style: TextStyle(
              color:
                  widget.isDarkMode
                      ? colorPersianOrange
                      : colorCaribbeanCurrent,
              fontWeight: FontWeight.bold,
            ),
          ),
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
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color:
                  isDarkMode
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isDarkMode
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.black12,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : colorGunmetal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

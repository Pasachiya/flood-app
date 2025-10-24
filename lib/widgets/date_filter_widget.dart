import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

enum DateFilterType { day, week, custom }

class DateFilterWidget extends StatefulWidget {
  final Function(DateTime startDate, DateTime endDate) onFilterChanged;

  const DateFilterWidget({Key? key, required this.onFilterChanged})
    : super(key: key);

  @override
  State<DateFilterWidget> createState() => _DateFilterWidgetState();
}

class _DateFilterWidgetState extends State<DateFilterWidget> {
  DateFilterType _selectedFilter = DateFilterType.day;
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  @override
  void initState() {
    super.initState();
    _applyFilter();
  }

  void _applyFilter() {
    DateTime startDate;
    DateTime endDate = DateTime.now();

    switch (_selectedFilter) {
      case DateFilterType.day:
        startDate = Helpers.getStartOfDay(endDate);
        break;
      case DateFilterType.week:
        startDate = Helpers.getStartOfWeek(
          endDate,
        ).subtract(const Duration(days: 7));
        break;
      case DateFilterType.custom:
        if (_customStartDate != null && _customEndDate != null) {
          startDate = _customStartDate!;
          endDate = _customEndDate!;
        } else {
          return;
        }
        break;
    }

    widget.onFilterChanged(startDate, endDate);
  }

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppConstants.primaryColor,
              surface: AppConstants.surfaceColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customStartDate = picked.start;
        _customEndDate = picked.end;
        _selectedFilter = DateFilterType.custom;
      });
      _applyFilter();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFilterChip('Day', DateFilterType.day),
          const SizedBox(width: 8),
          _buildFilterChip('Week', DateFilterType.week),
          const SizedBox(width: 8),
          _buildCustomFilterChip(),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, DateFilterType type) {
    final isSelected = _selectedFilter == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = type;
        });
        _applyFilter();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppConstants.primaryColor
                  : AppConstants.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppConstants.primaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomFilterChip() {
    final isSelected = _selectedFilter == DateFilterType.custom;
    final hasCustomDates = _customStartDate != null && _customEndDate != null;

    return GestureDetector(
      onTap: _selectCustomDateRange,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppConstants.primaryColor
                  : AppConstants.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 14,
              color: isSelected ? Colors.white : AppConstants.primaryColor,
            ),
            const SizedBox(width: 6),
            Text(
              hasCustomDates && isSelected
                  ? '${Helpers.formatDate(_customStartDate!)} - ${Helpers.formatDate(_customEndDate!)}'
                  : 'Custom',
              style: TextStyle(
                color: isSelected ? Colors.white : AppConstants.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

bool isLateLogin({TimeOfDay? customTime}) {
  final now = DateTime.now();
  final threshold = customTime ?? const TimeOfDay(hour: 9, minute: 0);
  return now.hour > threshold.hour || (now.hour == threshold.hour && now.minute > threshold.minute);
}

bool isEarlyLogout({TimeOfDay? customTime}) {
  final now = DateTime.now();
  final threshold = customTime ?? const TimeOfDay(hour: 18, minute: 0);
  return now.hour < threshold.hour || (now.hour == threshold.hour && now.minute < threshold.minute);
}

String getLateDuration({TimeOfDay? customTime}) {
  final now = DateTime.now();
  final threshold = customTime ?? const TimeOfDay(hour: 9, minute: 0);
  final officeStart = DateTime(now.year, now.month, now.day, threshold.hour, threshold.minute);

  if (now.isBefore(officeStart)) {
    return "On time";
  }

  final difference = now.difference(officeStart);

  final hours = difference.inHours;
  final minutes = difference.inMinutes.remainder(60);

  if (hours > 0) {
    return "Late by $hours :${minutes.toString().padLeft(2, '0')} min";
  } else {
    return "Late by $hours :$minutes min";
  }
}

TimeOfDay parseTimeOfDay(String timeStr) {
  final parts = timeStr.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String formatTimeString(String timeStr) {
  try {
    final tod = parseTimeOfDay(timeStr);
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return "$hour:$minute $period";
  } catch (e) {
    return timeStr;
  }
}

bool isWithinLogoutThreshold(String logoutTimeStr) {
  try {
    final now = DateTime.now();
    final logoutTime = parseTimeOfDay(logoutTimeStr);
    final logoutDateTime = DateTime(now.year, now.month, now.day, logoutTime.hour, logoutTime.minute);
    
    // Calculate 30 minutes before logout
    final threshold = logoutDateTime.subtract(const Duration(minutes: 30));
    
    // We are in the threshold if we are after the threshold
    return now.isAfter(threshold);
  } catch (e) {
    return false;
  }
}

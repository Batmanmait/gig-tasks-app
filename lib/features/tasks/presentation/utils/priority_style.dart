import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';

Color priorityColor(Priority priority) {
  switch (priority) {
    case Priority.low:
      return const Color(0xFF2E7D32);
    case Priority.medium:
      return const Color(0xFFEF6C00);
    case Priority.high:
      return const Color(0xFFC62828);
  }
}

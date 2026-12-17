import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';
import '../providers/task_providers.dart';

/// Status (all / to do / done) and priority filters.
class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onTap(),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<StatusFilter>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: StatusFilter.all, label: Text('All')),
                ButtonSegment(value: StatusFilter.active, label: Text('To do')),
                ButtonSegment(value: StatusFilter.completed, label: Text('Done')),
              ],
              selected: {filter.status},
              onSelectionChanged: (s) => notifier.setStatus(s.first),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                chip('Any priority', filter.priority == null,
                    () => notifier.setPriority(null)),
                for (final p in Priority.values)
                  chip(p.label, filter.priority == p, () => notifier.setPriority(p)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

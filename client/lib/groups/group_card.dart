import 'package:flutter/material.dart';

import '../theme.dart';
import 'group.dart';

class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, required this.onTap});

  final Group group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = group.memberCount;

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 14,
            children: [
              _buildInitial(theme),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      count == 1 ? '1 person' : '$count people',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitial(ThemeData theme) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Chosen by id, so a group keeps its colour if the order changes.
        color: groupColors[group.id % groupColors.length],
        borderRadius: BorderRadius.circular(18),
      ),
      // The name already says it, so screen readers skip the letter.
      child: ExcludeSemantics(
        child: Text(
          // characters, not [0]: an emoji can take more than one position.
          group.name.characters.take(1).toString().toUpperCase(),
          style: theme.appBarTheme.titleTextStyle?.copyWith(fontSize: 24),
        ),
      ),
    );
  }
}

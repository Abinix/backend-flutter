import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/colors.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final done = task.status == 'done';
    final pc   = priorityColor(task.priority);
    final sc   = statusColor(task.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Checkbox
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22, height: 22, margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? kSuccess : Colors.transparent,
                  border: Border.all(
                      color: done ? kSuccess : Colors.grey.shade400, width: 2),
                ),
                child: done ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(task.title, style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 14,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? kMuted : kDark,
                )),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                ],
                const SizedBox(height: 8),
                Wrap(spacing: 5, runSpacing: 4, children: [
                  _badge(priorityLabel(task.priority), pc),
                  _badge(statusLabel(task.status), sc),
                  if (task.dueDate != null)
                    _badge('📅 ${task.dueDate!.substring(0, 10)}', kMuted),
                ]),
              ]),
            ),
            // Actions
            Column(children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: kPrimary, padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onEdit,
              ),
              const SizedBox(height: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                color: kDanger, padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDelete,
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

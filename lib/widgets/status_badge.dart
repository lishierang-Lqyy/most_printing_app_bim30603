import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isLarge;

  const StatusBadge({
    super.key,
    required this.status,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    IconData icon;

    switch (status) {
      case 'Pending':
        bg = Colors.amber.shade50;
        text = Colors.amber.shade900;
        icon = Icons.hourglass_top_rounded;
        break;
      case 'Printing':
        bg = Colors.blue.shade50;
        text = Colors.blue.shade800;
        icon = Icons.print_rounded;
        break;
      case 'Ready for Pick-up':
        bg = Colors.teal.shade50;
        text = Colors.teal.shade800;
        icon = Icons.inventory_2_rounded;
        break;
      case 'Completed':
        bg = Colors.green.shade50;
        text = Colors.green.shade800;
        icon = Icons.check_circle_rounded;
        break;
      case 'Cancelled':
        bg = Colors.red.shade50;
        text = Colors.red.shade800;
        icon = Icons.cancel_rounded;
        break;
      case 'Paid':
        bg = Colors.green.shade50;
        text = Colors.green.shade800;
        icon = Icons.verified_rounded;
        break;
      case 'Unpaid':
        bg = Colors.orange.shade50;
        text = Colors.orange.shade900;
        icon = Icons.pending_actions_rounded;
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade800;
        icon = Icons.info_outline_rounded;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: text.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isLarge ? 16 : 13, color: text),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: text,
              fontSize: isLarge ? 13 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

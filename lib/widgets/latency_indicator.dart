import 'package:flutter/material.dart';

class LatencyIndicator extends StatelessWidget {
  final int latency;

  const LatencyIndicator({
    super.key,
    required this.latency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getColor().withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getColor().withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(),
            size: 14,
            color: _getColor(),
          ),
          const SizedBox(width: 4),
          Text(
            latency > 0 ? '${latency}ms' : '--',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor() {
    if (latency == 0) return Colors.grey;
    if (latency < 20) return Colors.green;
    if (latency < 50) return Colors.lightGreen;
    if (latency < 100) return Colors.orange;
    return Colors.red;
  }

  IconData _getIcon() {
    if (latency == 0) return Icons.signal_cellular_off;
    if (latency < 20) return Icons.signal_cellular_4_bar;
    if (latency < 50) return Icons.signal_cellular_alt;
    if (latency < 100) return Icons.signal_cellular_alt_1_bar;
    return Icons.signal_cellular_0_bar;
  }
}

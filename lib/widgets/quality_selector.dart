import 'package:flutter/material.dart';
import '../providers/streaming_provider.dart';

class QualitySelector extends StatelessWidget {
  final ConnectionQuality currentQuality;
  final Function(ConnectionQuality) onChanged;

  const QualitySelector({
    super.key,
    required this.currentQuality,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: ConnectionQuality.values.map((quality) {
        final isSelected = quality == currentQuality;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(quality),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: quality != ConnectionQuality.ultra ? 8 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.cyanAccent.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? Colors.cyanAccent
                      : Colors.white.withOpacity(0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _getIcon(quality),
                    color: isSelected ? Colors.cyanAccent : Colors.white54,
                    size: 24,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _getName(quality),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? Colors.cyanAccent : Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getSpec(quality),
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected ? Colors.cyanAccent.withOpacity(0.7) : Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _getIcon(ConnectionQuality quality) {
    switch (quality) {
      case ConnectionQuality.low:
        return Icons.speed;
      case ConnectionQuality.medium:
        return Icons.hd;
      case ConnectionQuality.high:
        return Icons.four_k;
      case ConnectionQuality.ultra:
        return Icons.four_k;
    }
  }

  String _getName(ConnectionQuality quality) {
    switch (quality) {
      case ConnectionQuality.low:
        return '流畅';
      case ConnectionQuality.medium:
        return '标准';
      case ConnectionQuality.high:
        return '高清';
      case ConnectionQuality.ultra:
        return '超清';
    }
  }

  String _getSpec(ConnectionQuality quality) {
    switch (quality) {
      case ConnectionQuality.low:
        return '720p/30fps';
      case ConnectionQuality.medium:
        return '1080p/60fps';
      case ConnectionQuality.high:
        return '1080p/60fps';
      case ConnectionQuality.ultra:
        return '1440p/60fps';
    }
  }
}

import 'package:flutter/material.dart';

class ControllerMappingWidget extends StatefulWidget {
  const ControllerMappingWidget({super.key});

  @override
  State<ControllerMappingWidget> createState() => _ControllerMappingWidgetState();
}

class _ControllerMappingWidgetState extends State<ControllerMappingWidget> {
  String _selectedPreset = 'default';
  final Map<String, String> _customMapping = {};

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '手柄映射',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '配置手柄按钮与键盘/鼠标的映射关系',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Preset Selection
          const Text(
            '预设',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPresetChip('默认', 'default'),
                const SizedBox(width: 8),
                _buildPresetChip('Xbox', 'xbox'),
                const SizedBox(width: 8),
                _buildPresetChip('PlayStation', 'ps'),
                const SizedBox(width: 8),
                _buildPresetChip('自定义', 'custom'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Mapping Grid
          const Text(
            '按钮映射',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildMappingRow('A', '键盘 A / 鼠标左键'),
                const Divider(color: Colors.white12),
                _buildMappingRow('B', '键盘 B / 鼠标右键'),
                const Divider(color: Colors.white12),
                _buildMappingRow('X', '键盘 X'),
                const Divider(color: Colors.white12),
                _buildMappingRow('Y', '键盘 Y'),
                const Divider(color: Colors.white12),
                _buildMappingRow('LB', '键盘 Q'),
                const Divider(color: Colors.white12),
                _buildMappingRow('RB', '键盘 E'),
                const Divider(color: Colors.white12),
                _buildMappingRow('LT', 'Shift (按住)'),
                const Divider(color: Colors.white12),
                _buildMappingRow('RT', 'Ctrl (按住)'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Save Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('保存', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, String value) {
    final isSelected = _selectedPreset == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedPreset = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyanAccent.withOpacity(0.2) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.cyanAccent : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.cyanAccent : Colors.white70,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMappingRow(String button, String mapping) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                button,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.arrow_forward, color: Colors.white38, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Text(
                mapping,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white38, size: 20),
            onPressed: () => _showEditDialog(button, mapping),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(String button, String currentMapping) {
    final controller = TextEditingController(text: currentMapping);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: Text('修改 $button 映射', style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: '输入映射键位',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyanAccent,
              foregroundColor: Colors.black,
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

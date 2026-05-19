import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/streaming_provider.dart';
import '../widgets/latency_indicator.dart';
import '../widgets/controller_mapping_widget.dart';

class RSRemoteScreen extends StatefulWidget {
  const RSRemoteScreen({super.key});

  @override
  State<RSRemoteScreen> createState() => _RSRemoteScreenState();
}

class _RSRemoteScreenState extends State<RSRemoteScreen> {
  bool _isConnecting = false;
  bool _enableVirtualMouse = false;
  bool _enableVirtualKeyboard = true;
  double _mouseSensitivity = 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('RS Remote'),
        actions: [
          IconButton(
            icon: const Icon(Icons.gamepad),
            onPressed: () => _showControllerMapping(context),
          ),
        ],
      ),
      body: Consumer<StreamingProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // RS Remote Logo Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [const Color(0xFF6B4EAA), const Color(0xFF9B59B6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.desktop_windows,
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Server Info
                if (provider.currentServer != null) ...[
                  _buildServerCard(provider),
                  const SizedBox(height: 16),
                ],

                // Remote Settings
                const Text(
                  '远程控制设置',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                // Virtual Mouse
                _buildSettingTile(
                  title: '虚拟鼠标',
                  subtitle: '在屏幕上显示虚拟鼠标光标',
                  trailing: Switch(
                    value: _enableVirtualMouse,
                    onChanged: (v) => setState(() => _enableVirtualMouse = v),
                    activeColor: Colors.purpleAccent,
                  ),
                ),
                const SizedBox(height: 12),

                // Virtual Keyboard
                _buildSettingTile(
                  title: '虚拟键盘',
                  subtitle: '点击时显示虚拟键盘',
                  trailing: Switch(
                    value: _enableVirtualKeyboard,
                    onChanged: (v) => setState(() => _enableVirtualKeyboard = v),
                    activeColor: Colors.purpleAccent,
                  ),
                ),
                const SizedBox(height: 12),

                // Mouse Sensitivity
                _buildSettingTile(
                  title: '鼠标灵敏度: ${_mouseSensitivity.toStringAsFixed(1)}x',
                  subtitle: '调整控制器转鼠标的灵敏度',
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: _mouseSensitivity,
                      min: 0.5,
                      max: 3.0,
                      divisions: 5,
                      activeColor: Colors.purpleAccent,
                      onChanged: (v) => setState(() => _mouseSensitivity = v),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Quality Settings
                const Text(
                  '串流质量',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                // Resolution
                _buildSettingTile(
                  title: '分辨率: ${provider.resolution}p',
                  subtitle: '更高分辨率需要更多带宽',
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: provider.resolution.toDouble(),
                      min: 720,
                      max: 2160,
                      divisions: 3,
                      activeColor: Colors.purpleAccent,
                      onChanged: (v) => provider.setResolution(v.round()),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Frame Rate
                _buildSettingTile(
                  title: '帧率: ${provider.frameRate} FPS',
                  subtitle: '高帧率提供更流畅体验',
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: provider.frameRate.toDouble(),
                      min: 30,
                      max: 120,
                      divisions: 3,
                      activeColor: Colors.purpleAccent,
                      onChanged: (v) => provider.setFrameRate(v.round()),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Network Status
                _buildNetworkStatus(provider),
                const SizedBox(height: 32),

                // Start Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isConnecting ? null : () => _startRemote(context, provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.isStreaming 
                          ? Colors.red.shade600 
                          : Colors.purple.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isConnecting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            provider.isStreaming ? '断开连接' : '开始远程',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Controller Mapping Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => _showControllerMapping(context),
                    icon: const Icon(Icons.settings_input_component),
                    label: Text('手柄映射: ${provider.currentMapping?.name ?? "默认"}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildServerCard(StreamingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.dns, color: Colors.purple, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.currentServer!.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${provider.currentServer!.ip}:${provider.currentServer!.port}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          LatencyIndicator(latency: provider.latency),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildNetworkStatus(StreamingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade700.withOpacity(0.3),
            Colors.indigo.shade700.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.signal_cellular_alt, color: Colors.purple, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '连接状态',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.latency > 0 
                      ? '延迟: ${provider.latency}ms - ${_getLatencyQuality(provider.latency)}'
                      : '点击开始连接',
                  style: TextStyle(
                    fontSize: 14,
                    color: provider.latency > 0 
                        ? _getLatencyColor(provider.latency)
                        : Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _testConnection(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('测试'),
          ),
        ],
      ),
    );
  }

  String _getLatencyQuality(int ms) {
    if (ms < 20) return '优秀';
    if (ms < 50) return '良好';
    if (ms < 100) return '一般';
    return '较差';
  }

  Color _getLatencyColor(int ms) {
    if (ms < 20) return Colors.green;
    if (ms < 50) return Colors.lightGreen;
    if (ms < 100) return Colors.orange;
    return Colors.red;
  }

  void _testConnection(StreamingProvider provider) async {
    await Future.delayed(const Duration(seconds: 2));
    provider.updateLatency(18 + (DateTime.now().millisecond % 25));
  }

  void _startRemote(BuildContext context, StreamingProvider provider) async {
    setState(() => _isConnecting = true);
    
    if (provider.isStreaming) {
      provider.stopStreaming();
    } else {
      await provider.startStreaming();
    }
    
    setState(() => _isConnecting = false);
  }

  void _showControllerMapping(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const ControllerMappingWidget(),
    );
  }
}

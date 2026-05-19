import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/streaming_provider.dart';
import '../widgets/latency_indicator.dart';
import '../widgets/quality_selector.dart';

class SteamLinkScreen extends StatefulWidget {
  const SteamLinkScreen({super.key});

  @override
  State<SteamLinkScreen> createState() => _SteamLinkScreenState();
}

class _SteamLinkScreenState extends State<SteamLinkScreen> {
  bool _isConnecting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Steam Link'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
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
                // Steam Logo Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [const Color(0xFF1B5E9B), const Color(0xFF2E8BC0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.games,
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
                QualitySelector(
                  currentQuality: provider.quality,
                  onChanged: provider.setQuality,
                ),
                const SizedBox(height: 24),

                // Low Latency Toggle
                _buildSettingTile(
                  title: '低延迟模式',
                  subtitle: '优化网络传输，减少输入延迟',
                  trailing: Switch(
                    value: provider.lowLatencyMode,
                    onChanged: provider.setLowLatencyMode,
                    activeColor: Colors.cyanAccent,
                  ),
                ),
                const SizedBox(height: 12),

                // Bitrate
                _buildSettingTile(
                  title: '码率: ${provider.bitrate} Mbps',
                  subtitle: '更高码率需要更好的网络',
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: provider.bitrate.toDouble(),
                      min: 5,
                      max: 50,
                      divisions: 9,
                      activeColor: Colors.cyanAccent,
                      onChanged: (v) => provider.setBitrate(v.round()),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Frame Rate
                _buildSettingTile(
                  title: '帧率: ${provider.frameRate} FPS',
                  subtitle: '60FPS需要稳定网络',
                  trailing: SizedBox(
                    width: 150,
                    child: Slider(
                      value: provider.frameRate.toDouble(),
                      min: 30,
                      max: 120,
                      divisions: 3,
                      activeColor: Colors.cyanAccent,
                      onChanged: (v) => provider.setFrameRate(v.round()),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Network Test
                _buildNetworkTest(provider),
                const SizedBox(height: 32),

                // Start Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isConnecting ? null : () => _startStreaming(context, provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.isStreaming 
                          ? Colors.red.shade600 
                          : Colors.blue.shade600,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isConnecting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            provider.isStreaming ? '断开连接' : '开始串流',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Launch Steam Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => _launchSteam(context),
                    icon: const Icon(Icons.launch),
                    label: const Text('启动 Steam 大屏幕模式'),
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
          const Icon(Icons.dns, color: Colors.blue, size: 32),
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

  Widget _buildNetworkTest(StreamingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade700.withOpacity(0.3),
            Colors.blue.shade700.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi, color: Colors.green, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '网络测试',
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
                      : '点击开始测试',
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
            onPressed: () => _testNetwork(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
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

  void _testNetwork(StreamingProvider provider) async {
    // Simulate network test
    await Future.delayed(const Duration(seconds: 2));
    provider.updateLatency(15 + (DateTime.now().millisecond % 30));
  }

  void _startStreaming(BuildContext context, StreamingProvider provider) async {
    setState(() => _isConnecting = true);
    
    if (provider.isStreaming) {
      provider.stopStreaming();
    } else {
      await provider.startStreaming();
    }
    
    setState(() => _isConnecting = false);
  }

  void _launchSteam(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('正在启动 Steam 大屏幕模式...'),
        backgroundColor: Colors.blue,
      ),
    );
    // In real app, this would launch Steam in Big Picture mode
  }
}

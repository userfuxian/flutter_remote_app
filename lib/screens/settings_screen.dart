import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/streaming_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('设置'),
      ),
      body: Consumer<StreamingProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Performance Section
              _buildSectionTitle('性能'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSwitchTile(
                  icon: Icons.speed,
                  title: '低延迟模式',
                  subtitle: '优化输入延迟，牺牲画质',
                  value: provider.lowLatencyMode,
                  onChanged: provider.setLowLatencyMode,
                ),
                const Divider(color: Colors.white12),
                _buildSliderTile(
                  icon: Icons.high_quality,
                  title: '码率',
                  subtitle: '${provider.bitrate} Mbps',
                  value: provider.bitrate.toDouble(),
                  min: 5,
                  max: 50,
                  onChanged: (v) => provider.setBitrate(v.round()),
                ),
                const Divider(color: Colors.white12),
                _buildSliderTile(
                  icon: Icons.refresh,
                  title: '帧率',
                  subtitle: '${provider.frameRate} FPS',
                  value: provider.frameRate.toDouble(),
                  min: 30,
                  max: 120,
                  onChanged: (v) => provider.setFrameRate(v.round()),
                ),
                const Divider(color: Colors.white12),
                _buildSliderTile(
                  icon: Icons.aspect_ratio,
                  title: '分辨率',
                  subtitle: '${provider.resolution}p',
                  value: provider.resolution.toDouble(),
                  min: 720,
                  max: 2160,
                  divisions: 3,
                  onChanged: (v) => provider.setResolution(v.round()),
                ),
              ]),
              const SizedBox(height: 24),

              // Controller Section
              _buildSectionTitle('控制器'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildNavigationTile(
                  icon: Icons.gamepad,
                  title: '手柄映射',
                  subtitle: provider.currentMapping?.name ?? '默认映射',
                  onTap: () => _showControllerSettings(context),
                ),
                const Divider(color: Colors.white12),
                _buildSwitchTile(
                  icon: Icons.vibration,
                  title: '震动反馈',
                  subtitle: '启用控制器震动',
                  value: true,
                  onChanged: (v) {},
                ),
                const Divider(color: Colors.white12),
                _buildSliderTile(
                  icon: Icons.tune,
                  title: '死区',
                  subtitle: '${(provider.currentMapping?.deadzone ?? 0.1).toStringAsFixed(1)}',
                  value: provider.currentMapping?.deadzone ?? 0.1,
                  min: 0.0,
                  max: 0.3,
                  onChanged: (v) {
                    // Update deadzone
                  },
                ),
              ]),
              const SizedBox(height: 24),

              // Audio Section
              _buildSectionTitle('音频'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildSwitchTile(
                  icon: Icons.volume_up,
                  title: '游戏音频',
                  subtitle: '串流电脑音频',
                  value: true,
                  onChanged: (v) {},
                ),
                const Divider(color: Colors.white12),
                _buildSwitchTile(
                  icon: Icons.mic,
                  title: '语音聊天',
                  subtitle: '启用麦克风输入',
                  value: false,
                  onChanged: (v) {},
                ),
                const Divider(color: Colors.white12),
                _buildSliderTile(
                  icon: Icons.volume_down,
                  title: '音频延迟补偿',
                  subtitle: '0 ms',
                  value: 0,
                  min: 0,
                  max: 100,
                  onChanged: (v) {},
                ),
              ]),
              const SizedBox(height: 24),

              // Network Section
              _buildSectionTitle('网络'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildNavigationTile(
                  icon: Icons.router,
                  title: '网络设置',
                  subtitle: '配置网络参数',
                  onTap: () => _showNetworkSettings(context),
                ),
                const Divider(color: Colors.white12),
                _buildSwitchTile(
                  icon: Icons.wifi,
                  title: 'H.264 编码',
                  subtitle: '使用硬件加速（推荐）',
                  value: true,
                  onChanged: (v) {},
                ),
                const Divider(color: Colors.white12),
                _buildSwitchTile(
                  icon: Icons.security,
                  title: '使用 SSL',
                  subtitle: '加密串流数据',
                  value: true,
                  onChanged: (v) {},
                ),
              ]),
              const SizedBox(height: 24),

              // About Section
              _buildSectionTitle('关于'),
              const SizedBox(height: 12),
              _buildSettingsCard([
                _buildInfoTile(
                  icon: Icons.info,
                  title: '版本',
                  subtitle: '1.0.0',
                ),
                const Divider(color: Colors.white12),
                _buildNavigationTile(
                  icon: Icons.bug_report,
                  title: '问题反馈',
                  subtitle: '报告问题或建议',
                  onTap: () {},
                ),
                const Divider(color: Colors.white12),
                _buildNavigationTile(
                  icon: Icons.description,
                  title: '开源许可',
                  subtitle: '查看第三方库许可',
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white54,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.cyanAccent,
      ),
    );
  }

  Widget _buildSliderTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: Colors.cyanAccent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
    );
  }

  void _showControllerSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '手柄映射设置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.gamepad, color: Colors.cyanAccent),
              title: const Text('默认映射', style: TextStyle(color: Colors.white)),
              subtitle: const Text('适用于大多数手柄', style: TextStyle(color: Colors.white38)),
              trailing: const Icon(Icons.check, color: Colors.green),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.gamepad, color: Colors.white54),
              title: const Text('Xbox 映射', style: TextStyle(color: Colors.white)),
              subtitle: const Text('针对 Xbox 手柄优化', style: TextStyle(color: Colors.white38)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.gamepad, color: Colors.white54),
              title: const Text('PS 映射', style: TextStyle(color: Colors.white)),
              subtitle: const Text('针对 PlayStation 手柄优化', style: TextStyle(color: Colors.white38)),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showNetworkSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '网络设置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '这些设置通常不需要修改，除非你遇到连接问题。',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.blue.shade600,
              ),
              child: const Text('恢复默认设置'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

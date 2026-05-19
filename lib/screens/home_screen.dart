import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/streaming_provider.dart';
import '../widgets/mode_card.dart';
import '../widgets/server_list_tile.dart';
import '../widgets/latency_indicator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Remote Gaming',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white70),
                          onPressed: () => Navigator.pushNamed(context, '/settings'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '选择串流服务开始游戏',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Mode Selection
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '串流模式',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ModeCard(
                            title: 'Steam Link',
                            subtitle: '低延迟串流',
                            icon: Icons.games,
                            gradient: const [Color(0xFF1B5E9B), Color(0xFF2E8BC0)],
                            isSelected: context.watch<StreamingProvider>().currentMode == StreamingMode.steamLink,
                            onTap: () => context.read<StreamingProvider>().setMode(StreamingMode.steamLink),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ModeCard(
                            title: 'RS Remote',
                            subtitle: '远程桌面控制',
                            icon: Icons.desktop_windows,
                            gradient: const [Color(0xFF6B4EAA), Color(0xFF9B59B6)],
                            isSelected: context.watch<StreamingProvider>().currentMode == StreamingMode.rsRemote,
                            onTap: () => context.read<StreamingProvider>().setMode(StreamingMode.rsRemote),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Quick Connect
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '快速连接',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAddServerDialog(context),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('添加服务器'),
                          style: TextButton.styleFrom(foregroundColor: Colors.cyanAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Server List
            SliverToBoxAdapter(
              child: Consumer<StreamingProvider>(
                builder: (context, provider, _) {
                  if (provider.savedServers.isEmpty) {
                    return _buildEmptyServerState(context);
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: provider.savedServers.length,
                    itemBuilder: (context, index) {
                      final server = provider.savedServers[index];
                      return ServerListTile(
                        server: server,
                        onTap: () {
                          provider.setServer(server);
                          _startStreaming(context, provider);
                        },
                        onDelete: () => provider.removeServer(server),
                      );
                    },
                  );
                },
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: Consumer<StreamingProvider>(
        builder: (context, provider, _) {
          if (provider.currentMode == StreamingMode.none) return const SizedBox();
          return FloatingActionButton.extended(
            onPressed: () {
              if (provider.currentMode == StreamingMode.steamLink) {
                Navigator.pushNamed(context, '/steam');
              } else {
                Navigator.pushNamed(context, '/rs');
              }
            },
            backgroundColor: Colors.blue.shade600,
            icon: const Icon(Icons.play_arrow),
            label: const Text('开始串流'),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmptyServerState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.dns_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            '暂无保存的服务器',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '点击上方"添加服务器"创建连接',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddServerDialog(BuildContext context) {
    final nameController = TextEditingController();
    final ipController = TextEditingController();
    final portController = TextEditingController(text: '27036');
    final passwordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '添加服务器',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: '服务器名称',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ipController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'IP地址',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: portController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '端口',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: passwordController,
                    style: const TextStyle(color: Colors.white),
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: '密码(可选)',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty && ipController.text.isNotEmpty) {
                    context.read<StreamingProvider>().addServer(
                          ServerInfo(
                            name: nameController.text,
                            ip: ipController.text,
                            port: int.tryParse(portController.text) ?? 27036,
                            password: passwordController.text.isEmpty ? null : passwordController.text,
                          ),
                        );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('添加', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _startStreaming(BuildContext context, StreamingProvider provider) {
    if (provider.currentMode == StreamingMode.steamLink) {
      Navigator.pushNamed(context, '/steam');
    } else if (provider.currentMode == StreamingMode.rsRemote) {
      Navigator.pushNamed(context, '/rs');
    }
  }
}

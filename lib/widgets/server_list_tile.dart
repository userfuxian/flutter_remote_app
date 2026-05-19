import 'package:flutter/material.dart';
import '../providers/streaming_provider.dart';

class ServerListTile extends StatelessWidget {
  final ServerInfo server;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ServerListTile({
    super.key,
    required this.server,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('${server.ip}:${server.port}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: server.isConnected
                  ? Colors.green.withOpacity(0.5)
                  : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: server.isConnected
                      ? Colors.green.withOpacity(0.2)
                      : Colors.blue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.dns,
                  color: server.isConnected ? Colors.green : Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          server.ip,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white54,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const Text(
                          ' : ',
                          style: TextStyle(color: Colors.white38),
                        ),
                        Text(
                          server.port.toString(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white54,
                            fontFamily: 'monospace',
                          ),
                        ),
                        if (server.password != null) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.lock,
                            size: 14,
                            color: Colors.amber,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                server.isConnected ? Icons.link_off : Icons.link,
                color: server.isConnected ? Colors.red : Colors.green,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Colors.white38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

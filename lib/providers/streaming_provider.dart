import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StreamingMode { none, steamLink, rsRemote }

enum ConnectionQuality { low, medium, high, ultra }

class ServerInfo {
  final String name;
  final String ip;
  final int port;
  final String? password;
  bool isConnected;

  ServerInfo({
    required this.name,
    required this.ip,
    required this.port,
    this.password,
    this.isConnected = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'ip': ip,
        'port': port,
        'password': password,
      };

  factory ServerInfo.fromJson(Map<String, dynamic> json) => ServerInfo(
        name: json['name'],
        ip: json['ip'],
        port: json['port'],
        password: json['password'],
      );
}

class ControllerMapping {
  final String name;
  final Map<String, String> buttonMapping;
  final bool enableGyro;
  final double deadzone;

  ControllerMapping({
    required this.name,
    required this.buttonMapping,
    this.enableGyro = false,
    this.deadzone = 0.1,
  });
}

class StreamingProvider with ChangeNotifier {
  StreamingMode _currentMode = StreamingMode.none;
  ConnectionQuality _quality = ConnectionQuality.high;
  ServerInfo? _currentServer;
  bool _isStreaming = false;
  int _latency = 0;
  List<ServerInfo> _savedServers = [];
  ControllerMapping? _currentMapping;

  // Low latency settings
  bool _lowLatencyMode = true;
  int _bitrate = 20; // Mbps
  int _frameRate = 60;
  int _resolution = 1080;

  StreamingMode get currentMode => _currentMode;
  ConnectionQuality get quality => _quality;
  ServerInfo? get currentServer => _currentServer;
  bool get isStreaming => _isStreaming;
  int get latency => _latency;
  List<ServerInfo> get savedServers => _savedServers;
  ControllerMapping? get currentMapping => _currentMapping;
  bool get lowLatencyMode => _lowLatencyMode;
  int get bitrate => _bitrate;
  int get frameRate => _frameRate;
  int get resolution => _resolution;

  StreamingProvider() {
    _loadSettings();
    _initializeDefaultMappings();
  }

  void _initializeDefaultMappings() {
    _currentMapping = ControllerMapping(
      name: '默认映射',
      buttonMapping: {
        'A': 'A',
        'B': 'B',
        'X': 'X',
        'Y': 'Y',
        'L1': 'LT',
        'R1': 'RT',
        'L3': 'LS',
        'R3': 'RS',
        'Up': 'Up',
        'Down': 'Down',
        'Left': 'Left',
        'Right': 'Right',
      },
      enableGyro: true,
      deadzone: 0.1,
    );
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _lowLatencyMode = prefs.getBool('lowLatencyMode') ?? true;
    _bitrate = prefs.getInt('bitrate') ?? 20;
    _frameRate = prefs.getInt('frameRate') ?? 60;
    _resolution = prefs.getInt('resolution') ?? 1080;
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lowLatencyMode', _lowLatencyMode);
    await prefs.setInt('bitrate', _bitrate);
    await prefs.setInt('frameRate', _frameRate);
    await prefs.setInt('resolution', _resolution);
  }

  void setMode(StreamingMode mode) {
    _currentMode = mode;
    notifyListeners();
  }

  void setQuality(ConnectionQuality quality) {
    _quality = quality;
    switch (quality) {
      case ConnectionQuality.low:
        _bitrate = 10;
        _resolution = 720;
        _frameRate = 30;
        break;
      case ConnectionQuality.medium:
        _bitrate = 15;
        _resolution = 1080;
        _frameRate = 60;
        break;
      case ConnectionQuality.high:
        _bitrate = 20;
        _resolution = 1080;
        _frameRate = 60;
        break;
      case ConnectionQuality.ultra:
        _bitrate = 35;
        _resolution = 1440;
        _frameRate = 60;
        break;
    }
    _saveSettings();
    notifyListeners();
  }

  void setServer(ServerInfo server) {
    _currentServer = server;
    notifyListeners();
  }

  void setLowLatencyMode(bool enabled) {
    _lowLatencyMode = enabled;
    _saveSettings();
    notifyListeners();
  }

  void setBitrate(int value) {
    _bitrate = value;
    _saveSettings();
    notifyListeners();
  }

  void setFrameRate(int value) {
    _frameRate = value;
    _saveSettings();
    notifyListeners();
  }

  void setResolution(int value) {
    _resolution = value;
    _saveSettings();
    notifyListeners();
  }

  Future<void> startStreaming() async {
    if (_currentServer == null) return;
    
    _isStreaming = true;
    _latency = 0;
    notifyListeners();
    
    // Simulate latency measurement
    await Future.delayed(const Duration(seconds: 2));
    _latency = 15 + (DateTime.now().millisecond % 30);
    notifyListeners();
  }

  void stopStreaming() {
    _isStreaming = false;
    _latency = 0;
    notifyListeners();
  }

  void updateLatency(int ms) {
    _latency = ms;
    notifyListeners();
  }

  void addServer(ServerInfo server) {
    _savedServers.add(server);
    notifyListeners();
  }

  void removeServer(ServerInfo server) {
    _savedServers.remove(server);
    notifyListeners();
  }

  void setControllerMapping(ControllerMapping mapping) {
    _currentMapping = mapping;
    notifyListeners();
  }
}

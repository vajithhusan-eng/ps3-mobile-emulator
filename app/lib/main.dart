import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Ps3MobileApp());
}

class Ps3MobileApp extends StatelessWidget {
  const Ps3MobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PS3 Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0050A0),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _platform = MethodChannel('ps3_mobile/device');
  DeviceInfo? _info;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final map = await _platform.invokeMapMethod<String, dynamic>('getDeviceInfo');
      if (!mounted) return;
      setState(() {
        _info = DeviceInfo.fromMap(map ?? const {});
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _info = DeviceInfo.fallback();
        _error = 'Native device probe unavailable, showing safe defaults: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return Scaffold(
      appBar: AppBar(
        title: const Text('PS3 Mobile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAbout(context),
            tooltip: 'About',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null)
                  Card(
                    color: Colors.amber.withValues(alpha: 0.15),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_error!, style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                _verdictCard(info!),
                const SizedBox(height: 12),
                _deviceCard(info),
                const SizedBox(height: 12),
                _actionsCard(context, info),
                const SizedBox(height: 12),
                _setupCard(context),
                const SizedBox(height: 12),
                _honestyCard(),
              ],
            ),
    );
  }

  Widget _verdictCard(DeviceInfo info) {
    final tier = info.tier;
    final (color, icon, title, subtitle) = switch (tier) {
      DeviceTier.t0 => (
          Colors.redAccent,
          Icons.block,
          'Not supported for PS3 gameplay',
          'This device can use Companion Mode (setup, compatibility, guides). Real PS3 gameplay needs a flagship ARM64 phone (8GB+ RAM, strong Vulkan GPU).'
        ),
      DeviceTier.t1 => (
          Colors.orangeAccent,
          Icons.warning_amber,
          'Experimental / light titles only',
          'You may boot some lightweight PS3 titles with an ARMSX3-based core, but expect crashes, slow speed, and heat. Not a full-library experience.'
        ),
      DeviceTier.t2 => (
          Colors.lightGreenAccent,
          Icons.check_circle_outline,
          'Select titles may be playable',
          'This device is in the playable-experimental range for some PS3 games. Performance depends on the game, drivers, cooling, and settings.'
        ),
      DeviceTier.t3 => (
          Colors.greenAccent,
          Icons.rocket_launch,
          'Best current mobile target',
          'Flagship-class device. PS3 emulation is still experimental, but this tier has the best chance with ARMSX3.'
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(subtitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip('Tier ${tier.name.toUpperCase()}'),
                _chip(info.isArm64 ? 'ARM64' : 'Not ARM64'),
                _chip('${info.ramGb.toStringAsFixed(1)} GB RAM'),
                _chip('Android ${info.sdkInt}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _deviceCard(DeviceInfo info) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device check', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _row('Model', info.model),
            _row('Device', info.device),
            _row('SoC / board', info.hardware),
            _row('Supported ABIs', info.abis.join(', ')),
            _row('RAM (total)', '${info.ramGb.toStringAsFixed(2)} GB'),
            _row('Android SDK', '${info.sdkInt}'),
            _row('Vulkan', info.vulkanSupported ? 'supported' : 'unknown/unsupported'),
            _row('Playability', info.tier.label),
          ],
        ),
      ),
    );
  }

  Widget _actionsCard(BuildContext context, DeviceInfo info) {
    final canAttempt = info.tier != DeviceTier.t0 && info.isArm64;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Actions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: canAttempt ? () => _showEmulatorPlan(context, info) : () => _showCompanionMode(context, info),
              icon: Icon(canAttempt ? Icons.play_arrow : Icons.support_agent),
              label: Text(canAttempt ? 'Open emulator track (experimental)' : 'Open Companion Mode'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _copyText(context, officialArmsx3Url),
              icon: const Icon(Icons.copy),
              label: const Text('Copy official ARMSX3 link'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _copyText(context, officialRpcs3Url),
              icon: const Icon(Icons.copy),
              label: const Text('Copy RPCS3 (desktop) link'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _setupCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Legal setup (required)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text('1. Download PS3 firmware (PS3UPDAT.PUP) from Sony\'s official site (your own download).'),
            const Text('2. Dump games you legally own (ISO/PKG/folder).'),
            const Text('3. Install firmware in the emulator, then import your game dump.'),
            const Text('4. Use per-game settings; expect crashes/heat on mobile.'),
            const SizedBox(height: 8),
            const Text('This app/project does NOT include BIOS/firmware/games.', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _honestyCard() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Reality: PS3 (Cell+RSX) emulation is much harder than PS2/PSP/GameCube. '
          'Official RPCS3 has no Android port. ARMSX3 is the active Android ARM64 port but is experimental. '
          'A Samsung A14 5G-class phone cannot run PS3 games playably today; this app tells you that instead of faking it.',
        ),
      ),
    );
  }

  Widget _chip(String label) => Chip(label: Text(label), visualDensity: VisualDensity.compact);

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 120, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(v)),
        ]),
      );

  void _showCompanionMode(BuildContext context, DeviceInfo info) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Companion Mode', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Your device (${info.model}) is detected as ${info.tier.label}.'),
            const SizedBox(height: 8),
            const Text('What works on this phone now:'),
            const Text('• Device compatibility check (this screen)'),
            const Text('• Legal setup guidance (firmware + your own dumps)'),
            const Text('• Official ARMSX3/RPCS3 source & release links'),
            const Text('• Per-game expectations and settings advice'),
            const SizedBox(height: 8),
            const Text('What does NOT work on this phone now:'),
            const Text('• Playable PS3 game emulation (CPU/GPU/RAM/driver too limited)'),
            const SizedBox(height: 12),
            const Text('To actually play PS3 on Android today, use a flagship ARM64 device (SD 8 Gen 2+ / 12GB+) with ARMSX3.'),
          ],
        ),
      ),
    );
  }

  void _showEmulatorPlan(BuildContext context, DeviceInfo info) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Emulator track (experimental)', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Device tier: ${info.tier.label}. This device may attempt PS3 emulation via the ARMSX3-based core track.'),
            const SizedBox(height: 8),
            const Text('Current build note: this workspace ships the companion/checker app. The real gameplay core is the ARMSX3 upstream (RPCS3-based, GPL-2.0) cloned under upstream/ARMSX3.'),
            const SizedBox(height: 8),
            const Text('Next integration steps:'),
            const Text('• Build ARMSX3 core (libarmsx3-core.so) with Android NDK'),
            const Text('• Embed/bridge core into this app or ship ARMSX3 fork build'),
            const Text('• Add firmware/game import and per-game Vulkan profiles'),
            const SizedBox(height: 12),
            const SelectableText('Official base: https://github.com/ARMSX2/ARMSX3'),
          ],
        ),
      ),
    );
  }

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied: $text')));
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'PS3 Mobile',
      applicationVersion: '0.1.0',
      applicationLegalese:
          'Not affiliated with Sony/RPCS3/ARMSX3. No firmware or games included. Emulator core track is based on RPCS3/ARMSX3 (GPL-2.0).',
    );
  }
}

enum DeviceTier { t0, t1, t2, t3 }

extension on DeviceTier {
  String get label => switch (this) {
        DeviceTier.t0 => 'T0 (not supported for gameplay)',
        DeviceTier.t1 => 'T1 (experimental/light only)',
        DeviceTier.t2 => 'T2 (select titles playable)',
        DeviceTier.t3 => 'T3 (flagship/experimental best)',
      };
}

class DeviceInfo {
  final String model;
  final String device;
  final String hardware;
  final List<String> abis;
  final int sdkInt;
  final double ramGb;
  final bool vulkanSupported;

  const DeviceInfo({
    required this.model,
    required this.device,
    required this.hardware,
    required this.abis,
    required this.sdkInt,
    required this.ramGb,
    required this.vulkanSupported,
  });

  factory DeviceInfo.fromMap(Map<String, dynamic> map) {
    return DeviceInfo(
      model: (map['model'] ?? 'Unknown').toString(),
      device: (map['device'] ?? 'Unknown').toString(),
      hardware: (map['hardware'] ?? map['board'] ?? 'Unknown').toString(),
      abis: ((map['abis'] as List?) ?? const []).map((e) => e.toString()).toList(),
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      ramGb: (map['ramGb'] as num?)?.toDouble() ?? 0,
      vulkanSupported: map['vulkanSupported'] == true,
    );
  }

  factory DeviceInfo.fallback() {
    return DeviceInfo(
      model: Platform.isAndroid ? 'Android device' : Platform.operatingSystem,
      device: Platform.localHostname,
      hardware: Platform.operatingSystemVersion,
      abis: const [],
      sdkInt: 0,
      ramGb: 0,
      vulkanSupported: false,
    );
  }

  bool get isArm64 => abis.any((a) => a.contains('arm64'));

  DeviceTier get tier {
    if (!isArm64 || sdkInt < 29 || ramGb < 7.5) return DeviceTier.t0;
    final h = hardware.toLowerCase();
    final flagship = RegExp(r'(sm8|snapdragon 8|gen ?[234]|8 elite|tensor g[34]|dimensity 9|sdm8)').hasMatch(h);
    final upperMid = RegExp(r'(8\+? gen 1|888|865|870|dimensity 8|tensor g[12]|sm8350|sm8250)').hasMatch(h);
    if (flagship && ramGb >= 12) return DeviceTier.t3;
    if (flagship || (upperMid && ramGb >= 12)) return DeviceTier.t2;
    if (upperMid || ramGb >= 8) return DeviceTier.t1;
    return DeviceTier.t0;
  }
}

const officialArmsx3Url = 'https://github.com/ARMSX2/ARMSX3';
const officialRpcs3Url = 'https://rpcs3.net/';

import 'package:flutter/material.dart';
import '../services/tws_service.dart';

class DevicesScreen extends StatelessWidget {
  final TwsService service;

  const DevicesScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final paired = service.pairedDevices;
    final discovered = service.discoveredDevices;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      body: RefreshIndicator(
        onRefresh: () => service.refreshConnection(),
        color: const Color(0xFF00BBF9),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // Permission Banner if missing
            if (!service.hasPermission)
              Card(
                elevation: 0,
                color: const Color(0xFF2D161E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: const Color(0xFFFF5964).withValues(alpha: 0.5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.bluetooth_disabled_rounded, color: Color(0xFFFF5964), size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Bluetooth Permission Required",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Android requires Nearby Devices permission to detect connected earbuds, read battery levels, and scan for new devices.",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5964),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.security_rounded, size: 18),
                        label: const Text("Grant Bluetooth Access"),
                        onPressed: () => service.requestPermissions(),
                      ),
                    ],
                  ),
                ),
              ),

            if (service.hasPermission && !service.isBluetoothEnabled)
              Card(
                elevation: 0,
                color: const Color(0xFF2C2411),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: const Color(0xFFFEE440).withValues(alpha: 0.4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.bluetooth_disabled_rounded, color: Color(0xFFFEE440), size: 24),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          "Bluetooth is turned off. Enable Bluetooth to manage your TWS devices.",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () => service.openBluetoothSettings(),
                        child: const Text("Settings", style: TextStyle(color: Color(0xFFFEE440))),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 6),

            // Paired Devices Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Paired Devices",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                TextButton.icon(
                  onPressed: () => service.openBluetoothSettings(),
                  icon: const Icon(Icons.settings_bluetooth_rounded, size: 16, color: Color(0xFF00BBF9)),
                  label: const Text("System Settings", style: TextStyle(color: Color(0xFF00BBF9), fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (paired.isEmpty)
              Card(
                elevation: 0,
                color: const Color(0xFF161922),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Colors.white10),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(
                    child: Text(
                      "No paired Bluetooth devices found. Tap 'Scan for Devices' below to add your earbuds.",
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            else
              ...paired.map((dev) => _buildPairedDeviceCard(context, dev)),

            const SizedBox(height: 20),

            // Add New Device (Scan) Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Add New Device",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: service.isDiscovering
                        ? const Color(0xFFFF5964).withValues(alpha: 0.2)
                        : const Color(0xFF00BBF9).withValues(alpha: 0.2),
                    foregroundColor: service.isDiscovering
                        ? const Color(0xFFFF5964)
                        : const Color(0xFF00BBF9),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  icon: service.isDiscovering
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFF5964)),
                        )
                      : const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: Text(
                    service.isDiscovering ? "Stop Scan" : "Scan for Devices",
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    if (service.isDiscovering) {
                      service.stopDiscovery();
                    } else {
                      service.startDiscovery();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (service.isDiscovering && discovered.isEmpty)
              Card(
                elevation: 0,
                color: const Color(0xFF161922),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Colors.white10),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00BBF9)),
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Scanning nearby Bluetooth devices...",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              )
            else if (discovered.isEmpty)
              Card(
                elevation: 0,
                color: const Color(0xFF161922),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Colors.white10),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "Put your earbuds in pairing mode and tap 'Scan for Devices' to discover and pair them.",
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...discovered.map((dev) => _buildDiscoveredDeviceCard(context, dev)),
          ],
        ),
      ),
    );
  }

  Widget _buildPairedDeviceCard(BuildContext context, Map<String, dynamic> dev) {
    final name = (dev['name'] as String?) ?? "Unknown Device";
    final address = (dev['address'] as String?) ?? "";
    final isConnected = (dev['isConnected'] as bool?) ?? false;
    final battery = (dev['batteryLevel'] as num?)?.toInt() ?? -1;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: isConnected ? const Color(0xFF14222B) : const Color(0xFF161922),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isConnected ? const Color(0xFF00F5D4).withValues(alpha: 0.5) : Colors.white10,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isConnected
                    ? const Color(0xFF00F5D4).withValues(alpha: 0.15)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isConnected ? Icons.headset_rounded : Icons.bluetooth_rounded,
                color: isConnected ? const Color(0xFF00F5D4) : Colors.white60,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        isConnected ? "Connected" : "Paired",
                        style: TextStyle(
                          color: isConnected ? const Color(0xFF00F5D4) : Colors.white38,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isConnected && battery >= 0) ...[
                        const Text(" • ", style: TextStyle(color: Colors.white38, fontSize: 11)),
                        Text(
                          "$battery% Battery",
                          style: const TextStyle(color: Color(0xFFFEE440), fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    address,
                    style: const TextStyle(color: Colors.white24, fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: isConnected
                    ? const Color(0xFFFF5964).withValues(alpha: 0.18)
                    : const Color(0xFF00BBF9).withValues(alpha: 0.18),
                foregroundColor: isConnected ? const Color(0xFFFF5964) : const Color(0xFF00BBF9),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: const Size(0, 34),
              ),
              onPressed: () async {
                final ok = isConnected
                    ? await service.disconnectFromDevice(address)
                    : await service.connectToDevice(address);
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Opening system Bluetooth settings to complete connection..."),
                      action: SnackBarAction(
                        label: "Open",
                        onPressed: () => service.openBluetoothSettings(),
                      ),
                    ),
                  );
                }
              },
              child: Text(
                isConnected ? "Disconnect" : "Connect",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveredDeviceCard(BuildContext context, Map<String, dynamic> dev) {
    final name = (dev['name'] as String?) ?? "Unknown Device";
    final address = (dev['address'] as String?) ?? "";
    final rssi = (dev['rssi'] as num?)?.toInt() ?? -70;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: const Color(0xFF161922),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Colors.white10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00BBF9).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.bluetooth_searching_rounded, color: Color(0xFF00BBF9), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Signal: $rssi dBm • $address",
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00BBF9),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: const Size(0, 34),
              ),
              onPressed: () async {
                final ok = await service.pairDevice(address);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ok
                          ? "Pairing initiated with $name..."
                          : "Could not pair $name. Try via System Settings."),
                    ),
                  );
                }
              },
              child: const Text("Pair", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

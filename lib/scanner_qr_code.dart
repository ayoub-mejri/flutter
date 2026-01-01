// scanner_qr_code.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class ScannerQrCode extends StatefulWidget {
  const ScannerQrCode({super.key});

  @override
  State<ScannerQrCode> createState() => _ScannerQrCodeState();
}

class _ScannerQrCodeState extends State<ScannerQrCode> {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    torchEnabled: false,
  );

  // Historique des scans
  final List<String> scanHistory = [];

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    if (!status.isGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permission caméra refusée")),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) {
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final String code = barcode!.rawValue!;

    // Ajoute à l'historique (évite les doublons)
    if (!scanHistory.contains(code)) {
      setState(() {
        scanHistory.insert(0, code); // Ajoute en haut
      });

      // Vibration + son (optionnel)
      // SystemChannels.platform.invokeMethod('HapticFeedback.vibrate');

      // Si c'est un lien → propose d'ouvrir
      if (code.startsWith('http')) {
        _showLinkDialog(code);
      }
    }
  }

  void _showLinkDialog(String url) {
    // Ne bloque pas le scan
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Lien détecté"),
        content: SelectableText(url),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Ignorer"),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _launchURL(url);
            },
            icon: const Icon(Icons.open_in_browser),
            label: const Text("Ouvrir"),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scanner Continu"),
        actions: [
          IconButton(
            icon: Icon(
              cameraController.torchEnabled ? Icons.flash_on : Icons.flash_off,
              color: cameraController.torchEnabled ? Colors.yellow : null,
            ),
            onPressed: () => cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Caméra (prend 60% de l'écran)
          Expanded(
            flex: 3,
            child: MobileScanner(
              controller: cameraController,
              onDetect: _onDetect,
            ),
          ),

          // Historique des scans
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Scans récents :",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: scanHistory.isEmpty
                        ? const Center(
                      child: Text(
                        "Aucun scan pour l'instant...",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                        : ListView.builder(
                      itemCount: scanHistory.length,
                      itemBuilder: (ctx, index) {
                        final item = scanHistory[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.qr_code, color: Colors.blue),
                            title: Text(
                              item,
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: item.startsWith('http')
                                ? IconButton(
                              icon: const Icon(Icons.open_in_browser, size: 20),
                              onPressed: () => _launchURL(item),
                            )
                                : null,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Copié : $item")),
                              );
                              // Tu peux ajouter clipboard ici
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _checkPermission();
          if (await Permission.camera.isGranted) {
            cameraController.start();
          }
        },
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
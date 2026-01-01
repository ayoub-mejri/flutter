import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GenerateurQrCode extends StatefulWidget {
  const GenerateurQrCode({super.key});

  @override
  State<GenerateurQrCode> createState() => _GenerateurQrCodeState();
}

class _GenerateurQrCodeState extends State<GenerateurQrCode> {
  final TextEditingController _textController = TextEditingController();
  String? qrData;

  void _generateQr() {
    setState(() {
      qrData = _textController.text.trim().isEmpty
          ? null
          : _textController.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Générateur de QR Code')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Entrez un texte ou un lien',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _generateQr,
              icon: const Icon(Icons.qr_code),
              label: const Text('Générer QR Code'),
            ),
            const SizedBox(height: 30),
            if (qrData != null)
              QrImageView(
                data: qrData!,
                version: QrVersions.auto,
                size: 220.0,
              ),
          ],
        ),
      ),
    );
  }
}

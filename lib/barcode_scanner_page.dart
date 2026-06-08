import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  bool isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,

        title: const Text(
          "Scan Barcode",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) async {
              if (isScanned) return;

              final List<Barcode> barcodes = capture.barcodes;

              for (final barcode in barcodes) {
                final String code = barcode.rawValue ?? "";

                if (code.isNotEmpty) {
                  isScanned = true;

                  await Future.delayed(const Duration(milliseconds: 300));

                  if (context.mounted) {
                    Navigator.pop(context, code);
                  }

                  break;
                }
              }
            },
          ),

          // FRAME SCAN
          Center(
            child: Container(
              width: 260,
              height: 160,

              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 4),

                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          const Positioned(
            bottom: 80,
            left: 0,
            right: 0,

            child: Center(
              child: Text(
                "Arahkan kamera ke barcode produk",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

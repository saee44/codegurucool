import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool isScanCompleted = false; // To prevent multiple scans at once

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text("Scan QR Code", style: GoogleFonts.poppins(color: Colors.white)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.noDuplicates,
              returnImage: false,
            ),
            onDetect: (capture) {
              if (!isScanCompleted) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  // Only accepting data if not empty
                  if (barcode.rawValue != null) {
                    setState(() {
                      isScanCompleted = true; // Lock scanner
                    });
                    // Return the scanned code back to previous screen
                    Navigator.pop(context, barcode.rawValue); 
                    break;
                  }
                }
              }
            },
          ),
          
          // Custom Overlay to make it look cool
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Align QR code within the frame",
            style: GoogleFonts.nunito(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xff10B981), width: 3),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                 BoxShadow(
                  color: const Color(0xff10B981).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                 )
              ]
            ),
            child: const Center(
              child: Icon(Icons.qr_code, color: Colors.white24, size: 100),
            ),
          ),
          const SizedBox(height: 50),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              "Scanning...", 
              style: TextStyle(color: Colors.white, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }
}
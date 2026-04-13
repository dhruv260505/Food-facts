import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:food/providers/app_provider.dart';
import 'package:food/screens/result/result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _scanned = false;
  final TextEditingController _searchController = TextEditingController();

  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2)
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 250).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String val) async {
    if (val.trim().isEmpty) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    FocusScope.of(context).unfocus();

    messenger.showSnackBar(
      SnackBar(
        content: Text("Searching for '$val'... ⏳"),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 2),
      ),
    );

    await provider.searchByName(val);

    if (provider.currentProduct != null) {
      _searchController.clear();
      nav.push(
        MaterialPageRoute(
          builder: (ctx) => const ResultScreen(),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text("❌ '$val' not found. Try scanning its barcode!"),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_scanned) return;

    final code = capture.barcodes.first.rawValue;
    if (code == null) return;

    setState(() => _scanned = true);

    final nav = Navigator.of(context);
    final focus = FocusScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final provider = Provider.of<AppProvider>(context, listen: false);

    messenger.showSnackBar(
      SnackBar(
        content: Text("Barcode Detected: $code"),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    debugPrint("====== 🚨 SCANNED CODE: $code 🚨 ======");

    focus.unfocus();

    await provider.scanBarcode(code);

    if (provider.currentProduct != null) {
      await nav.push(
        MaterialPageRoute(
          builder: (ctx) => const ResultScreen(),
        ),
      );
      if (mounted) {
        setState(() => _scanned = false);
      }
    } else {
      if (mounted) {
        setState(() => _scanned = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final size = MediaQuery.of(context).size;
    const scanBoxSize = 250.0;
    final topOffset = (size.height - scanBoxSize) / 2;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),

          Center(
            child: Container(
              width: scanBoxSize,
              height: scanBoxSize,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),

          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Positioned(
                top: topOffset + _animation.value,
                left: (size.width - scanBoxSize) / 2,
                right: (size.width - scanBoxSize) / 2,
                child: Container(
                  height: 4,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.green, Colors.transparent],
                    ),
                  ),
                ),
              );
            },
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF121212).withValues(alpha: 0.95),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Align barcode inside frame",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: "Search product (e.g. Oreo)",
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.search, color: Colors.green),

                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_circle_right, color: Colors.green, size: 30),
                        onPressed: () => _performSearch(_searchController.text),
                      ),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onSubmitted: (val) => _performSearch(val),
                  ),

                  const SizedBox(height: 15),

                  if (provider.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: CircularProgressIndicator(color: Colors.green),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
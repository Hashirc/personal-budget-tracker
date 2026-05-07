import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/ocr_service.dart';
import 'add_transaction_view.dart';

class ScanView extends StatefulWidget {
  @override
  _ScanViewState createState() => _ScanViewState();
}

class _ScanViewState extends State<ScanView> {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();
  bool _isProcessing = false;

  Future<void> _processImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        var status = await Permission.camera.request();
        if (status.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Camera permission is permanently denied. Please enable it in Settings.')),
          );
          await openAppSettings();
          return;
        } else if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Camera permission is required to take a picture!')),
          );
          return;
        }
      }
    } catch (e) {
      print("Permission Check Error: $e");
    }
    
    final XFile? image = await _picker.pickImage(source: source);
    if (image == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      OcrResult result = await _ocrService.processImage(image.path);

      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddTransactionView(
              initialTitle: result.merchant,
              initialAmount: result.amount,
              initialDate: result.date,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      print("OCR Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: Duration(seconds: 10), content: Text('Failed to read receipt: $e')),
      );
    }
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan Bill')),
      body: Center(
        child: _isProcessing
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Analyzing receipt..."),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 100, color: Colors.blueGrey),
                  SizedBox(height: 24),
                  Text(
                    'Scan a receipt or bill to automatically\nextract amount and merchant.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 48),
                  ElevatedButton.icon(
                    icon: Icon(Icons.camera_alt),
                    label: Text('Take a Picture'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    onPressed: () => _processImage(ImageSource.camera),
                  ),
                  SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: Icon(Icons.photo_library),
                    label: Text('Choose from Gallery'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    onPressed: () => _processImage(ImageSource.gallery),
                  ),
                ],
              ),
      ),
    );
  }
}

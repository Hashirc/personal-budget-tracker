import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrResult {
  final String text;
  final double? amount;
  final DateTime? date;
  final String? merchant;

  OcrResult({required this.text, this.amount, this.date, this.merchant});
}

class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<OcrResult> processImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
    
    String fullText = recognizedText.text;
    
    // Very basic regex-based extraction logic
    double? extractedAmount = _extractAmount(fullText);
    DateTime? extractedDate = _extractDate(fullText);
    String? merchant = _extractMerchant(fullText);

    return OcrResult(
      text: fullText,
      amount: extractedAmount,
      date: extractedDate,
      merchant: merchant,
    );
  }

  double? _extractAmount(String text) {
    // Looks for \$XX.XX or XX.XX at the end of lines usually denoting total
    final RegExp totalRegex = RegExp(r'(?:total|amount)\s*[:\$]?\s*(\d+\.\d{2})', caseSensitive: false);
    final match = totalRegex.firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(1)!);
    }
    
    // Fallback: look for largest decimal number
    final numberRegex = RegExp(r'\d+\.\d{2}');
    final matches = numberRegex.allMatches(text);
    double maxNum = 0.0;
    for (var m in matches) {
        double val = double.tryParse(m.group(0) ?? '0') ?? 0.0;
        if (val > maxNum) maxNum = val;
    }
    return maxNum > 0 ? maxNum : null;
  }

  DateTime? _extractDate(String text) {
    // Looks for dates like DD/MM/YYYY or YYYY-MM-DD
    final RegExp dateRegex = RegExp(r'(\d{2}|\d{4})[-/]\d{2}[-/](\d{4}|\d{2})');
    final match = dateRegex.firstMatch(text);
    if (match != null) {
      // Very crude parse, relies on standard parsable formats, mostly illustrative
      try {
        return DateTime.parse(match.group(0)!.replaceAll('/', '-'));
      } catch (e) {
        return null; // parse failed
      }
    }
    return null;
  }

  String? _extractMerchant(String text) {
    // Usually the first line of a receipt is the merchant name
    List<String> lines = text.split('\n');
    if (lines.isNotEmpty) {
      return lines.first.trim();
    }
    return null;
  }

  void dispose() {
    _textRecognizer.close();
  }
}

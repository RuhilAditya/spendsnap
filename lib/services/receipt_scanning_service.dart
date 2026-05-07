/// # Receipt Scanning Service
///
/// Service for scanning receipts using device camera and extracting transaction details.
/// Uses Google ML Kit's text recognition for OCR.
///
/// **Features:**
/// - Camera image capture
/// - OCR text extraction
/// - Amount recognition
/// - Category detection
/// - Transaction parsing

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import '../models/transaction_model.dart';

class ScannedReceipt {
  final File imageFile;
  final String extractedText;
  final double? detectedAmount;
  final String? suggestedCategory;
  final String? vendor;

  ScannedReceipt({
    required this.imageFile,
    required this.extractedText,
    this.detectedAmount,
    this.suggestedCategory,
    this.vendor,
  });
}

class ReceiptScanningService {
  final ImagePicker _imagePicker = ImagePicker();
  final textRecognizer = GoogleMlKit.vision.textRecognizer();

  static const List<String> categories = [
    'Food',
    'Transport',
    'Entertainment',
    'Utilities',
    'Shopping',
    'Health',
    'Education',
    'Other',
  ];

  /// Capture receipt from camera
  Future<ScannedReceipt?> captureReceiptFromCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      return await _processReceiptImage(File(pickedFile.path));
    } catch (e) {
      print('Error capturing receipt: $e');
      return null;
    }
  }

  /// Pick receipt from gallery
  Future<ScannedReceipt?> pickReceiptFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      return await _processReceiptImage(File(pickedFile.path));
    } catch (e) {
      print('Error picking receipt: $e');
      return null;
    }
  }

  /// Process receipt image and extract data
  Future<ScannedReceipt?> _processReceiptImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await textRecognizer.processImage(inputImage);

      final fullText = recognizedText.text;

      if (fullText.isEmpty) {
        return null;
      }

      // Extract amount
      final amount = _extractAmount(fullText);

      // Detect category
      final category = _detectCategory(fullText);

      // Extract vendor name
      final vendor = _extractVendor(fullText);

      return ScannedReceipt(
        imageFile: imageFile,
        extractedText: fullText,
        detectedAmount: amount,
        suggestedCategory: category,
        vendor: vendor,
      );
    } catch (e) {
      print('Error processing receipt image: $e');
      return null;
    }
  }

  /// Extract amount from receipt text
  double? _extractAmount(String text) {
    // Patterns to match amounts: ₹XXX, $XXX, XXX.XX, etc.
    final patterns = [
      RegExp(r'₹\s*([\d,]+\.?\d*)'),
      RegExp(r'\$\s*([\d,]+\.?\d*)'),
      RegExp(r'Total\s*[:\s]+([\d,]+\.?\d*)', caseSensitive: false),
      RegExp(r'Amount\s*[:\s]+([\d,]+\.?\d*)', caseSensitive: false),
      RegExp(r'([\d,]+\.?\d*)\s*(?:rupees|INR|rs)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        try {
          final amountStr = match.group(1)!.replaceAll(',', '');
          return double.parse(amountStr);
        } catch (e) {
          continue;
        }
      }
    }

    return null;
  }

  /// Detect category from receipt text
  String _detectCategory(String text) {
    final lowerText = text.toLowerCase();

    final categoryKeywords = {
      'Food': ['restaurant', 'cafe', 'food', 'pizza', 'burger', 'meal', 'lunch', 'dinner', 'breakfast', 'grocery', 'supermarket', 'bakery'],
      'Transport': ['taxi', 'uber', 'bus', 'train', 'fuel', 'petrol', 'gas', 'parking', 'metro', 'flight', 'railway'],
      'Entertainment': ['movie', 'cinema', 'theatre', 'game', 'concert', 'show', 'play', 'sports', 'ticket'],
      'Shopping': ['mall', 'store', 'shop', 'clothing', 'apparel', 'dress', 'amazon', 'flipkart', 'retail'],
      'Health': ['pharmacy', 'medical', 'hospital', 'doctor', 'clinic', 'medicine', 'health', 'dental'],
      'Utilities': ['electricity', 'water', 'internet', 'mobile', 'phone', 'bill', 'utility'],
      'Education': ['school', 'college', 'university', 'course', 'tuition', 'book', 'library'],
    };

    for (var category in categories) {
      if (categoryKeywords.containsKey(category)) {
        for (var keyword in categoryKeywords[category]!) {
          if (lowerText.contains(keyword)) {
            return category;
          }
        }
      }
    }

    return 'Other';
  }

  /// Extract vendor/merchant name
  String? _extractVendor(String text) {
    final lines = text.split('\n');

    // Usually vendor is in first few lines
    for (int i = 0; i < lines.length && i < 5; i++) {
      final line = lines[i].trim();
      if (line.length > 3 && line.length < 50 && !line.contains(RegExp(r'\d+\.\d+'))) {
        // Skip lines with mostly numbers or too short/long
        if (!line.contains('Total') && !line.contains('Amount') && !line.contains('₹')) {
          return line;
        }
      }
    }

    return null;
  }

  /// Convert scanned receipt to transaction
  TransactionModel scannedReceiptToTransaction(
    ScannedReceipt receipt, {
    required String userId,
  }) {
    return TransactionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: receipt.detectedAmount ?? 0,
      note: receipt.vendor ?? 'Scanned from receipt',
      type: 'Expense',
      category: receipt.suggestedCategory ?? 'Other',
      createdAt: DateTime.now(),
    );
  }

  /// Dispose resources
  void dispose() {
    textRecognizer.close();
  }
}

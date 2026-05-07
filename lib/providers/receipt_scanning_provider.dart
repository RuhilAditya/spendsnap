/// # Receipt Scanning Provider
///
/// State management for receipt scanning and OCR operations.
/// Manages scanned receipts, extraction results, and conversion to transactions.

import 'package:flutter/foundation.dart';
import '../services/receipt_scanning_service.dart';
import '../models/transaction_model.dart';

class ReceiptScanningProvider with ChangeNotifier {
  final ReceiptScanningService _scanningService = ReceiptScanningService();

  ScannedReceipt? _lastScannedReceipt;
  TransactionModel? _preparedTransaction;
  bool _isScanning = false;
  String? _error;
  List<String> _scanHistory = [];

  // Getters
  ScannedReceipt? get lastScannedReceipt => _lastScannedReceipt;
  TransactionModel? get preparedTransaction => _preparedTransaction;
  bool get isScanning => _isScanning;
  String? get error => _error;
  List<String> get scanHistory => _scanHistory;

  /// Scan receipt from camera
  Future<bool> scanFromCamera() async {
    _isScanning = true;
    _error = null;
    notifyListeners();

    try {
      final receipt = await _scanningService.captureReceiptFromCamera();
      
      if (receipt != null) {
        _lastScannedReceipt = receipt;
        _scanHistory.add(receipt.imageFile.path);
        notifyListeners();
        return true;
      }
      
      _error = 'No receipt captured';
      return false;
    } catch (e) {
      _error = 'Camera error: $e';
      return false;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  /// Scan receipt from gallery
  Future<bool> scanFromGallery() async {
    _isScanning = true;
    _error = null;
    notifyListeners();

    try {
      final receipt = await _scanningService.pickReceiptFromGallery();
      
      if (receipt != null) {
        _lastScannedReceipt = receipt;
        _scanHistory.add(receipt.imageFile.path);
        notifyListeners();
        return true;
      }
      
      _error = 'No receipt selected';
      return false;
    } catch (e) {
      _error = 'Gallery error: $e';
      return false;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  /// Prepare transaction from scanned receipt
  void prepareTransactionFromReceipt(String userId) {
    if (_lastScannedReceipt == null) {
      _error = 'No scanned receipt available';
      return;
    }

    try {
      _preparedTransaction = _scanningService.scannedReceiptToTransaction(
        _lastScannedReceipt!,
        userId: userId,
      );
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to prepare transaction: $e';
      notifyListeners();
    }
  }

  /// Update prepared transaction details
  void updateTransactionDetails({
    double? amount,
    String? category,
    String? note,
    DateTime? date,
  }) {
    if (_preparedTransaction == null) return;

    _preparedTransaction = _preparedTransaction!.copyWith(
      amount: amount,
      category: category,
      note: note,
      createdAt: date,
    );

    notifyListeners();
  }

  /// Clear scanned receipt
  void clearScannedReceipt() {
    _lastScannedReceipt = null;
    _preparedTransaction = null;
    _error = null;
    notifyListeners();
  }

  /// Get available categories for receipt
  List<String> getAvailableCategories() {
    return ReceiptScanningService.categories;
  }

  /// Dispose resources
  @override
  void dispose() {
    _scanningService.dispose();
    super.dispose();
  }
}

// Extension to add copyWith method to TransactionModel
extension TransactionModelCopyWith on TransactionModel {
  TransactionModel copyWith({
    String? id,
    double? amount,
    String? note,
    String? type,
    String? category,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      type: type ?? this.type,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

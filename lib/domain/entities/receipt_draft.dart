import 'dart:typed_data';

/// A receipt picture plus what the employee typed about it, ready to upload.
class ReceiptDraft {
  const ReceiptDraft({
    required this.bytes,
    required this.filename,
    required this.contentType,
    this.amount = 0,
    this.shopName = '',
    this.type = 'other',
  });

  final Uint8List bytes;
  final String filename;
  final String contentType;
  final int amount;
  final String shopName;
  final String type;
}

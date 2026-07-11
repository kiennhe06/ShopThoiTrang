/// Demo payment account details shown to the buyer for bank/MoMo transfers.
///
/// These are placeholder values for the shop's receiving accounts — replace
/// them with real merchant details (or a payment-gateway integration) before
/// going live. No real payment is processed; the order is created regardless.
class PaymentInfo {
  PaymentInfo._();

  // Bank transfer (VietQR-compatible)
  static const String bankName = 'Vietcombank';
  static const String bankBin = '970436'; // VietQR bank identification number
  static const String bankAccount = '1234567890';
  static const String bankAccountHolder = 'SHOP THOI TRANG';

  // MoMo wallet
  static const String momoPhone = '0912345678';
  static const String momoAccountHolder = 'SHOP THOI TRANG';

  /// Builds a VietQR image URL that encodes the amount and transfer note.
  /// The buyer scans it in their banking app to pre-fill the transfer.
  static String vietQrImageUrl({required int amount, required String content}) {
    final info = Uri.encodeComponent(content);
    final holder = Uri.encodeComponent(bankAccountHolder);
    return 'https://img.vietqr.io/image/$bankBin-$bankAccount-compact2.png'
        '?amount=$amount&addInfo=$info&accountName=$holder';
  }
}

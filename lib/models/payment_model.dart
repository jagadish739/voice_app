/// Intent of the payment command
enum PaymentIntent { pay, request }

/// Structured result parsed from voice transcript
class ParsedPayment {
  final PaymentIntent intent;
  final String name;
  final double? amount;
  final String rawTranscript;

  const ParsedPayment({
    required this.intent,
    required this.name,
    this.amount,
    required this.rawTranscript,
  });

  String get intentLabel => intent == PaymentIntent.pay ? 'Pay' : 'Request';

  String get amountDisplay =>
      amount != null ? '₹${amount!.toStringAsFixed(0)}' : 'Amount not detected';
}

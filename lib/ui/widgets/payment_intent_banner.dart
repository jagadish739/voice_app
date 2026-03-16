import 'package:flutter/material.dart';
import '../../models/payment_model.dart';

/// Displays the parsed voice command result at the top of the contact selection step
class PaymentIntentBanner extends StatelessWidget {
  final ParsedPayment payment;

  const PaymentIntentBanner({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final intentColor = payment.intent == PaymentIntent.pay ? Colors.blue : Colors.green;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: intentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: intentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Raw transcript
          Row(
            children: [
              Icon(Icons.record_voice_over, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '"${payment.rawTranscript}"',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Parsed fields row
          Row(
            children: [
              _Chip(
                label: payment.intentLabel.toUpperCase(),
                color: intentColor,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: payment.name,
                color: Colors.purple,
              ),
              const SizedBox(width: 8),
              _Chip(
                label: payment.amountDisplay,
                color: payment.amount != null ? Colors.teal : Colors.grey,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Select the right contact below',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

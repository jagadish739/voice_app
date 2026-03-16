import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/payment_model.dart';
import '../../providers/contact_provider.dart';
import '../../providers/payment_provider.dart';
import '../widgets/payment_intent_banner.dart';
import '../widgets/payment_summary_card.dart';
import '../widgets/search_result_card.dart';

class VoicePaymentScreen extends StatelessWidget {
  const VoicePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Voice Pay',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer2<PaymentProvider, ContactProvider>(
        builder: (context, payment, contacts, _) {
          return _buildBody(context, payment, contacts);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PaymentProvider payment,
    ContactProvider contacts,
  ) {
    switch (payment.flowState) {
      case PaymentFlowState.idle:
        return _IdleView(contacts: contacts);

      case PaymentFlowState.recording:
        return _StatusView(
          icon: Icons.stop_circle,
          iconColor: Colors.red,
          message: 'Recording...\nTap to stop',
          onTap: () => payment.stopAndProcess(contacts.allContacts),
          pulsing: true,
        );

      case PaymentFlowState.transcribing:
        return const _LoadingView(message: 'Transcribing audio...');

      case PaymentFlowState.parsing:
        return const _LoadingView(message: 'Understanding your request...');

      case PaymentFlowState.selectingContact:
        return _ContactSelectionView(payment: payment);

      case PaymentFlowState.confirming:
        final parsed = payment.parsedPayment!;
        final contact = payment.selectedContact!.contact;
        return SingleChildScrollView(
          child: PaymentSummaryCard(
            payment: parsed,
            contact: contact,
            onConfirm: () => payment.confirmPayment(),
            onTryAgain: () => payment.reset(),
          ),
        );

      case PaymentFlowState.done:
        return _DoneView(payment: payment);

      case PaymentFlowState.error:
        return _ErrorView(
          message: payment.errorMessage ?? 'Something went wrong',
          onRetry: () => payment.reset(),
        );
    }
  }
}

// ── Idle ──────────────────────────────────────────────────────────────────────

class _IdleView extends StatelessWidget {
  final ContactProvider contacts;
  const _IdleView({required this.contacts});

  @override
  Widget build(BuildContext context) {
    final payment = context.read<PaymentProvider>();
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => payment.startRecording(),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.35),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.mic, color: Colors.white, size: 46),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tap and say who to pay',
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            'e.g. "Pay 500 to Rahul" or "Rahul ko paanch sau bhejo"',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          if (contacts.allContacts.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              '${contacts.allContacts.length} contacts available',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Recording (tappable to stop) ─────────────────────────────────────────────

class _StatusView extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String message;
  final VoidCallback onTap;
  final bool pulsing;

  const _StatusView({
    required this.icon,
    required this.iconColor,
    required this.message,
    required this.onTap,
    this.pulsing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: pulsing ? 0.5 : 0.2),
                    blurRadius: pulsing ? 28 : 8,
                    spreadRadius: pulsing ? 6 : 0,
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 46),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: iconColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Loading spinner ───────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  final String message;
  const _LoadingView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(message, style: const TextStyle(fontSize: 16, color: Colors.black54)),
        ],
      ),
    );
  }
}

// ── Contact selection ─────────────────────────────────────────────────────────

class _ContactSelectionView extends StatelessWidget {
  final PaymentProvider payment;
  const _ContactSelectionView({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaymentIntentBanner(payment: payment.parsedPayment!),
        Expanded(
          child: payment.contactResults.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_off_outlined, size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('No contacts found', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: () => payment.reset(),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: payment.contactResults.length,
                  itemBuilder: (context, index) {
                    final result = payment.contactResults[index];
                    return SearchResultCard(
                      result: result,
                      onTap: () => payment.selectContact(result),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: OutlinedButton.icon(
            onPressed: () => payment.reset(),
            icon: const Icon(Icons.mic, size: 18),
            label: const Text('Try Again'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Done ──────────────────────────────────────────────────────────────────────

class _DoneView extends StatelessWidget {
  final PaymentProvider payment;
  const _DoneView({required this.payment});

  @override
  Widget build(BuildContext context) {
    final parsed = payment.parsedPayment!;
    final contact = payment.selectedContact!.contact;
    final isPay = parsed.intent == PaymentIntent.pay;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPay ? Icons.check_circle : Icons.notifications_active,
              color: isPay ? Colors.green : Colors.blue,
              size: 72,
            ),
            const SizedBox(height: 20),
            Text(
              isPay ? 'Payment Initiated!' : 'Request Sent!',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              '${parsed.amountDisplay} ${isPay ? "to" : "from"} ${contact.displayName}',
              style: const TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '(Backend integration pending)',
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => payment.reset(),
              icon: const Icon(Icons.mic),
              label: const Text('New Payment'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error ─────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 56),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.mic),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

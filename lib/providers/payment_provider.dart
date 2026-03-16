import 'package:flutter/foundation.dart';
import '../models/contact_model.dart';
import '../models/payment_model.dart';
import '../services/intent_parsing_service.dart';
import '../services/search_service.dart';
import '../services/sarvam_voice_service.dart';

enum PaymentFlowState {
  idle,
  recording,
  transcribing,
  parsing,
  selectingContact,
  confirming,
  done,
  error,
}

class PaymentProvider extends ChangeNotifier {
  final SarvamVoiceService _voiceService = SarvamVoiceService();

  PaymentFlowState _flowState = PaymentFlowState.idle;
  ParsedPayment? _parsedPayment;
  List<SearchResult> _contactResults = [];
  SearchResult? _selectedContact;
  String? _errorMessage;

  PaymentFlowState get flowState => _flowState;
  ParsedPayment? get parsedPayment => _parsedPayment;
  List<SearchResult> get contactResults => _contactResults;
  SearchResult? get selectedContact => _selectedContact;
  String? get errorMessage => _errorMessage;

  bool get isRecording => _voiceService.isRecording;

  /// Start recording the user's voice command
  Future<void> startRecording() async {
    final started = await _voiceService.startRecording();
    if (!started) {
      _errorMessage = 'Microphone not available. Please check permissions.';
      _flowState = PaymentFlowState.error;
    } else {
      _flowState = PaymentFlowState.recording;
    }
    notifyListeners();
  }

  /// Stop recording, transcribe, parse intent, and search contacts
  Future<void> stopAndProcess(List<ContactModel> allContacts) async {
    _flowState = PaymentFlowState.transcribing;
    notifyListeners();

    final transcript = await _voiceService.stopAndTranscribe();
    if (transcript == null || transcript.isEmpty) {
      _errorMessage = 'Could not transcribe audio. Please try again.';
      _flowState = PaymentFlowState.error;
      notifyListeners();
      return;
    }

    _flowState = PaymentFlowState.parsing;
    notifyListeners();

    final parsed = await IntentParsingService.parsePaymentIntent(transcript);
    if (parsed == null) {
      _errorMessage = 'Could not understand the payment command. Please try again.';
      _flowState = PaymentFlowState.error;
      notifyListeners();
      return;
    }

    _parsedPayment = parsed;
    _contactResults = SearchService.searchContacts(
      contacts: allContacts,
      searchQuery: parsed.name,
      limit: 5,
    );
    _flowState = PaymentFlowState.selectingContact;
    notifyListeners();
  }

  /// User selects a contact from the search results
  void selectContact(SearchResult result) {
    _selectedContact = result;
    _flowState = PaymentFlowState.confirming;
    notifyListeners();
  }

  /// Stub: confirm payment — logs data, moves to done
  void confirmPayment() {
    if (_parsedPayment == null || _selectedContact == null) return;
    debugPrint('=== PAYMENT CONFIRMED ===');
    debugPrint('Intent: ${_parsedPayment!.intent.name}');
    debugPrint('Contact: ${_selectedContact!.contact.displayName}');
    debugPrint('Phone: ${_selectedContact!.contact.phoneNumber}');
    debugPrint('Amount: ${_parsedPayment!.amount}');
    debugPrint('Transcript: ${_parsedPayment!.rawTranscript}');
    _flowState = PaymentFlowState.done;
    notifyListeners();
  }

  /// Reset back to idle state
  void reset() {
    _flowState = PaymentFlowState.idle;
    _parsedPayment = null;
    _contactResults = [];
    _selectedContact = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
}

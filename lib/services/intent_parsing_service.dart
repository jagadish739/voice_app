import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/payment_model.dart';

/// Parses payment intent from a voice transcript using Sarvam AI sarvam-m model.
/// Handles any Indian language (Hindi, Tamil, Telugu, Bengali, English, Hinglish).
class IntentParsingService {
  static const String _systemPrompt = '''
You are a UPI payment intent extractor for Indian users. The user has spoken a payment command which may be in any Indian language (Hindi, Tamil, Telugu, Bengali, Marathi, Kannada, Gujarati, English, or a mix).

Understand the full statement regardless of language, then extract and return everything in English:
- intent: "pay" (sending money) or "request" (asking someone to pay you)
- name: the person's name in English (romanized/transliterated if originally in another script — e.g. "राहुल" → "Rahul", "ப்ரியா" → "Priya")
- amount: numeric amount in Indian Rupees (convert number words in any language — "paanch sau" → 500, "ek hazaar" → 1000, "five hundred" → 500, "ஐந்நூறு" → 500, "पाँच सौ" → 500). If no amount mentioned, use null.

Common pay patterns: "pay X to Y", "send X to Y", "Y ko X bhejo", "Y ko X bhej do", "Y-kku X anuppu", "Y ku X podu"
Common request patterns: "request X from Y", "Y se X maango", "Y se X lo", "Y kitta X kelu"

Respond ONLY with a JSON object in English, no explanation:
{"intent": "pay", "name": "Rahul", "amount": 500}

All fields must be in English. If you cannot determine intent or name, still return JSON with your best guess. Amount can be null if not mentioned.
''';

  /// Parse a voice transcript into a structured [ParsedPayment].
  /// Returns null if the API call fails or response cannot be parsed.
  static Future<ParsedPayment?> parsePaymentIntent(String transcript) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.sarvamChatEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'api-subscription-key': ApiConfig.sarvamApiKey,
        },
        body: jsonEncode({
          'model': 'sarvam-m',
          'messages': [
            {'role': 'system', 'content': _systemPrompt},
            {'role': 'user', 'content': transcript},
          ],
        }),
      );

      if (response.statusCode != 200) return null;

      final body = jsonDecode(response.body);
      final content = body['choices']?[0]?['message']?['content'] as String?;
      if (content == null || content.isEmpty) return null;

      return _parseJsonContent(content, transcript);
    } catch (_) {
      return null;
    }
  }

  static ParsedPayment? _parseJsonContent(String content, String transcript) {
    try {
      // Extract JSON from response (model may wrap it in markdown code fences)
      final jsonMatch = RegExp(r'\{[^}]+\}', dotAll: true).firstMatch(content);
      if (jsonMatch == null) return null;

      final map = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;

      final intentStr = (map['intent'] as String? ?? '').toLowerCase();
      final intent = intentStr == 'request' ? PaymentIntent.request : PaymentIntent.pay;

      final name = map['name'] as String?;
      if (name == null || name.isEmpty) return null;

      final rawAmount = map['amount'];
      final double? amount = rawAmount == null
          ? null
          : (rawAmount is num ? rawAmount.toDouble() : double.tryParse(rawAmount.toString()));

      return ParsedPayment(
        intent: intent,
        name: name,
        amount: amount,
        rawTranscript: transcript,
      );
    } catch (_) {
      return null;
    }
  }
}

/// API configuration — replace with your actual keys
class ApiConfig {
  /// Sarvam AI API key from https://dashboard.sarvam.ai
  static const String sarvamApiKey = 'sk_7glc3rmm_4NdRicSvtilBtV6o7lPhIQ8x';

  static const String sarvamSttEndpoint = 'https://api.sarvam.ai/speech-to-text';

  static const String sarvamChatEndpoint = 'https://api.sarvam.ai/v1/chat/completions';

  /// Language code for speech recognition.
  /// Use 'unknown' for auto-detect, or a specific code like:
  /// 'hi-IN' (Hindi), 'ta-IN' (Tamil), 'te-IN' (Telugu),
  /// 'bn-IN' (Bengali), 'en-IN' (English India)
  static const String sarvamLanguageCode = 'unknown';
}

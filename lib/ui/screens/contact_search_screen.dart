import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/contact_provider.dart';
import '../../services/sarvam_voice_service.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/search_result_card.dart';

/// Main screen for contact search
class ContactSearchScreen extends StatefulWidget {
  const ContactSearchScreen({super.key});

  @override
  State<ContactSearchScreen> createState() => _ContactSearchScreenState();
}

class _ContactSearchScreenState extends State<ContactSearchScreen> {
  final SarvamVoiceService _voiceService = SarvamVoiceService();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _voiceService.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onMicTapped(ContactProvider provider) async {
    if (_voiceService.isProcessing) return;

    if (_voiceService.isRecording) {
      // Stop recording and transcribe
      setState(() {});
      final text = await _voiceService.stopAndTranscribe();
      if (mounted) {
        setState(() {});
        if (text != null && text.isNotEmpty) {
          _searchController.text = text;
          provider.updateSearchQuery(text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not transcribe audio')),
          );
        }
      }
      return;
    }

    // Start recording
    final started = await _voiceService.startRecording();
    if (!started) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone not available')),
        );
      }
      return;
    }
    setState(() {});
  }

  Color get _micColor {
    if (_voiceService.isRecording) return Colors.red;
    if (_voiceService.isProcessing) return Colors.orange;
    return Colors.blue;
  }

  IconData get _micIcon {
    if (_voiceService.isProcessing) return Icons.hourglass_top;
    if (_voiceService.isRecording) return Icons.stop;
    return Icons.mic_none;
  }

  String? get _statusText {
    if (_voiceService.isRecording) return 'Recording... tap to stop';
    if (_voiceService.isProcessing) return 'Processing...';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Contact Search',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ContactProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Search bar + mic button
              Row(
                children: [
                  Expanded(
                    child: SearchBarWidget(
                      controller: _searchController,
                      onSearchChanged: (query) {
                        provider.updateSearchQuery(query);
                      },
                      onClear: () {
                        _searchController.clear();
                        provider.clearSearch();
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => _onMicTapped(provider),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: _micColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _micColor.withValues(alpha: 0.4),
                              blurRadius: _voiceService.isRecording ? 12 : 4,
                              spreadRadius: _voiceService.isRecording ? 2 : 0,
                            ),
                          ],
                        ),
                        child: Icon(
                          _micIcon,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_statusText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _statusText!,
                    style: TextStyle(
                      color: _voiceService.isProcessing ? Colors.orange : Colors.red,
                      fontSize: 13,
                    ),
                  ),
                ),
              Expanded(child: _buildContent(context, provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, ContactProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.initialize(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.allContacts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('No contacts found', style: TextStyle(fontSize: 16, color: Colors.grey)),
            SizedBox(height: 8),
            Text('Please check permissions', style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );
    }

    if (provider.searchQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mic, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Tap the mic or type to search', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 8),
            Text('Total contacts: ${provider.allContacts.length}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );
    }

    if (provider.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_off_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No matches found', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                '"${provider.searchQuery}"',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black87, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: provider.searchResults.length,
      itemBuilder: (context, index) {
        final result = provider.searchResults[index];
        return SearchResultCard(result: result);
      },
    );
  }
}

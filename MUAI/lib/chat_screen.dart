import 'package:flutter/material.dart';
import 'package:muai/config.dart';
import 'dart:convert'; // Required for JSON encoding/decoding
import 'package:http/http.dart' as http; // Required for making network calls

// --- Global Setup ---
// Define the 4 AI models you plan to support
enum AiModel { gemini, claude, gpt, llama }

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // State variable to track the currently selected model
  AiModel _selectedModel = AiModel.gemini;

  // List of models and their display names for the Dropdown
  final List<AiModel> _models = AiModel.values;

  // Controller for the text input field
  final TextEditingController _textController = TextEditingController();

  // Placeholder for chat messages (we will build this out later)
  final List<String> _messages = [
    "Hello! I am MUAI. Select a model in the top right to begin chatting!",
  ];

  // Helper to get the correct API key based on selection
  String _getCurrentApiKey() {
    switch (_selectedModel) {
      case AiModel.gemini:
        return AppConfig.geminiApiKey;
      case AiModel.claude:
        return AppConfig.claudeApiKey;
      case AiModel.gpt:
        return AppConfig.gptApiKey;
      case AiModel.llama:
        return AppConfig.llamaApiKey;
    }
  }

  // --- Core API Calling Function ---
  Future<void> _sendQueryToAi(String text) async {
    final apiKey = _getCurrentApiKey();
    final modelName = _selectedModel.name.toUpperCase();
    String responseText = "Sorry, failed to get a response from $modelName.";

    // 1. Show a processing message immediately
    _addAiResponsePlaceholder();

    // The switch statement directs the request based on the selected model
// The switch statement directs the request based on the selected model
    switch (_selectedModel) {
      case AiModel.gemini:
      // *** GEMINI IMPLEMENTATION EXAMPLE (Direct Google API) ***
        const geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

        try {
          final response = await http.post(
            Uri.parse('$geminiUrl?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              "contents": [{"parts": [{"text": text}]}],
            }),
          );

          if (response.statusCode == 200) {
            final jsonResponse = json.decode(response.body);
            // Safely extract the text response
            responseText = jsonResponse['candidates'][0]['content']['parts'][0]['text'];
          } else {
            responseText = "Gemini API failed with status ${response.statusCode}. Check your API key or endpoint.";
          }
        } catch (e) {
          responseText = "Error contacting Gemini API: $e";
        }
        break;

      case AiModel.claude:
      // *** CLAUDE IMPLEMENTATION (Placeholder for no free API) ***
        responseText = "CLAUDE: Free API access is not available. Please try Gemini, Mistral, or Llama.";
        break;

      case AiModel.gpt:
      // *** MISTRAL IMPLEMENTATION (via OpenRouter using GPT API format) ***
        const openRouterUrl = 'https://openrouter.ai/api/v1/chat/completions';
        const modelToUse = 'mistralai/mistral-7b-instruct:free';

        try {
          final response = await http.post(
            Uri.parse(openRouterUrl),
            headers: {
              'Content-Type': 'application/json',
              // OpenRouter uses Bearer token authorization
              'Authorization': 'Bearer $apiKey',
            },
            body: json.encode({
              "model": modelToUse,
              "messages": [
                {"role": "user", "content": text}
              ],
            }),
          );

          if (response.statusCode == 200) {
            final jsonResponse = json.decode(response.body);
            // OpenRouter/OpenAI API response structure
            responseText = jsonResponse['choices'][0]['message']['content'];
          } else {
            responseText = "$modelName API failed with status ${response.statusCode}. Check OpenRouter key and model.";
          }
        } catch (e) {
          responseText = "Error contacting $modelName API: $e";
        }
        break;

      case AiModel.llama:
      // *** LLAMA IMPLEMENTATION (via OpenRouter using GPT API format) ***
        const openRouterUrl = 'https://openrouter.ai/api/v1/chat/completions';
        const modelToUse = 'meta-llama/llama-3.1-8b-instruct'; // Or another free Llama model

        try {
          final response = await http.post(
            Uri.parse(openRouterUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: json.encode({
              "model": modelToUse,
              "messages": [
                {"role": "user", "content": text}
              ],
            }),
          );

          if (response.statusCode == 200) {
            final jsonResponse = json.decode(response.body);
            responseText = jsonResponse['choices'][0]['message']['content'];
          } else {
            responseText = "$modelName API failed with status ${response.statusCode}. Check OpenRouter key and model.";
          }
        } catch (e) {
          responseText = "Error contacting $modelName API: $e";
        }
        break;
    }

    // 2. Update the last placeholder message with the actual response
    setState(() {
      // Find the last placeholder message added by the AI
      final placeholderIndex = _messages.indexWhere((msg) => msg.contains("${modelName} AI: Processing"));
      if (placeholderIndex != -1) {
        // Replace the placeholder with the actual response text
        _messages[placeholderIndex] = "$modelName AI: $responseText";
      } else {
        // Fallback: just add the response
        _messages.add("$modelName AI: $responseText");
      }
    });
  }

  // --- UI and State Handling ---

  void _handleSend(String text) {
    if (text.isEmpty) return;

    // 1. Clear input and add user message
    setState(() {
      _messages.add("User: $text");
    });
    _textController.clear();

    // 2. Trigger the API call
    _sendQueryToAi(text);
  }

  // Adds a temporary loading message for the selected AI model
  void _addAiResponsePlaceholder() {
    final modelName = _selectedModel.name.toUpperCase();
    // We add this placeholder, which _sendQueryToAi will later find and replace
    setState(() {
      _messages.add("${modelName} AI: Processing your request...");
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Define the color for the AppBar elements (white for contrast)
    const Color appBarContentColor = Colors.white;

    return Scaffold(
      // --- App Bar with Model Selector (The "twist") ---
      appBar: AppBar(
        title: const Text(
          'MUAI',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: appBarContentColor,
          ),
        ),
        backgroundColor: Colors.transparent, // Transparent to allow background image through
        elevation: 0, // No shadow
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: DropdownButton<AiModel>(
              value: _selectedModel,
              icon: const Icon(Icons.arrow_downward, color: appBarContentColor),
              underline: Container(), // Remove the default underline
              dropdownColor: Colors.black.withOpacity(0.8), // Dark dropdown background
              items: _models.map<DropdownMenuItem<AiModel>>((AiModel model) {
                return DropdownMenuItem<AiModel>(
                  value: model,
                  child: Text(
                    model.name.toUpperCase(),
                    style: const TextStyle(
                      color: appBarContentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (AiModel? newValue) {
                if (newValue != null) {
                  setState(() {
                    // Update the model, but DO NOT clear the chat history (as requested!)
                    _selectedModel = newValue;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Switched to ${newValue.name.toUpperCase()} model."),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),

      // --- Chat Body ---
      body: Stack(
        children: [
          // 1. Background Image (Reuse the same image for continuity)
          Positioned.fill(
            child: Image.asset(
              'images/backimage.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 2. Content: Chat List and Input Bar
          Column(
            children: [
              // Chat Messages List (Expanded to take up remaining space)
              Expanded(
                child: ListView.builder(
                  reverse: true, // Show newest message at the bottom
                  padding: const EdgeInsets.all(12.0),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[_messages.length - 1 - index]; // Display in correct order
                    final isUser = message.startsWith("User:");

                    // Determine the prefix to remove for cleaner bubble display
                    final prefix = isUser ? "User: " : "${_selectedModel.name.toUpperCase()} AI: ";

                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                        padding: const EdgeInsets.all(12.0),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75, // Message bubbles take max 75% width
                        ),
                        decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF8E2DE2).withOpacity(0.9) // User message color
                                : Colors.white.withOpacity(0.2), // AI message color
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(20),
                              topRight: const Radius.circular(20),
                              bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(5), // Tail effect
                              bottomRight: isUser ? const Radius.circular(5) : const Radius.circular(20),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                        ),
                        child: Text(
                          // Remove the prefix only for display in the bubble
                          message.replaceFirst(prefix, ''),
                          style: TextStyle(
                            color: isUser ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Input Field
              SafeArea( // Ensure input field is above system navigation bars
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5), // Slightly transparent dark bar
                    border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
                  ),
                  child: Row(
                    children: [
                      // Text Input Area
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: InputDecoration.collapsed(
                            hintText: 'Ask ${_selectedModel.name.toUpperCase()}...',
                            hintStyle: TextStyle(color: Colors.white54),
                          ),
                          style: const TextStyle(color: Colors.white),
                          onSubmitted: _handleSend, // Send on pressing Enter
                        ),
                      ),

                      // Send Button
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: InkWell(
                          onTap: () => _handleSend(_textController.text),
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8E2DE2), Color(0xFFFFA64D)], // Use welcome button gradient
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF8E2DE2).withOpacity(0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.send, color: Colors.white, size: 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

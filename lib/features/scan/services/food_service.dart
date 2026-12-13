import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';

class FoodService {
  static Future<Map<String, dynamic>> analyzeFoodImage(File imageFile) async {
    if (ApiConstants.groqApiKey.isEmpty) {
      return {
        'error':
            'GROQ_API_KEY খালি — lib/core/constants/api_constants.dart-এ নিজের key বসান'
      };
    }
    try {
      // Image কে base64 তে convert করা
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final response = await http.post(
        Uri.parse(ApiConstants.groqBaseUrl),
        headers: {
          'Authorization': 'Bearer ${ApiConstants.groqApiKey}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'model': ApiConstants.groqModel,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
                {
                  'type': 'text',
                  'text': '''Analyze this food image and return ONLY a JSON object with no extra text or markdown.

Decide "food_type":
- "piece" if the food is naturally counted in individual units (e.g. banana, apple, egg, samosa, piece of bread)
- "weight" if the food is naturally measured by weight/volume (e.g. rice, curry, salad, soup)

Return nutrition values PER 100 GRAMS of the food (not per the whole visible portion), so the app can scale it based on the quantity the user provides:
{
  "food_name": "name of the food",
  "food_type": "piece or weight",
  "unit_weight_grams": 000,
  "estimated_quantity": 0,
  "estimated_total_grams": 000,
  "calories_per_100g": 000,
  "protein_per_100g": 0.0,
  "carbohydrates_per_100g": 0.0,
  "fat_per_100g": 0.0,
  "fiber_per_100g": 0.0,
  "confidence": "high/medium/low"
}

Field notes:
- "unit_weight_grams": average weight of ONE piece in grams (e.g. one banana ≈ 120). If food_type is "weight", set this to 0.
- "estimated_quantity": your best guess of how many pieces are visible (if food_type is "piece"), or your best guess of total grams visible (if food_type is "weight").
- "estimated_total_grams": your best guess of the total weight of the visible food in grams (quantity × unit_weight_grams for "piece", or same as estimated_quantity for "weight").
- All *_per_100g fields must be nutrition values for exactly 100 grams of this food, regardless of how much is visible.

If you cannot identify the food, return: {"error": "Could not identify food"}'''
                }
              ]
            }
          ],
          'max_tokens': 500,
          'reasoning_effort': 'none',
        }),
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw TimeoutException('Request timed out after 60s'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String content = data['choices'][0]['message']['content'];

        // Model যদি <think>...</think> ব্লক পাঠায় (thinking/reasoning trace),
        // সেটা বাদ দিয়ে শুধু আসল JSON অংশটুকু বের করা
        content = content
            .replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), '')
            .trim();

        String cleanJson = content
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        // Response-এর মধ্যে extra টেক্সট থাকলেও শুধু { } এর ভিতরের JSON অংশটুকু বের করে নেওয়া
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleanJson);
        if (jsonMatch != null) {
          cleanJson = jsonMatch.group(0)!;
        }

        return json.decode(cleanJson);
      } else {
        return {
          'error': 'API Error ${response.statusCode}: ${response.body}'
        };
      }
    } on TimeoutException catch (e) {
      return {'error': 'অনুরোধ timeout হয়েছে: ${e.message}'};
    } catch (e) {
      return {'error': 'Analysis failed: $e'};
    }
  }
}
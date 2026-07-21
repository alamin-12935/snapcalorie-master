import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';

class FoodService {
  static Future<Map<String, dynamic>> analyzeFoodImage(File imageFile) async {
    try {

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
                  'text': '''Analyze this food image and return ONLY a JSON object with no extra text or markdown:
{
  "food_name": "name of the food",
  "serving_size": "approximate serving size",
  "calories": 000,
  "protein": 0.0,
  "carbohydrates": 0.0,
  "fat": 0.0,
  "fiber": 0.0,
  "confidence": "high/medium/low"
}
If you cannot identify the food, return: {"error": "Could not identify food"}'''
                }
              ]
            }
          ],
          'max_tokens': 500,
          'reasoning_effort': 'none',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String content = data['choices'][0]['message']['content'];


        content = content
            .replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), '')
            .trim();

        String cleanJson = content
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(cleanJson);
        if (jsonMatch != null) {
          cleanJson = jsonMatch.group(0)!;
        }

        return json.decode(cleanJson);
      } else {
        return {'error': 'API Error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Analysis failed: $e'};
    }
  }
}
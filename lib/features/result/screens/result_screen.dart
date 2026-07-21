import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/food_entry.dart';

class ResultScreen extends StatefulWidget {
  final Map<String, dynamic> nutritionData;

  const ResultScreen({super.key, required this.nutritionData});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // "piece" (যেমন ফল, ডিম) অথবা "weight" (যেমন ভাত, তরকারি)
  late String _foodType;
  late double _unitWeightGrams; // এক পিসের ওজন (গ্রাম) - শুধু piece type-এর জন্য

  // Per 100g nutrition (AI থেকে পাওয়া)
  late double _caloriesPer100g;
  late double _proteinPer100g;
  late double _carbsPer100g;
  late double _fatPer100g;
  late double _fiberPer100g;

  final TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final data = widget.nutritionData;

    _foodType = (data['food_type'] ?? 'weight').toString();
    _unitWeightGrams = _toDouble(data['unit_weight_grams'], 100);

    _caloriesPer100g = _toDouble(data['calories_per_100g'], 0);
    _proteinPer100g = _toDouble(data['protein_per_100g'], 0);
    _carbsPer100g = _toDouble(data['carbohydrates_per_100g'], 0);
    _fatPer100g = _toDouble(data['fat_per_100g'], 0);
    _fiberPer100g = _toDouble(data['fiber_per_100g'], 0);

    // ডিফল্ট quantity: AI যা estimate করেছে সেটা দিয়ে শুরু হবে
    double defaultQuantity;
    if (_foodType == 'piece') {
      defaultQuantity = _toDouble(data['estimated_quantity'], 1);
      if (defaultQuantity <= 0) defaultQuantity = 1;
    } else {
      // weight type হলে ডিফল্ট কেজি-তে দেখানো হবে (estimated_total_grams থেকে কনভার্ট করে)
      final grams = _toDouble(data['estimated_total_grams'], 100);
      defaultQuantity = grams / 1000;
      if (defaultQuantity <= 0) defaultQuantity = 0.1;
    }
    _quantityController.text = _formatNumber(defaultQuantity);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  double _toDouble(dynamic value, double fallback) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  // বর্তমান input অনুযায়ী মোট ওজন (গ্রাম)
  double get _totalGrams {
    final qty = double.tryParse(_quantityController.text) ?? 0;
    if (_foodType == 'piece') {
      return qty * _unitWeightGrams;
    } else {
      // ইউজার কেজি-তে ইনপুট দিচ্ছে, গ্রামে কনভার্ট
      return qty * 1000;
    }
  }

  double get _totalCalories => _caloriesPer100g * _totalGrams / 100;
  double get _totalProtein => _proteinPer100g * _totalGrams / 100;
  double get _totalCarbs => _carbsPer100g * _totalGrams / 100;
  double get _totalFat => _fatPer100g * _totalGrams / 100;
  double get _totalFiber => _fiberPer100g * _totalGrams / 100;

  String get _servingDescription {
    final qty = double.tryParse(_quantityController.text) ?? 0;
    if (_foodType == 'piece') {
      return '${_formatNumber(qty)} পিস (~${_totalGrams.round()}g)';
    } else {
      return '${_formatNumber(qty)} kg (${_totalGrams.round()}g)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Nutrition Result',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFoodNameCard(),
            const SizedBox(height: 16),
            _buildQuantityCard(),
            const SizedBox(height: 16),
            _buildCalorieCard(),
            const SizedBox(height: 16),
            _buildNutritionDetails(),
            const SizedBox(height: 16),
            _buildAddToLogButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodNameCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.restaurant,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Food Detected',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
                Text(
                  widget.nutritionData['food_name'] ?? 'Unknown Food',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityCard() {
    final isPiece = _foodType == 'piece';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPiece ? 'কয়টি আছে?' : 'কত কেজি আছে?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isPiece
                ? 'প্রতি পিস আনুমানিক ${_unitWeightGrams.round()}g ধরা হয়েছে'
                : 'ওজন কেজি-তে লিখুন, যেমন 0.25 = ২৫০ গ্রাম',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStepButton(Icons.remove, () {
                final current = double.tryParse(_quantityController.text) ?? 0;
                final step = isPiece ? 1.0 : 0.05;
                final updated = (current - step).clamp(0.0, double.infinity);
                setState(() {
                  _quantityController.text = _formatNumber(updated);
                });
              }),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    suffixText: isPiece ? 'পিস' : 'kg',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              _buildStepButton(Icons.add, () {
                final current = double.tryParse(_quantityController.text) ?? 0;
                final step = isPiece ? 1.0 : 0.05;
                setState(() {
                  _quantityController.text = _formatNumber(current + step);
                });
              }),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'মোট আনুমানিক ওজন: ${_totalGrams.round()}g',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
    );
  }

  Widget _buildCalorieCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, Color(0xFFFF5722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Total Calories',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _totalCalories.round().toString(),
            style: GoogleFonts.poppins(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            'kcal',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutrition Details',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          _buildNutritionRow(
            'Protein',
            '${_totalProtein.toStringAsFixed(1)}g',
            AppColors.proteinColor,
            Icons.fitness_center,
          ),
          const Divider(),
          _buildNutritionRow(
            'Carbohydrates',
            '${_totalCarbs.toStringAsFixed(1)}g',
            AppColors.carbsColor,
            Icons.grain,
          ),
          const Divider(),
          _buildNutritionRow(
            'Fat',
            '${_totalFat.toStringAsFixed(1)}g',
            AppColors.fatColor,
            Icons.water_drop,
          ),
          const Divider(),
          _buildNutritionRow(
            'Fiber',
            '${_totalFiber.toStringAsFixed(1)}g',
            AppColors.primary,
            Icons.eco,
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionRow(
      String label, String value, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.textDark,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddToLogButton(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final box = Hive.box<FoodEntry>('food_entries');
        final entry = FoodEntry(
          foodName: widget.nutritionData['food_name'] ?? 'Unknown',
          calories: _totalCalories,
          protein: _totalProtein,
          carbohydrates: _totalCarbs,
          fat: _totalFat,
          fiber: _totalFiber,
          servingSize: _servingDescription,
          dateTime: DateTime.now(),
        );
        await box.add(entry);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added to daily log! ✅',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Text(
              'Add to Daily Log',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

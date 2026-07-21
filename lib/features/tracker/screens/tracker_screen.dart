import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/food_entry.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Daily Tracker',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<FoodEntry>('food_entries').listenable(),
        builder: (context, Box<FoodEntry> box, _) {
          final todayEntries = box.values.where((entry) {
            final now = DateTime.now();
            return entry.dateTime.day == now.day &&
                entry.dateTime.month == now.month &&
                entry.dateTime.year == now.year;
          }).toList();

          final totalCalories = todayEntries.fold<double>(
              0, (sum, entry) => sum + entry.calories);
          final totalProtein = todayEntries.fold<double>(
              0, (sum, entry) => sum + entry.protein);
          final totalCarbs = todayEntries.fold<double>(
              0, (sum, entry) => sum + entry.carbohydrates);
          final totalFat = todayEntries.fold<double>(
              0, (sum, entry) => sum + entry.fat);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDailyGoalCard(totalCalories),
                const SizedBox(height: 20),
                _buildMacroChart(totalProtein, totalCarbs, totalFat),
                const SizedBox(height: 20),
                _buildMacroDetails(totalProtein, totalCarbs, totalFat),
                const SizedBox(height: 20),
                _buildMealCount(todayEntries.length),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyGoalCard(double totalCalories) {
    const double goal = 2000;
    final double progress = (totalCalories / goal).clamp(0.0, 1.0);
    final double remaining = (goal - totalCalories).clamp(0, goal);
    final Color progressColor = progress > 0.9
        ? Colors.red
        : progress > 0.7
        ? Colors.orange
        : AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Daily Calorie Goal',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCalorieInfo(
                  'Consumed', '${totalCalories.toInt()}', AppColors.accent),
              _buildCalorieInfo('Goal', '${goal.toInt()}', AppColors.primary),
              _buildCalorieInfo(
                  'Remaining', '${remaining.toInt()}', AppColors.proteinColor),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).toInt()}% of daily goal',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieInfo(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroChart(double protein, double carbs, double fat) {
    final total = protein + carbs + fat;
    if (total == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Text(
              'Macro Distribution',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Icon(Icons.pie_chart_outline,
                size: 60, color: AppColors.textGrey.withOpacity(0.4)),
            const SizedBox(height: 8),
            Text(
              'No data yet',
              style: GoogleFonts.poppins(color: AppColors.textGrey),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Macro Distribution',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: protein,
                    color: AppColors.proteinColor,
                    title: 'Protein\n${protein.toStringAsFixed(1)}g',
                    radius: 80,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PieChartSectionData(
                    value: carbs,
                    color: AppColors.carbsColor,
                    title: 'Carbs\n${carbs.toStringAsFixed(1)}g',
                    radius: 80,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PieChartSectionData(
                    value: fat,
                    color: AppColors.fatColor,
                    title: 'Fat\n${fat.toStringAsFixed(1)}g',
                    radius: 80,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                borderData: FlBorderData(show: false),
                sectionsSpace: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroDetails(double protein, double carbs, double fat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Macro Goals',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          _buildMacroProgress(
              'Protein', protein, 50, AppColors.proteinColor),
          const SizedBox(height: 12),
          _buildMacroProgress(
              'Carbohydrates', carbs, 250, AppColors.carbsColor),
          const SizedBox(height: 12),
          _buildMacroProgress('Fat', fat, 65, AppColors.fatColor),
        ],
      ),
    );
  }

  Widget _buildMacroProgress(
      String label, double current, double goal, Color color) {
    final double progress = (current / goal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${current.toStringAsFixed(1)}g / ${goal.toInt()}g',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildMealCount(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.restaurant_menu, color: Colors.white, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Meals Today',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              Text(
                '$count meals logged',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
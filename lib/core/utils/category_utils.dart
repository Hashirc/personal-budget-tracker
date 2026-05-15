import 'package:flutter/material.dart';

class CategoryUtils {
  static IconData getIcon(String category) {
    switch (category.toLowerCase()) {
      case 'shopping': return Icons.shopping_bag_rounded;
      case 'food': return Icons.fastfood_rounded;
      case 'phone': return Icons.phone_android_rounded;
      case 'entertainment': return Icons.movie_creation_rounded;
      case 'education': return Icons.school_rounded;
      case 'beauty': return Icons.face_retouching_natural_rounded;
      case 'sports': return Icons.sports_basketball_rounded;
      case 'social': return Icons.people_rounded;
      case 'transportation': return Icons.directions_bus_rounded;
      case 'clothing': return Icons.checkroom_rounded;
      case 'car': return Icons.directions_car_rounded;
      case 'alcohol': return Icons.local_bar_rounded;
      case 'cigarettes': return Icons.smoking_rooms_rounded;
      case 'electronics': return Icons.devices_rounded;
      case 'travels': return Icons.flight_rounded;
      case 'health': return Icons.medical_services_rounded;
      case 'pets': return Icons.pets_rounded;
      case 'repairs': return Icons.build_rounded;
      case 'housing': return Icons.house_rounded;
      case 'home': return Icons.chair_rounded;
      case 'gifts': return Icons.card_giftcard_rounded;
      case 'donations': return Icons.volunteer_activism_rounded;
      case 'lottery': return Icons.casino_rounded;
      case 'snacks': return Icons.cookie_rounded;
      case 'kids': return Icons.child_care_rounded;
      case 'vegetables': return Icons.eco_rounded;
      case 'fruits': return Icons.apple_rounded;
      case 'settings': return Icons.settings_rounded;
      case 'salary': return Icons.account_balance_wallet_rounded;
      case 'investment': return Icons.trending_up_rounded;
      case 'part-time': return Icons.work_outline_rounded;
      case 'bonus': return Icons.star_rounded;
      case 'others': return Icons.more_horiz_rounded;
      default: return Icons.category_rounded;
    }
  }

  static Color getColor(String category) {
    final List<Color> palette = [
      Colors.redAccent, Colors.pinkAccent, Colors.purpleAccent, Colors.deepPurpleAccent,
      Colors.indigoAccent, Colors.blueAccent, Colors.lightBlueAccent, Colors.cyanAccent,
      Colors.tealAccent, Colors.green, Colors.lightGreen, Colors.lime,
      Colors.amber, Colors.orangeAccent, Colors.deepOrangeAccent, Colors.brown, Colors.blueGrey
    ];
    int hash = category.toLowerCase().hashCode;
    return palette[hash % palette.length];
  }
}

import 'package:flutter/material.dart';

enum ExpenseCategory {
  home,
  utilities,
  groceries,
  pets,
  kids,
  restaurants,
  entertainment,
  travel,
  clothing,
  car,
  health,
  treats,
  loans,
  subscriptions,
  transport,
  gifts,
  others;

  String get label {
    switch (this) {
      case ExpenseCategory.home:          return 'Home';
      case ExpenseCategory.utilities:     return 'Utilities';
      case ExpenseCategory.groceries:     return 'Groceries';
      case ExpenseCategory.pets:          return 'Pets';
      case ExpenseCategory.kids:          return 'Kids';
      case ExpenseCategory.restaurants:   return 'Restaurants';
      case ExpenseCategory.entertainment: return 'Entertainment';
      case ExpenseCategory.travel:        return 'Travel';
      case ExpenseCategory.clothing:      return 'Clothing';
      case ExpenseCategory.car:           return 'Car';
      case ExpenseCategory.health:        return 'Health';
      case ExpenseCategory.treats:        return 'Treats';
      case ExpenseCategory.loans:         return 'Loans';
      case ExpenseCategory.subscriptions: return 'Subscriptions';
      case ExpenseCategory.transport:     return 'Transport';
      case ExpenseCategory.gifts:         return 'Gifts';
      case ExpenseCategory.others:        return 'Others';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.home:          return Icons.home_rounded;
      case ExpenseCategory.utilities:     return Icons.bolt_rounded;
      case ExpenseCategory.groceries:     return Icons.local_grocery_store_rounded;
      case ExpenseCategory.pets:          return Icons.pets_rounded;
      case ExpenseCategory.kids:          return Icons.child_care_rounded;
      case ExpenseCategory.restaurants:   return Icons.restaurant_rounded;
      case ExpenseCategory.entertainment: return Icons.movie_rounded;
      case ExpenseCategory.travel:        return Icons.flight_rounded;
      case ExpenseCategory.clothing:      return Icons.checkroom_rounded;
      case ExpenseCategory.car:           return Icons.directions_car_rounded;
      case ExpenseCategory.health:        return Icons.favorite_rounded;
      case ExpenseCategory.treats:        return Icons.cake_rounded;
      case ExpenseCategory.loans:         return Icons.account_balance_rounded;
      case ExpenseCategory.subscriptions: return Icons.subscriptions_rounded;
      case ExpenseCategory.transport:     return Icons.directions_bus_rounded;
      case ExpenseCategory.gifts:         return Icons.card_giftcard_rounded;
      case ExpenseCategory.others:        return Icons.more_horiz_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.home:          return const Color(0xFF5C7AEA);
      case ExpenseCategory.utilities:     return const Color(0xFFF4A227);
      case ExpenseCategory.groceries:     return const Color(0xFF44C97B);
      case ExpenseCategory.pets:          return const Color(0xFF9C7B4E);
      case ExpenseCategory.kids:          return const Color(0xFFE84EA3);
      case ExpenseCategory.restaurants:   return const Color(0xFFE84040);
      case ExpenseCategory.entertainment: return const Color(0xFF9B5DE5);
      case ExpenseCategory.travel:        return const Color(0xFF00B4D8);
      case ExpenseCategory.clothing:      return const Color(0xFF5463A8);
      case ExpenseCategory.car:           return const Color(0xFF607D8B);
      case ExpenseCategory.health:        return const Color(0xFFE91E63);
      case ExpenseCategory.treats:        return const Color(0xFFFFAB00);
      case ExpenseCategory.loans:         return const Color(0xFFD84315);
      case ExpenseCategory.subscriptions: return const Color(0xFF1565C0);
      case ExpenseCategory.transport:     return const Color(0xFF558B2F);
      case ExpenseCategory.gifts:         return const Color(0xFFAD1457);
      case ExpenseCategory.others:        return const Color(0xFF78909C);
    }
  }
}

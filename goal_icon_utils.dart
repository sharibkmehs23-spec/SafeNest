import 'package:flutter/material.dart';

import '../../features/savings/models/savings_purpose.dart';

IconData iconForGoal(GoalIcon icon) {
  return switch (icon) {
    GoalIcon.flag => Icons.flag_rounded,
    GoalIcon.travel => Icons.flight_takeoff_rounded,
    GoalIcon.education => Icons.school_rounded,
    GoalIcon.emergency => Icons.health_and_safety_rounded,
    GoalIcon.investment => Icons.trending_up_rounded,
    GoalIcon.shopping => Icons.shopping_bag_rounded,
    GoalIcon.vehicle => Icons.two_wheeler_rounded,
    GoalIcon.gift => Icons.card_giftcard_rounded,
    GoalIcon.health => Icons.medical_services_rounded,
    GoalIcon.home => Icons.home_rounded,
    GoalIcon.cycle => Icons.pedal_bike_rounded,
    GoalIcon.subscription => Icons.subscriptions_rounded,
    GoalIcon.gold => Icons.workspace_premium_rounded,
    GoalIcon.food => Icons.restaurant_rounded,
    GoalIcon.pet => Icons.pets_rounded,
    GoalIcon.other => Icons.savings_rounded,
  };
}

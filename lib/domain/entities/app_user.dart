import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final double monthlyBudget;
  final int householdSize;
  final bool isPremium;

  const AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.monthlyBudget = 0.0,
    this.householdSize = 1,
    this.isPremium = false,
  });

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    double? monthlyBudget,
    int? householdSize,
    bool? isPremium,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      householdSize: householdSize ?? this.householdSize,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    monthlyBudget,
    householdSize,
    isPremium,
  ];
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.id,
    required super.email,
    super.displayName,
    super.monthlyBudget,
    super.householdSize,
    super.isPremium,
  });

  factory UserModel.fromDomain(AppUser user) {
    return UserModel(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      monthlyBudget: user.monthlyBudget,
      householdSize: user.householdSize,
      isPremium: user.isPremium,
    );
  }

  factory UserModel.FromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null');
    }
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      monthlyBudget: (data['monthlyBudget'] ?? 0.0).toDouble(),
      householdSize: data['householdSize'] ?? 1,
      isPremium: data['isPremium'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      if (displayName != null) 'displayName': displayName,
      'monthlyBudget': monthlyBudget,
      'householdSize': householdSize,
      'isPremium': isPremium,
    };
  }
}

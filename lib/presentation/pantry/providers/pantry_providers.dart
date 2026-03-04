import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../domain/entities/pantry_item.dart';

final pantryItemsProvider = StreamProvider<List<PantryItem>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value([]);
  }
  final repository = ref.watch(pantryRepositoryProvider);
  return repository.watchPantryItems(user.id);
});

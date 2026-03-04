import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/grocery_item.dart';

import '../providers/grocery_providers.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/providers/repository_providers.dart';
import 'package:uuid/uuid.dart';

class GroceryListsScreen extends ConsumerWidget {
  const GroceryListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(groceryListsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery Lists'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Generate Smart List',
            onPressed: () {
              // Smart generator logic
            },
          ),
        ],
      ),
      body: listsAsync.when(
        data: (lists) {
          if (lists.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: AppColors.textSecondaryLight.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No grocery lists yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: lists.length,
            itemBuilder: (context, index) {
              final list = lists[index];
              return GroceryListCard(list: list);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Create new list dialog
          final user = ref.read(authStateProvider).value;
          if (user == null) return;

          final TextEditingController _controller = TextEditingController();
          final bool? shouldCreate = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('New Grocery List'),
                content: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Weekly Essentials',
                  ),
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Create'),
                  ),
                ],
              );
            },
          );

          if (shouldCreate == true && _controller.text.isNotEmpty) {
            final repo = ref.read(groceryRepositoryProvider);
            final newList = GroceryList(
              id: const Uuid().v4(),
              userId: user.id,
              name: _controller.text.trim(),
              createdAt: DateTime.now(),
            );
            await repo.createGroceryList(newList);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class GroceryListCard extends ConsumerWidget {
  final GroceryList list;

  const GroceryListCard({super.key, required this.list});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(groceryListItemsProvider(list.id));

    final totalItems = itemsAsync.value?.length ?? 0;
    final boughtItems = itemsAsync.value?.where((i) => i.isBought).length ?? 0;
    final progress = totalItems == 0 ? 0.0 : boughtItems / totalItems;

    return InkWell(
      onTap: () {
        context.push('/grocery-list/${list.id}');
      },
      borderRadius: BorderRadius.circular(20),
      child: Card(
        elevation: list.isCompleted ? 1 : 4,
        color: list.isCompleted ? null : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: list.isCompleted
                ? AppColors.success.withOpacity(0.5)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  if (list.isCompleted)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 20,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                list.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              if (itemsAsync.isLoading)
                const LinearProgressIndicator()
              else ...[
                Text(
                  '$boughtItems/$totalItems Items',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFFE0E0E0),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      list.isCompleted ? AppColors.success : AppColors.primary,
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

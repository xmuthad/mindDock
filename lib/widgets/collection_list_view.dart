import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../models/collection.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import '../screens/collection_detail_screen.dart';

class CollectionListView extends StatelessWidget {
  final List<Collection> collections;
  final bool isLoading;
  final String? errorMessage;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback onRefresh;
  final VoidCallback onRetry;

  const CollectionListView({
    super.key,
    required this.collections,
    required this.isLoading,
    this.errorMessage,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $errorMessage'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (collections.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        onRefresh();
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          if (collection.id == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CollectionCard(
              collection: collection,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CollectionDetailScreen(
                      collection: collection,
                    ),
                  ),
                );
              },
              onFavoriteToggle: () {
                context.read<CollectionBloc>().add(
                      ToggleFavorite(
                        id: collection.id!,
                        isFavorite: !collection.isFavorite,
                      ),
                    );
              },
              onDelete: () {
                context.read<CollectionBloc>().add(
                      DeleteCollection(collection.id!),
                    );
              },
            ),
          );
        },
      ),
    );
  }
}

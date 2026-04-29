import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../blocs/collection/collection_state.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import 'collection_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CollectionBloc>().add(LoadFavorites());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: BlocBuilder<CollectionBloc, CollectionState>(
        builder: (context, state) {
          if (state.status == CollectionStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CollectionStatus.failure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.errorMessage}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CollectionBloc>().add(LoadFavorites());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final favorites = state.collections.where((c) => c.isFavorite).toList();

          if (favorites.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_outline,
              title: 'No Favorites Yet',
              subtitle: 'Tap the heart icon on any collection to add it to favorites',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<CollectionBloc>().add(LoadFavorites());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final collection = favorites[index];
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
        },
      ),
    );
  }
}

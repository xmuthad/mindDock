import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../blocs/collection/collection_state.dart';
import '../widgets/collection_list_view.dart';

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
          return CollectionListView(
            collections: state.collections,
            isLoading: state.status == CollectionStatus.loading,
            errorMessage: state.status == CollectionStatus.failure ? state.errorMessage : null,
            emptyIcon: Icons.favorite_outline,
            emptyTitle: 'No Favorites Yet',
            emptySubtitle: 'Tap the heart icon on any collection to add it to favorites',
            onRefresh: () {
              context.read<CollectionBloc>().add(LoadFavorites());
            },
            onRetry: () {
              context.read<CollectionBloc>().add(LoadFavorites());
            },
          );
        },
      ),
    );
  }
}

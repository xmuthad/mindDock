import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../blocs/collection/collection_state.dart';
import '../models/collection.dart';
import '../widgets/collection_card.dart';
import '../widgets/empty_state.dart';
import 'collection_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SourceType? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MindDock'),
        actions: [
          PopupMenuButton<SourceType?>(
            icon: Icon(
              Icons.filter_list,
              color: _selectedFilter != null
                  ? Theme.of(context).primaryColor
                  : null,
            ),
            onSelected: (SourceType? value) {
              setState(() {
                _selectedFilter = value;
              });
              if (value == null) {
                context.read<CollectionBloc>().add(LoadCollections());
              } else {
                context.read<CollectionBloc>().add(LoadBySourceType(value));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All'),
              ),
              const PopupMenuItem(
                value: SourceType.web,
                child: Text('Web'),
              ),
              const PopupMenuItem(
                value: SourceType.bilibili,
                child: Text('Bilibili'),
              ),
              const PopupMenuItem(
                value: SourceType.xiaohongshu,
                child: Text('小红书'),
              ),
            ],
          ),
        ],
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
                      context.read<CollectionBloc>().add(LoadCollections());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state.collections.isEmpty) {
            return const EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'No Collections Yet',
              subtitle: 'Tap the + button to add your first collection',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              if (_selectedFilter == null) {
                context.read<CollectionBloc>().add(LoadCollections());
              } else {
                context
                    .read<CollectionBloc>()
                    .add(LoadBySourceType(_selectedFilter!));
              }
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.collections.length,
              itemBuilder: (context, index) {
                final collection = state.collections[index];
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

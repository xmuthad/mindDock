import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/collection/collection_bloc.dart';
import 'blocs/collection/collection_event.dart';
import 'repositories/collection_repository.dart';
import 'services/database_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseService = DatabaseService();
  await databaseService.database;

  final collectionRepository = CollectionRepository(databaseService: databaseService);

  runApp(
    BlocProvider(
      create: (context) => CollectionBloc(repository: collectionRepository)
        ..add(LoadCollections()),
      child: const MindDockApp(),
    ),
  );
}

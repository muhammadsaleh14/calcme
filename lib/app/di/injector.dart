// --- File: app\di\injector.dart ---

import 'package:calcme/features/auth/data/datasources/auth_firebase_datasource.dart';
import 'package:calcme/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:calcme/features/auth/domain/repositories/auth_repository.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/notebook/presentation/bloc/notebook_bloc.dart';
import 'package:calcme/features/pages/data/datasources/page_firebase_datasource.dart';
import 'package:calcme/features/pages/data/repositories/page_repository_impl.dart';
import 'package:calcme/features/pages/domain/repositories/page_repository.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_bloc.dart';
import 'package:calcme/features/pages/presentation/bloc/ledger_page_bloc.dart';
import 'package:calcme/features/templates/data/repositories/template_repository_impl.dart';
// --- FIX: Correct import path for the implementation file ---
import 'package:calcme/features/templates/presentation/bloc/template_bloc.dart';
import 'package:calcme/features/variables/presentation/bloc/variables_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import '../../../features/calculator/presentation/bloc/calculator_bloc.dart';
// --- ADD: Import for the new data source ---
import 'package:calcme/features/templates/data/datasources/template_firebase_datasource.dart'; 
import 'package:calcme/features/templates/domain/repositories/template_repository.dart';
import '../../../features/variables/data/datasources/variable_firebase_datasource.dart';
import '../../../features/variables/data/repositories/variable_repository_impl.dart';
import '../../../features/variables/domain/repositories/variable_repository.dart';

final sl = GetIt.instance; // sl stands for Service Locator

void setupLocator() {
  // --- AUTHENTICATION ---
  // BLoC
  sl.registerLazySingleton(() => AuthBloc(authRepository: sl()));
  // Repository
  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(dataSource: sl()));
  // Data Source
  sl.registerLazySingleton<AuthFirebaseDataSource>(
      () => AuthFirebaseDataSourceImpl(firebaseAuth: sl()));

  // --- FEATURES ---

  // BLoCs
  sl.registerFactory(() => CalculatorBloc(
        variableRepository: sl(),
        pageRepository: sl(),
      ));
  sl.registerFactory(() => LedgerPageBloc(
        pageRepository: sl(),
        variableRepository: sl(),
      ));
  sl.registerFactory(() => NotebookBloc(pageRepository: sl()));
  sl.registerFactory(() => VariablesBloc(variableRepository: sl()));
  sl.registerFactory(() => AllTransactionsBloc(pageRepository: sl()));
  sl.registerFactory(() => TemplatesBloc(templateRepository: sl()));

  // Repositories
  sl.registerLazySingleton<PageRepository>(
    () => PageRepositoryImpl(dataSource: sl(), authRepository: sl()),
  );
  sl.registerLazySingleton<VariableRepository>(
    () => VariableRepositoryImpl(dataSource: sl(), authRepository: sl()),
  );
  sl.registerLazySingleton<TemplateRepository>(
    () => TemplateRepositoryImpl(dataSource: sl(), authRepository: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<VariableFirebaseDataSource>(
    () => VariableFirebaseDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<PageFirebaseDataSource>(
    () => PageFirebaseDataSourceImpl(firestore: sl()),
  );
  // --- FIX: Add the missing registration for the TemplateFirebaseDataSource ---
  sl.registerLazySingleton<TemplateFirebaseDataSource>(
    () => TemplateFirebaseDataSourceImpl(firestore: sl()),
  );

  // --- EXTERNAL ---
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}
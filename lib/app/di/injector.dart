import 'package:calcme/features/notebook/presentation/bloc/notebook_bloc.dart';
import 'package:calcme/features/pages/data/datasources/page_firebase_datasource.dart';
import 'package:calcme/features/pages/data/repositories/page_repository_impl.dart';
import 'package:calcme/features/pages/domain/repositories/page_repository.dart';
import 'package:calcme/features/pages/presentation/bloc/all_transactions_bloc.dart';
import 'package:calcme/features/pages/presentation/bloc/ledger_page_bloc.dart';
import 'package:calcme/features/variables/presentation/bloc/variables_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import '../../../features/calculator/presentation/bloc/calculator_bloc.dart';
import '../../../features/variables/data/datasources/variable_firebase_datasource.dart';
import '../../../features/variables/data/repositories/variable_repository_impl.dart';
import '../../../features/variables/domain/repositories/variable_repository.dart';

final sl = GetIt.instance; // sl stands for Service Locator

void setupLocator() {
  // BLoCs
  sl.registerFactory(() => CalculatorBloc(variableRepository: sl(),
        pageRepository: sl(),
      ));
  sl.registerFactory(() => LedgerPageBloc(
        pageRepository: sl(),
        variableRepository: sl(),
      ));
  sl.registerFactory(() => NotebookBloc(pageRepository: sl()));
  sl.registerFactory(() => VariablesBloc(variableRepository: sl()));
  sl.registerFactory(() => AllTransactionsBloc(pageRepository: sl()));
  // Repositories
  sl.registerLazySingleton<PageRepository>(
    () => PageRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<VariableRepository>(
    () => VariableRepositoryImpl(dataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<VariableFirebaseDataSource>(
    () => VariableFirebaseDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<PageFirebaseDataSource>(
    () => PageFirebaseDataSourceImpl(firestore: sl()),
  );

  // External
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}

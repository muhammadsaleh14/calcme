import 'package:calcme/app/app_shell.dart';
import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/calculator/presentation/bloc/calculator_bloc.dart';
import 'package:calcme/features/calculator/presentation/pages/calculator_page.dart';
import 'package:calcme/features/notebook/presentation/pages/notebook_page.dart';
import 'package:calcme/features/pages/presentation/pages/ledger_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Wrap the MaterialApp with BlocProvider
      create: (context) => sl<CalculatorBloc>(),
      child: const MaterialApp(
        title: 'CalcMe',
          home: AppShell(),
      ),
    );
  }
}

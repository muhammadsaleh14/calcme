import 'package:calcme/app/app_shell.dart';
import 'package:calcme/app/di/injector.dart';
import 'package:calcme/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:calcme/features/auth/presentation/pages/auth_gate.dart';
import 'package:calcme/features/calculator/presentation/bloc/calculator_bloc.dart';
import 'package:calcme/features/calculator/presentation/pages/calculator_page.dart';
import 'package:calcme/features/notebook/presentation/pages/notebook_page.dart';
import 'package:calcme/features/pages/presentation/pages/ledger_page.dart';
import 'package:calcme/features/templates/presentation/bloc/template_bloc.dart';
import 'package:calcme/features/templates/presentation/bloc/template_event.dart';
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
    // MultiBlocProvider allows us to provide multiple BLoCs to the widget tree.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<AuthBloc>()),
        BlocProvider(create: (context) => sl<CalculatorBloc>()),
        BlocProvider(
            create: (context) => sl<TemplatesBloc>()..add(LoadTemplates())),
      ],
      child: const MaterialApp(
        title: 'CalcMe',
        // The AuthGate now decides which screen to show.
        home: AuthGate(),
      ),
    );
  }
}

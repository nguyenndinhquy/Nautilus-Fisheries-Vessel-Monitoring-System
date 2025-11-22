import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:quanlytauca/core/services/token_service.dart';
import 'package:quanlytauca/features/auth/data/datasources/auth_api.dart'; // Added import
import 'package:quanlytauca/features/auth/data/repositories/auth_repository.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_cubit.dart';
import 'package:quanlytauca/features/auth/presentation/screens/auth_gate.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) => const FlutterSecureStorage(),
        ),
        RepositoryProvider(
          create: (context) => TokenService(
            RepositoryProvider.of<FlutterSecureStorage>(context),
          ),
        ),
        RepositoryProvider( // Added AuthApi provider
          create: (context) => AuthApi(),
        ),
        RepositoryProvider(
          create: (context) => AuthRepository(
            authApi: RepositoryProvider.of<AuthApi>(context), // Pass AuthApi
            tokenService: RepositoryProvider.of<TokenService>(context), // Pass TokenService
          ),
        ),
      ],
      child: BlocProvider(
        create: (context) => SigninCubit(
          authRepository: RepositoryProvider.of<AuthRepository>(context),
        ),
        child: MaterialApp(
          home: const AuthGate(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

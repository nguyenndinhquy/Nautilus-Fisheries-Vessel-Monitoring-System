import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_cubit.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_state.dart';
import 'package:quanlytauca/features/auth/presentation/screens/signin_screen.dart';
import 'package:quanlytauca/Home/Homepage.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SigninCubit, SigninState>(
      builder: (context, state) {
        if (state is SigninSuccess) {
          return const Homepage();
        } else {
          return const SignInScreen();
        }
      },
    );
  }
}

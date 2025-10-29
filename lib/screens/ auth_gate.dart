import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_booking/bloc/auth/auth_bloc.dart';
import 'package:hotel_booking/bloc/auth/auth_state.dart';
import 'package:hotel_booking/screens/home_screen.dart';
import 'package:hotel_booking/screens/signup_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // Show error messages
        if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'An error occurred'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        // Show loading indicator
        if (state.status == AuthStatus.initial || 
            state.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show home screen if authenticated
        if (state.status == AuthStatus.authenticated) {
          return const HomeScreen();
        }

        // Show auth screen if not authenticated
        return const AuthScreen();
      },
    );
  }
}

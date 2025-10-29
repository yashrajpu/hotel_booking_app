import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hotel_booking/bloc/auth/auth_bloc.dart';
import 'package:hotel_booking/bloc/auth/auth_event.dart';
import 'package:hotel_booking/bloc/hotel/hotel_bloc.dart';
import 'package:hotel_booking/bloc/hotel/hotel_event.dart';
import 'package:hotel_booking/firebase_options.dart';
import 'package:hotel_booking/repositories/auth_repository.dart';
import 'package:hotel_booking/repositories/hotel_repository.dart';
import 'package:hotel_booking/screens/%20auth_gate.dart';
import 'package:hotel_booking/services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,

  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) => AuthRepository(),
        ),
        RepositoryProvider(
          create: (context) => HotelRepository(
            apiService: ApiService(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AuthCheckRequested()),
          ),
          BlocProvider(
            create: (context) => HotelBloc(
              repository: context.read<HotelRepository>(),
            )..add(LoadHotelsEvent()),
          ),
        ],
        child: MaterialApp(
          title: 'Hotel Booking',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              elevation: 0,
              centerTitle: true,
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

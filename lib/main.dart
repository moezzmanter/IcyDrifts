import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/services/connectivity_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/cloudinary_storage_repository.dart';
import 'repositories/event_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_event_repository.dart';
import 'repositories/firestore_reservation_repository.dart';
import 'repositories/image_storage_repository.dart';
import 'repositories/reservation_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/event_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/reservation_viewmodel.dart';
import 'views/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('fr_FR');
  runApp(const IcyDriftsApp());
}

class IcyDriftsApp extends StatelessWidget {
  const IcyDriftsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ConnectivityService>(create: (_) => ConnectivityService()),
        Provider<AuthRepository>(create: (_) => FirebaseAuthRepository()),
        Provider<EventRepository>(create: (_) => FirestoreEventRepository()),
        Provider<ReservationRepository>(
          create: (_) => FirestoreReservationRepository(),
        ),
        Provider<ImageStorageRepository>(
          create: (_) => CloudinaryStorageRepository(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (ctx) => AuthViewModel(
            authRepository: ctx.read<AuthRepository>(),
            connectivityService: ctx.read<ConnectivityService>(),
          ),
        ),
        ChangeNotifierProxyProvider<AuthViewModel, EventViewModel>(
          create: (ctx) =>
              EventViewModel(eventRepository: ctx.read<EventRepository>()),
          update: (_, authVm, eventVm) {
            final vm = eventVm!;
            vm.bindAuthState(authVm.canAccessApp);
            return vm;
          },
        ),
        ChangeNotifierProxyProvider<AuthViewModel, ReservationViewModel>(
          create: (ctx) => ReservationViewModel(
            reservationRepository: ctx.read<ReservationRepository>(),
            connectivityService: ctx.read<ConnectivityService>(),
          ),
          update: (_, authVm, reservationVm) {
            final vm = reservationVm!;
            vm.bindUser(authVm.canAccessApp ? authVm.account?.uid : null);
            return vm;
          },
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (ctx) => ProfileViewModel(
            authRepository: ctx.read<AuthRepository>(),
            imageStorageRepository: ctx.read<ImageStorageRepository>(),
            connectivityService: ctx.read<ConnectivityService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const AuthGate(),
      ),
    );
  }
}

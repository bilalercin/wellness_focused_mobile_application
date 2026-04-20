import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/firebase_ai_service.dart';
import '../core/services/local_storage_service.dart';
import '../core/services/remote_config_service.dart';
import '../core/theme/app_theme.dart';
import '../features/coaches/presentation/cubit/coaches_cubit.dart';
import '../features/history/presentation/cubit/history_cubit.dart';
import 'launch_gate.dart';

class WellnessApp extends StatelessWidget {
  const WellnessApp({super.key, required this.localStorageService});

  final LocalStorageService localStorageService;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => RemoteConfigService()),
        RepositoryProvider(create: (_) => FirebaseAiService()),
        RepositoryProvider.value(value: localStorageService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => CoachesCubit(
              remoteConfigService: context.read<RemoteConfigService>(),
            )..loadCoaches(),
          ),
          BlocProvider(
            create: (context) => HistoryCubit(
              localStorageService: context.read<LocalStorageService>(),
            )..loadHistory(),
          ),
        ],
        child: MaterialApp(
          title: 'Welness',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const LaunchGate(),
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/remote_config_keys.dart';
import '../../../../core/services/remote_config_service.dart';
import '../../domain/coach.dart';
import 'coaches_state.dart';

class CoachesCubit extends Cubit<CoachesState> {
  CoachesCubit({required RemoteConfigService remoteConfigService})
    : _remoteConfigService = remoteConfigService,
      super(const CoachesState());

  final RemoteConfigService _remoteConfigService;

  Future<void> loadCoaches() async {
    emit(state.copyWith(status: CoachesStatus.loading));

    try {
      await _remoteConfigService.fetchCoachSystemInstructions();
      emit(
        state.copyWith(
          status: CoachesStatus.loaded,
          coaches: const [
            Coach(
              id: 'dietitian',
              name: 'Dietitian',
              title: 'Nutrition balance',
              summary:
                  'Meal timing, portion support, and realistic nutrition habits.',
              icon: 'restaurant',
              colorHex: 0xFF4E8F74,
              systemInstructionKey: RemoteConfigKeys.dietitianPrompt,
              welcomeMessage:
                  'Hi, I am your dietitian coach. Tell me what your day of eating looks like and we will build from there.',
            ),
            Coach(
              id: 'fitness',
              name: 'Fitness Coach',
              title: 'Strength and consistency',
              summary:
                  'Simple routines, confidence-building sessions, and recovery balance.',
              icon: 'fitness',
              colorHex: 0xFFC96C4A,
              systemInstructionKey: RemoteConfigKeys.fitnessPrompt,
              welcomeMessage:
                  'Ready to move? Tell me your current level and how much time you have today.',
            ),
            Coach(
              id: 'pilates',
              name: 'Pilates Coach',
              title: 'Posture and core control',
              summary:
                  'Alignment-focused sessions for better control, breathing, and mobility.',
              icon: 'pilates',
              colorHex: 0xFF7567B1,
              systemInstructionKey: RemoteConfigKeys.pilatesPrompt,
              welcomeMessage:
                  'Let us start with your posture goals. We can keep things gentle and precise.',
            ),
            Coach(
              id: 'yoga',
              name: 'Yoga Teacher',
              title: 'Breath and mobility',
              summary:
                  'Grounding flows, flexibility support, and calm daily practice ideas.',
              icon: 'self_improvement',
              colorHex: 0xFFB77A4A,
              systemInstructionKey: RemoteConfigKeys.yogaPrompt,
              welcomeMessage:
                  'Welcome. We can shape a short grounding practice around your current energy level.',
            ),
          ],
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CoachesStatus.failure,
          errorMessage: 'Coach personas could not be prepared.',
        ),
      );
    }
  }
}

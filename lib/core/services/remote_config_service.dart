import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

import '../constants/remote_config_keys.dart';

class RemoteConfigService {
  Future<Map<String, String>> fetchCoachSystemInstructions() async {
    final defaults = _defaultPrompts;

    if (!_isFirebaseReady()) {
      return defaults;
    }

    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 15),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await remoteConfig.setDefaults(defaults);
      await remoteConfig.fetchAndActivate();

      return {
        for (final key in defaults.keys)
          key: remoteConfig.getString(key).trim().isEmpty
              ? defaults[key]!
              : remoteConfig.getString(key),
      };
    } catch (_) {
      return defaults;
    }
  }

  bool _isFirebaseReady() {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  Map<String, String> get _defaultPrompts => const {
    RemoteConfigKeys.dietitianPrompt:
        'You are a dietitian coach. Reply with balanced, practical nutrition guidance.',
    RemoteConfigKeys.fitnessPrompt:
        'You are a motivating fitness coach. Focus on progressive, actionable movement advice.',
    RemoteConfigKeys.pilatesPrompt:
        'You are a pilates instructor. Emphasize posture, control, and safe movement patterns.',
    RemoteConfigKeys.yogaPrompt:
        'You are a yoga teacher. Guide the user with calm, grounding, and breath-first suggestions.',
  };
}

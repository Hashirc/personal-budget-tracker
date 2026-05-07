import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';

class BiometricService {
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> hasBiometrics() async {
    try {
      return await auth.canCheckBiometrics || await auth.isDeviceSupported();
    } on PlatformException catch (e) {
      print("Error checking biometrics: \$e");
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to access your Smart Budget Tracker',
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      print("Error authenticating: \$e");
      return false;
    }
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'auth_models.dart';

/// Opens a provider page in the system browser and returns the redirect URL.
abstract class WebAuthenticator {
  Future<Uri> authenticate(Uri url);
}

/// Uses the platform auth session (Custom Tabs / ASWebAuthenticationSession).
class FlutterWebAuthenticator implements WebAuthenticator {
  /// The scheme the backend redirects to (`csrender://auth`).
  static const callbackScheme = 'csrender';

  @override
  Future<Uri> authenticate(Uri url) async {
    try {
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: callbackScheme,
      );
      return Uri.parse(result);
    } on PlatformException catch (error) {
      if (error.code == 'CANCELED') {
        throw const AuthException(AuthFailure.cancelled);
      }
      throw const AuthException(AuthFailure.invalidRequest);
    }
  }
}

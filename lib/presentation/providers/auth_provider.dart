import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/utils/phone.dart';

/// Phone + password accounts backed by Supabase Auth.
///
/// Supabase's phone provider requires a paid SMS service, so each phone
/// number is mapped to a placeholder email and signed up with the email
/// provider instead. No email is ever sent; "Confirm email" must be turned
/// off in Supabase → Authentication → Sign In / Providers → Email.
class AuthProvider with ChangeNotifier {
  /// Domain for the placeholder emails. Changing it later orphans existing
  /// accounts, so leave it alone once people have signed up.
  static const String _emailDomain = 'phone.ausc-alumni.app';

  GoTrueClient? _auth;
  StreamSubscription<AuthState>? _subscription;
  bool? _isAdmin;

  AuthProvider() {
    try {
      _auth = Supabase.instance.client.auth;
      _subscription = _auth!.onAuthStateChange.listen((event) {
        notifyListeners();
        if (event.session == null) {
          _isAdmin = false;
        } else {
          _loadAdminStatus();
        }
      });
      if (isSignedIn) _loadAdminStatus();
    } catch (e) {
      debugPrint('Auth unavailable: $e');
    }
  }

  User? get user => _auth?.currentUser;
  bool get isSignedIn => user != null;

  /// True when the signed-in account is listed in the Supabase `admins`
  /// table. Null while the check is still in flight.
  bool get isAdmin => _isAdmin == true;

  /// Re-check admin rights. Call after granting or revoking a role in
  /// Supabase so the UI reflects it without forcing a re-login.
  Future<void> refreshAdminStatus() => _loadAdminStatus();

  /// Ask Supabase whether this account is an administrator.
  ///
  /// Relies on the "Admins can read own record" RLS policy, so the query can
  /// only ever return the caller's own row.
  Future<void> _loadAdminStatus() async {
    final currentUser = _auth?.currentUser;
    if (currentUser == null) {
      if (_isAdmin != false) {
        _isAdmin = false;
        notifyListeners();
      }
      return;
    }

    try {
      final rows = await Supabase.instance.client
          .from('admins')
          .select('user_id')
          .eq('user_id', currentUser.id)
          .limit(1);
      final admin = rows.isNotEmpty;
      debugPrint(
        'Admin check: user=${currentUser.id} '
        'phone=${currentUser.userMetadata?['phone']} '
        'rows=${rows.length} isAdmin=$admin',
      );
      if (_isAdmin != admin) {
        _isAdmin = admin;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Admin check failed (is the admins table created?): $e');
      if (_isAdmin != false) {
        _isAdmin = false;
        notifyListeners();
      }
    }
  }

  String get displayName =>
      (user?.userMetadata?['full_name'] as String?)?.trim() ?? '';

  /// Canonical phone number (8801XXXXXXXXX) of the signed-in user.
  String get phone => (user?.userMetadata?['phone'] as String?) ?? '';

  String get firstName => displayName.split(' ').first;

  static String _emailFor(String canonicalPhone) =>
      '$canonicalPhone@$_emailDomain';

  GoTrueClient get _client {
    final auth = _auth;
    if (auth == null) {
      throw const AuthFailure('Accounts are unavailable right now.');
    }
    return auth;
  }

  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
    PhoneCountry? country,
  }) async {
    final canonical = Phone.normalizeNational(
      country ?? Phone.bangladesh,
      phone,
    );
    if (canonical == null) {
      throw const AuthFailure('Enter a valid mobile number.');
    }

    try {
      final response = await _client.signUp(
        email: _emailFor(canonical),
        password: password,
        data: {'full_name': name.trim(), 'phone': canonical},
      );
      if (response.session == null) {
        // Supabase created the user but is waiting for email confirmation,
        // which can never arrive for a placeholder address.
        throw const AuthFailure(
          'Sign-up needs one more setup step: turn off "Confirm email" in '
          'Supabase Authentication settings.',
        );
      }
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e));
    }
  }

  Future<void> signIn({
    required String phone,
    required String password,
    PhoneCountry? country,
  }) async {
    final canonical = Phone.normalizeNational(
      country ?? Phone.bangladesh,
      phone,
    );
    if (canonical == null) {
      throw const AuthFailure('Enter a valid mobile number.');
    }

    try {
      await _client.signInWithPassword(
        email: _emailFor(canonical),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      _isAdmin = false;
      await _auth?.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }

  /// Name of the Supabase Edge Function that makes and checks recovery codes.
  static const String _recoveryFunction = 'recovery-code';

  /// Ask the server for a new one-time recovery code. Needs a signed-in user.
  ///
  /// The code is shown once; the server keeps only a hash.
  Future<String> createRecoveryCode() async {
    final session = _auth?.currentSession;
    if (session == null || session.accessToken.isEmpty) {
      throw const AuthFailure('Sign in first to get a recovery code.');
    }
    try {
      final response = await Supabase.instance.client.functions.invoke(
        _recoveryFunction,
        body: {'action': 'create', 'access_token': session.accessToken},
      );
      final data = response.data;
      if (data is Map && data['ok'] == true && data['code'] is String) {
        return data['code'] as String;
      }
      throw AuthFailure(
        _serverMessage(data, 'Could not create a recovery code. Try again.'),
      );
    } on AuthFailure {
      rethrow;
    } catch (e) {
      debugPrint('createRecoveryCode error: $e');
      throw const AuthFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
  }

  /// Reset the password of [phone] with its recovery code and a new password.
  ///
  /// The code works one time. After a reset the user must get a new code from
  /// Settings ("Recovery code").
  Future<void> resetPasswordWithCode({
    required String phone,
    required String code,
    required String newPassword,
    PhoneCountry? country,
  }) async {
    final canonical = Phone.normalizeNational(
      country ?? Phone.bangladesh,
      phone,
    );
    if (canonical == null) {
      throw const AuthFailure('Enter a valid mobile number.');
    }
    try {
      final response = await Supabase.instance.client.functions.invoke(
        _recoveryFunction,
        body: {
          'action': 'reset',
          'phone': canonical,
          'code': code.trim(),
          'new_password': newPassword,
        },
      );
      final data = response.data;
      if (data is Map && data['ok'] == true) return;
      throw AuthFailure(
        _serverMessage(
          data,
          'Could not reset the password. Check your number and recovery code.',
        ),
      );
    } on AuthFailure {
      rethrow;
    } catch (e) {
      debugPrint('resetPasswordWithCode error: $e');
      throw const AuthFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
  }

  static String _serverMessage(dynamic data, String fallback) {
    if (data is Map && data['error'] is String) {
      final message = (data['error'] as String).trim();
      if (message.isNotEmpty) return message;
    }
    return fallback;
  }

  String _friendlyMessage(AuthException e) {
    final message = e.message.toLowerCase();
    if (message.contains('already registered') ||
        message.contains('already been registered') ||
        e.code == 'user_already_exists') {
      return 'An account with this number already exists. Try signing in.';
    }
    if (message.contains('invalid login credentials')) {
      return 'Incorrect mobile number or password.';
    }
    if (message.contains('email not confirmed')) {
      return 'This account is waiting for confirmation. Turn off "Confirm '
          'email" in Supabase Authentication settings.';
    }
    if (message.contains('password')) return e.message;
    if (message.contains('rate limit') || e.statusCode == '429') {
      return 'Too many attempts. Please wait a minute and try again.';
    }
    return 'Something went wrong. Check your connection and try again.';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

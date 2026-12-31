import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/l10n/language.dart';

/// Where someone is between the phone number and the session.
class SignIn {
  const SignIn({this.phone, this.nextCodeAt, this.wrongCodes = 0});

  /// The server blocks a code after this many wrong attempts, without saying it.
  static const _maxWrongCodes = 5;

  /// The number that received the last code, as the server stores it.
  final String? phone;

  /// When the server accepts to send another code to [phone].
  final DateTime? nextCodeAt;

  /// Wrong attempts since the last code.
  final int wrongCodes;

  /// Whether only a new code can work.
  bool get isBlocked => wrongCodes >= _maxWrongCodes;
}

final signInProvider = NotifierProvider<SignInController, SignIn>(
  SignInController.new,
);

class SignInController extends Notifier<SignIn> {
  /// The delay of the server between two codes.
  static const _delay = Duration(seconds: 60);

  @override
  SignIn build() => const SignIn();

  /// Asks for a code, unless [phone] received one less than a minute ago.
  ///
  /// Throws an [ApiFailure] when the server cannot be asked or refuses.
  Future<void> requestCode(String phone, AppLanguage language) async {
    final SignIn(phone: lastPhone, :nextCodeAt) = state;
    if (phone == lastPhone && nextCodeAt!.isAfter(clock.now())) return;

    try {
      await ref
          .read(authRepositoryProvider)
          .requestCode(phone: phone, language: language);
      state = SignIn(phone: phone, nextCodeAt: clock.now().add(_delay));
    } on TooManyRequestsFailure catch (failure) {
      if (phone == lastPhone) {
        // The last code may still be good.
        state = SignIn(
          phone: phone,
          nextCodeAt: waitEnd(failure),
          wrongCodes: state.wrongCodes,
        );
      }
      rethrow;
    }
  }

  /// Opens the session with the [code] that the phone received.
  ///
  /// Throws an [ApiFailure] when the server cannot be asked or refuses.
  Future<void> verifyCode(String code, AppLanguage language) async {
    final Session session;
    try {
      session = await ref
          .read(authRepositoryProvider)
          .verifyCode(phone: state.phone!, code: code, language: language);
    } on InvalidRequestFailure catch (failure) {
      if (failure.concerns('code')) {
        state = SignIn(
          phone: state.phone,
          nextCodeAt: state.nextCodeAt,
          wrongCodes: state.wrongCodes + 1,
        );
      }
      rethrow;
    }
    await ref.read(sessionProvider.notifier).start(session, language);
    // This code is used: the next sign-in needs another one.
    state = const SignIn();
  }

  /// When the server accepts a request again.
  static DateTime waitEnd(TooManyRequestsFailure failure) =>
      clock.now().add(failure.retryAfter ?? _delay);
}

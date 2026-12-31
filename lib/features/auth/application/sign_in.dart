import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/l10n/language.dart';

/// Where someone is between the phone number and the session.
class SignIn {
  const SignIn({this.phone, this.nextCodeAt});

  /// The number that received the last code, as the server stores it.
  final String? phone;

  /// When the server accepts to send another code to [phone].
  final DateTime? nextCodeAt;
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
        state = SignIn(phone: phone, nextCodeAt: waitEnd(failure));
      }
      rethrow;
    }
  }

  /// When the server accepts a request again.
  static DateTime waitEnd(TooManyRequestsFailure failure) =>
      clock.now().add(failure.retryAfter ?? _delay);
}

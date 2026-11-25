import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_rest_auth.dart';
import 'models.dart';

/// Provider for [FirebaseRestAuth].
///
/// Must be overridden in the app with a configured instance (e.g. with apiKey).
final dfFirebaseRestAuthProvider = Provider<FirebaseRestAuth>((ref) {
  throw UnimplementedError(
    'dfFirebaseRestAuthProvider must be overridden with apiKey',
  );
});

/// Stream provider for auth state changes on [FirebaseRestAuth].
final dfFirebaseRestAuthStateProvider =
    StreamProvider<FirebaseRestUser?>((ref) {
  final auth = ref.watch(dfFirebaseRestAuthProvider);
  return auth.authStateChanges;
});

/// Current authenticated [FirebaseRestUser], or null if not signed in.
final dfFirebaseRestCurrentUserProvider = Provider<FirebaseRestUser?>((ref) {
  return ref.watch(dfFirebaseRestAuthStateProvider).maybeWhen(
        data: (user) => user,
        orElse: () => ref.watch(dfFirebaseRestAuthProvider).currentUser,
      );
});

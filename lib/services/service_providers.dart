import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import 'auth_service.dart';
import 'menu_repository.dart';
import 'order_repository.dart';
import 'settings_repository.dart';
import 'storage_service.dart';
import 'user_repository.dart';

/// Overridden in main() once SharedPreferences has loaded.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final userRepositoryProvider = Provider((ref) => UserRepository(ref.watch(firestoreProvider)));
final authServiceProvider = Provider((ref) => AuthService(FirebaseAuth.instance, ref.watch(userRepositoryProvider)));
final menuRepositoryProvider = Provider((ref) => MenuRepository(ref.watch(firestoreProvider)));
final orderRepositoryProvider = Provider((ref) => OrderRepository(ref.watch(firestoreProvider)));
final settingsRepositoryProvider = Provider((ref) => SettingsRepository(ref.watch(firestoreProvider)));
final statsRepositoryProvider = Provider((ref) => StatsRepository(ref.watch(firestoreProvider)));
final storageServiceProvider = Provider((ref) => StorageService(FirebaseStorage.instance));
final functionsProvider = Provider((ref) => FirebaseFunctions.instanceFor(region: AppConstants.functionsRegion));

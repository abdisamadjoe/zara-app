import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_providers.dart';
import 'models/app_user.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class ZaraApp extends ConsumerWidget {
  const ZaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // Once the user's document loads: sign out blocked customers, otherwise start push notifications.
    ref.listen<AsyncValue<AppUser?>>(currentUserProvider, (_, next) {
      final user = next.value;
      if (user == null) return;
      if (user.isBlocked) {
        signOut(ref);
        scaffoldMessengerKey.currentState?.showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.danger,
            content: Text('This account has been blocked. Please contact the restaurant.'),
          ),
        );
        return;
      }
      if (Firebase.apps.isEmpty) return; // demo mode runs without Firebase
      final messaging = ref.read(messagingServiceProvider);
      messaging.onOpenOrder = (id) => router.push(user.isAdmin ? '/admin/order/$id' : '/order/$id');
      messaging.register(user.uid);
      messaging.flushPending();
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: router,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/profile/presentation/screens/profile_setup_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/rides/presentation/screens/chat_screen.dart';
import '../../features/rides/presentation/screens/offer_ride_screen.dart';
import '../../features/rides/presentation/screens/post_ride_need_screen.dart';
import '../../features/rides/presentation/screens/ride_detail_screen.dart';
import '../../features/rides/presentation/screens/driver_active_ride_screen.dart';
import '../../features/rides/presentation/screens/passenger_active_ride_screen.dart';
import '../../features/rides/presentation/screens/rating_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart'; // NEW
import '../../features/rides/presentation/screens/ride_history_screen.dart'; // NEW
import '../../shared/models/ride_model.dart';
import '../../shared/models/user_model.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/home/presentation/screens/main_layout_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', pageBuilder: (context, state) => CustomTransitionPage(key: state.pageKey, child: const OnboardingScreen(), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child))),
      GoRoute(path: '/login', pageBuilder: (context, state) => CustomTransitionPage(key: state.pageKey, child: const LoginScreen(), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation), child: child)))),
      GoRoute(
        path: '/verify',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpScreen(phoneNumber: extra['phone'] ?? '', verificationId: extra['verificationId'] ?? '');
        },
      ),
      GoRoute(path: '/setup', builder: (context, state) => const ProfileSetupScreen()),
      GoRoute(
        path: '/home',
        // Now points to the wrapper that decides what to show!
        pageBuilder: (context, state) => CustomTransitionPage(key: state.pageKey, child: const MainLayoutScreen(), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child)),
      ),
      GoRoute(path: '/offer-ride', pageBuilder: (context, state) => CustomTransitionPage(key: state.pageKey, child: const OfferRideScreen(), transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child))),
      GoRoute(
        path: '/ask-ride',
        pageBuilder: (context, state) => CustomTransitionPage(key: state.pageKey, child: const PostRideNeedScreen(), transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child)),
      ),
      GoRoute(
        path: '/ride-detail',
        pageBuilder: (context, state) {
          final ride = state.extra as RideModel;
          return CustomTransitionPage(key: state.pageKey, child: RideDetailScreen(ride: ride), transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child));
        },
      ),
      GoRoute(
        path: '/driver-dashboard',
        pageBuilder: (context, state) {
          final ride = state.extra as RideModel;
          return CustomTransitionPage(key: state.pageKey, child: DriverActiveRideScreen(ride: ride), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child));
        },
      ),
      GoRoute(
        path: '/passenger-dashboard',
        pageBuilder: (context, state) {
          final ride = state.extra as RideModel;
          return CustomTransitionPage(key: state.pageKey, child: PassengerActiveRideScreen(ride: ride), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child));
        },
      ),
      GoRoute(
        path: '/rating',
        pageBuilder: (context, state) {
          final ride = state.extra as RideModel;
          return CustomTransitionPage(key: state.pageKey, child: RatingScreen(ride: ride), transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child));
        },
      ),
      // NEW ROUTES FOR DRAWER
      GoRoute(
        path: '/edit-profile',
        pageBuilder: (context, state) {
          final user = state.extra as UserModel;
          return CustomTransitionPage(key: state.pageKey, child: EditProfileScreen(currentUser: user), transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child));
        },
      ),
      // FIXED: Removed the currentUser parameter and extra state casting since the screen handles it internally!
      GoRoute(
        path: '/history',
        pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const RideHistoryScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)), child: child)
        ),
      ),
      GoRoute(
        // ✅ CORRECT: Must use a colon ":" before rideId
        path: '/chat/:rideId',
        builder: (context, state) {
          // Extracts the ID from the URL string
          final rideId = state.pathParameters['rideId']!;
          return ChatScreen(rideId: rideId);
        },
      ),
    ],
  );
});
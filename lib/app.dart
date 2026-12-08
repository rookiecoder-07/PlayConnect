import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/matches_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/turfs_screen.dart';
import 'services/auth_service.dart';
import 'state/app_state.dart';

/// Root application widget configuring global theme, routing shell, and root state.
class PlayConnectApp extends StatefulWidget {
  final AppState? appState;

  const PlayConnectApp({super.key, this.appState});

  @override
  State<PlayConnectApp> createState() => _PlayConnectAppState();
}

class _PlayConnectAppState extends State<PlayConnectApp> {
  // Single persistent state coordinator instance passed across the entire widget tree.
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.appState ?? AppState();
  }

  @override
  void dispose() {
    // Releases ChangeNotifier resources when the root widget is destroyed to prevent leaks.
    if (widget.appState == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder listens to AppState notifications and triggers selective rebuilds
    // of the entire widget hierarchy whenever data changes without external packages.
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'PlayConnect',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.dark,
          // Material 3 Dark theme specification with custom color tokens.
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(
              0xFF0F1115,
            ), // Deep charcoal background
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFCCFF00), // Lime green sports accent
              onPrimary: Color(0xFF0F172A),
              secondary: Color(0xFF38BDF8),
              surface: Color(0xFF1E2228),
              onSurface: Colors.white,
              surfaceContainerHighest: Color(0xFF282F3A),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F1115),
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              iconTheme: IconThemeData(color: Colors.white),
            ),
            // Material 3 bottom navigation bar styling with custom indicator pill.
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF16191E),
              indicatorColor: const Color(0xFFCCFF00),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFCCFF00),
                  );
                }
                return const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF94A3B8),
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: Color(0xFF0F172A));
                }
                return const IconThemeData(color: Color(0xFF94A3B8));
              }),
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1E2228),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2E3642), width: 1),
              ),
            ),
            snackBarTheme: const SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          home: AuthGate(state: _state),
        );
      },
    );
  }
}

/// Authentication Gate listening to Firebase auth state changes.
/// Directs authenticated users to MainNavigationShell, unauthenticated users to LoginScreen,
/// and displays a centered loading indicator while connecting.
class AuthGate extends StatelessWidget {
  final AppState state;

  const AuthGate({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFCCFF00)),
            ),
          );
        }

        if (snapshot.data == null) {
          return const LoginScreen();
        }

        return MainNavigationShell(state: state);
      },
    );
  }
}

/// Main shell managing bottom navigation bar and active tab state.
class MainNavigationShell extends StatefulWidget {
  final AppState state;

  const MainNavigationShell({super.key, required this.state});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  // Current active navigation index (0: Home, 1: Turfs, 2: Matches, 3: Profile).
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(state: widget.state, onNavigateTab: _onTabSelected),
      TurfsScreen(state: widget.state),
      MatchesScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];

    // PopScope intercepts the Android system back button gesture:
    // returns to the Home tab first if on another tab rather than abruptly exiting.
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          setState(() {
            _currentIndex = 0; // Return to Home tab on back press
          });
        }
      },
      child: Scaffold(
        // IndexedStack preserves the scroll position and widget state of all 4 tabs simultaneously.
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.stadium_outlined),
              selectedIcon: Icon(Icons.stadium_rounded),
              label: 'Turfs',
            ),
            NavigationDestination(
              icon: Icon(Icons.group_outlined),
              selectedIcon: Icon(Icons.group_rounded),
              label: 'Matches',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

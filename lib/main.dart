import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants.dart';
import 'screens/screens.dart';
import 'home.dart';
import 'models/models.dart';
import 'models/user_dao.dart';
import 'firebase_options.dart';
import 'providers.dart';
import 'data/repositories/db_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final repository = HeadhunterRepository();
  await repository.init();

  final userDao = UserDao();

  runApp(
    ProviderScope(
      overrides: [
        headhunterRepositoryProvider.overrideWith(() => repository),
        userDaoProvider.overrideWith((ref) => userDao),
      ],
      child: HeadHunter(userDao: userDao),
    ),
  );
}

/// Allows the ability to scroll by dragging with touch, mouse, and trackpad.
class CustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad
  };
}

class HeadHunter extends StatefulWidget {
  const HeadHunter({super.key, required this.userDao});

  final UserDao userDao;

  @override
  State<HeadHunter> createState() => _HeadHunterState();
}

class _HeadHunterState extends State<HeadHunter> {
  ThemeMode themeMode = ThemeMode.light;
  ColorSelection colorSelected = ColorSelection.blue;

  /// Manages user's job applications in the app
  final ApplicationManager _applicationManager = ApplicationManager();

  /// Manage user's saved candidates (like favorites)
  final FavoritesManager _favoritesManager = FavoritesManager();

  Page<dynamic> _fadeSlidePage({
    required LocalKey pageKey,
    required Widget child,
  }) {
    return CustomTransitionPage<dynamic>(
      key: pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  late final _router = GoRouter(
    initialLocation: '/login',
    redirect: _appRedirect,
    refreshListenable: widget.userDao,
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) {
          return _fadeSlidePage(
            pageKey: state.pageKey,
            child: const LoginPage(),
          );
        },
      ),
      GoRoute(
        path: '/recruiter/:tab',
        pageBuilder: (context, state) {
          final tab =
              int.tryParse(state.pathParameters['tab'] ?? '') ?? 0;
          return _fadeSlidePage(
            pageKey: state.pageKey,
            child: Home(
              recruiterMode: true,
              applicationManager: _applicationManager,
              favoritesManager: _favoritesManager,
              changeTheme: changeThemeMode,
              changeColor: changeColor,
              colorSelected: colorSelected,
              openedUri: state.uri.toString(),
              tab: tab.clamp(0, RecruiterTab.maxIndex),
            ),
          );
        },
      ),
      GoRoute(
          path: '/:tab',
          redirect: (context, state) => _employeeRouteRedirect(state),
          pageBuilder: (context, state) {
            final tab =
                int.tryParse(state.pathParameters['tab'] ?? '') ?? 0;
            return _fadeSlidePage(
              pageKey: state.pageKey,
              child: Home(
                recruiterMode: false,
                applicationManager: _applicationManager,
                favoritesManager: _favoritesManager,
                changeTheme: changeThemeMode,
                changeColor: changeColor,
                colorSelected: colorSelected,
                openedUri: state.uri.toString(),
                tab: tab,
              ),
            );
          },
          routes: [
            GoRoute(
                path: 'company/:id',
                redirect: (context, state) {
                  if (widget.userDao.isRecruiter) {
                    return '/recruiter/${RecruiterTab.explore.value}';
                  }
                  return null;
                },
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  final company = companies.firstWhere(
                    (item) => item.id == id,
                    orElse: () => companies.first,
                  );
                  return _fadeSlidePage(
                    pageKey: state.pageKey,
                    child: CompanyPage(
                      company: company,
                      applicationManager: _applicationManager,
                    ),
                  );
                }),
          ]),
    ],
    errorPageBuilder: (context, state) {
      return MaterialPage(
        key: state.pageKey,
        child: Scaffold(
          body: Center(
            child: Text(
              state.error.toString(),
            ),
          ),
        ),
      );
    },
  );

  String? _employeeRouteRedirect(GoRouterState state) {
    if (!widget.userDao.isRecruiter) return null;

    final tab = int.tryParse(state.pathParameters['tab'] ?? '');
    if (tab == null) return '/recruiter/${RecruiterTab.explore.value}';
    if (tab == HeadHunterTab.account.index || tab > HeadHunterTab.maxIndex) {
      return '/recruiter/${RecruiterTab.account.value}';
    }
    if (tab == HeadHunterTab.chat.index) {
      return '/recruiter/${RecruiterTab.chat.value}';
    }
    return '/recruiter/${RecruiterTab.explore.value}';
  }

  String? _appRedirect(BuildContext context, GoRouterState state) {
    final loggedIn = widget.userDao.isLoggedIn();
    final isOnLoginPage = state.matchedLocation == '/login';

    if (!loggedIn) {
      return '/login';
    }

    // Wait until role is loaded — avoids sending everyone to employee UI.
    if (!widget.userDao.isProfileLoaded) {
      return null;
    }

    final role = widget.userDao.role();
    if (role == null) {
      return '/login';
    }

    final isRecruiter = widget.userDao.isRecruiter;

    if (isOnLoginPage) {
      return isRecruiter
          ? '/recruiter/${RecruiterTab.explore.value}'
          : '/${HeadHunterTab.home.value}';
    }

    if (isRecruiter) {
      if (state.matchedLocation.contains('company')) {
        return '/recruiter/${RecruiterTab.explore.value}';
      }
      if (!state.matchedLocation.startsWith('/recruiter')) {
        return '/recruiter/${RecruiterTab.explore.value}';
      }
      final recruiterTab =
          int.tryParse(state.pathParameters['tab'] ?? '') ?? 0;
      if (recruiterTab > RecruiterTab.maxIndex) {
        return '/recruiter/${RecruiterTab.explore.value}';
      }
    } else if (state.matchedLocation.startsWith('/recruiter')) {
      return '/${HeadHunterTab.home.value}';
    }

    return null;
  }

  void changeThemeMode(bool useLightMode) {
    setState(() {
      themeMode = useLightMode
          ? ThemeMode.light //
          : ThemeMode.dark;
    });
  }

  void changeColor(int value) {
    setState(() {
      colorSelected = ColorSelection.values[value];
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      scrollBehavior: CustomScrollBehavior(),
      themeMode: themeMode,
      theme: ThemeData(
        colorSchemeSeed: colorSelected.color,
        useMaterial3: true,
        brightness: Brightness.light,
        splashFactory: InkSparkle.splashFactory,
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return Colors.white.withOpacity(0.22);
              }
              if (states.contains(MaterialState.hovered)) {
                return Colors.white.withOpacity(0.10);
              }
              return null;
            }),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return Colors.white.withOpacity(0.18);
              }
              if (states.contains(MaterialState.hovered)) {
                return Colors.white.withOpacity(0.08);
              }
              return null;
            }),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.12);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.06);
              }
              return null;
            }),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.14);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.08);
              }
              return null;
            }),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.14);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.08);
              }
              return null;
            }),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: colorSelected.color,
        useMaterial3: true,
        brightness: Brightness.dark,
        splashFactory: InkSparkle.splashFactory,
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return Colors.white.withOpacity(0.18);
              }
              if (states.contains(MaterialState.hovered)) {
                return Colors.white.withOpacity(0.08);
              }
              return null;
            }),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return Colors.white.withOpacity(0.16);
              }
              if (states.contains(MaterialState.hovered)) {
                return Colors.white.withOpacity(0.06);
              }
              return null;
            }),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.18);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.10);
              }
              return null;
            }),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.16);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.10);
              }
              return null;
            }),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.pressed)) {
                return colorSelected.color.withOpacity(0.18);
              }
              if (states.contains(MaterialState.hovered)) {
                return colorSelected.color.withOpacity(0.10);
              }
              return null;
            }),
          ),
        ),
      ),
    );
  }
}
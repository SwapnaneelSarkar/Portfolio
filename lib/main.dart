import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:portfolio/core/platform/reduced_motion.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/presentation/blocs/theme/theme_cubit.dart';
import 'package:portfolio/presentation/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter draws to a canvas and only describes the page to screen readers
  // after they find a hidden "enable accessibility" button. Describe it from
  // the start instead.
  SemanticsBinding.instance.ensureSemantics();
  setUrlStrategy(PathUrlStrategy());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) {
          return MaterialApp.router(
            title: 'Swapnaneel Sarkar — Technical Product Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            themeAnimationDuration: const Duration(milliseconds: 180),
            routerConfig: AppRouter.router,
            builder: (context, child) => ValueListenableBuilder(
              valueListenable: systemReducedMotion,
              child: child,
              builder: (context, reduce, child) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    disableAnimations: media.disableAnimations || reduce,
                  ),
                  child: child!,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

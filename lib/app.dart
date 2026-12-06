import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:restaurant_app/config/l10n/generated/app_localizations.dart';

import 'config/routes/app_router.dart';
import 'config/themes/app_theme.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/cubits/auth_cubit.dart';
import 'features/customer/cart/presentation/cubits/cart_cubit.dart';
import 'features/customer/loyalty/presentation/cubits/loyalty_cubit.dart';
import 'features/customer/notifications/presentation/cubits/notifications_cubit.dart';
import 'features/customer/payment/presentation/cubits/wallet_cubit.dart';
import 'features/customer/reviews/presentation/cubits/reviews_cubit.dart';
import 'features/restaurant/promotions/presentation/cubits/promotions_cubit.dart';
import 'shared/cubits/locale_cubit.dart';
import 'shared/cubits/theme_cubit.dart';

/// التطبيق الرئيسي
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthCubit _authCubit;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authCubit = getIt<AuthCubit>()..checkAuthStatus();
    _appRouter = AppRouter(authCubit: _authCubit);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<LocaleCubit>(create: (_) => getIt<LocaleCubit>()),
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
        BlocProvider<CartCubit>(create: (_) => getIt<CartCubit>()),
        BlocProvider<WalletCubit>(create: (_) => getIt<WalletCubit>()),
        BlocProvider<LoyaltyCubit>(create: (_) => getIt<LoyaltyCubit>()),
        BlocProvider<NotificationsCubit>(create: (_) => getIt<NotificationsCubit>()),
        BlocProvider<PromotionsCubit>(create: (_) => getIt<PromotionsCubit>()),
        BlocProvider<ReviewsCubit>(create: (_) => getIt<ReviewsCubit>()),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, localeState) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp.router(
                title: 'Restaurant App',
                debugShowCheckedModeBanner: false,

                // ─── Theme ───
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState.themeMode,

                // ─── Localization ───
                locale: localeState.locale,
                supportedLocales: const [
                  Locale('ar'),
                  Locale('en'),
                ],
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],

                // ─── Router ───
                routerConfig: _appRouter.router,
              );
            },
          );
        },
      ),
    );
  }
}

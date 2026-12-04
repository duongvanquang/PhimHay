import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'blocs/admin/admin_access_cubit.dart';
import 'blocs/auth/auth_cubit.dart';
import 'blocs/avatar/avatar_cubit.dart';
import 'blocs/my_list/my_list_cubit.dart';
import 'blocs/notifications/notification_inbox_cubit.dart';
import 'blocs/notifications/notification_settings_cubit.dart';
import 'blocs/premium/premium_cubit.dart';
import 'blocs/user_ratings/user_ratings_cubit.dart';
import 'common/app_colors.dart';
import 'common/app_strings.dart';
import 'common/app_text_styles.dart';
import 'pages/auth_gate.dart';
import 'repositories/movie_repository.dart';
import 'common/app_config.dart';
import 'services/account_deletion_service.dart';
import 'services/ad_service.dart';
import 'services/admin_repository.dart';
import 'services/auth_service.dart';
import 'services/avatar_storage.dart';
import 'services/bank_order_service.dart';
import 'services/content_watcher.dart';
import 'services/my_list_repository.dart';
import 'services/firebase_notification_service.dart';
import 'services/notification_coordinator.dart';
import 'services/notification_service.dart';
import 'services/premium_repository.dart';
import 'services/premium_store.dart';
import 'repositories/film_catalog.dart';
import 'repositories/movie_source_repository.dart';

/// Gốc của app: cung cấp repository và các Cubit dùng chung cho mọi trang.
/// Test có thể truyền bản giả cho repository, đăng nhập, quảng cáo, cửa hàng.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.filmCatalog,
    this.movieRepository,
    this.authService,
    this.adService,
    this.premiumStore,
    this.premiumRepository,
    this.bankOrderService,
    this.adminRepository,
    this.notificationService,
    this.myListRepository,
  });

  /// Các phim xem miễn phí (đọc từ assets lúc mở app).
  final FilmCatalog filmCatalog;

  final MovieRepository? movieRepository;
  final AuthService? authService;
  final AdService? adService;
  final PremiumStore? premiumStore;
  final PremiumRepository? premiumRepository;
  final BankOrderService? bankOrderService;
  final AdminRepository? adminRepository;

  /// Thông báo (nhắc hẹn giờ + tin đẩy). Mặc định: dịch vụ thật.
  final NotificationService? notificationService;

  /// "Danh sách của tôi" theo tài khoản. Mặc định: Firestore.
  final MyListRepository? myListRepository;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: AppColors.scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTextStyles.fontFamily,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FilmCatalog>.value(value: filmCatalog),
        RepositoryProvider<MovieRepository>(
          create: (_) => movieRepository ?? MovieRepository(),
        ),
        RepositoryProvider<MovieSourceRepository>(
          create: (_) => MovieSourceRepository(),
        ),
        RepositoryProvider<AuthService>(
          create: (_) => authService ?? AuthService.instance,
        ),
        RepositoryProvider<AdService>(create: (_) => adService ?? AdService()),
        RepositoryProvider<BankOrderService>(
          create: (_) =>
              bankOrderService ??
              (AppConfig.bankAuto
                  ? FirebaseBankOrderService()
                  : FirestoreBankOrderService()),
        ),
        RepositoryProvider<AdminRepository>(
          create: (_) => adminRepository ?? FirestoreAdminRepository(),
        ),
        RepositoryProvider<NotificationService>(
          create: (ctx) =>
              notificationService ??
              FirebaseNotificationService(
                firebaseReady: ctx.read<AuthService>().isReady,
              ),
        ),
        RepositoryProvider<AvatarStorage>(create: (_) => AvatarStorage()),
        RepositoryProvider<MyListRepository>(
          create: (_) => myListRepository ?? FirestoreMyListRepository(),
        ),
        RepositoryProvider<AccountDeletionService>(
          create: (ctx) => AccountDeletionService(
            remover: ctx.read<AuthService>(),
            myList: ctx.read<MyListRepository>(),
            avatars: ctx.read<AvatarStorage>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (ctx) => AuthCubit(ctx.read<AuthService>())),
          BlocProvider(
            create: (ctx) => AvatarCubit(
              ctx.read<AvatarStorage>(),
              ImagePicker(),
              ctx.read<AuthCubit>(),
            ),
          ),
          BlocProvider(
            create: (ctx) {
              final auth = ctx.read<AuthCubit>();
              return MyListCubit(
                repository: ctx.read<MyListRepository>(),
                userIds: auth.stream.map((s) => s.user?.uid).distinct(),
                initialUserId: auth.state.user?.uid,
              );
            },
          ),
          BlocProvider(create: (_) => UserRatingsCubit()),
          BlocProvider(create: (_) => NotificationInboxCubit()),
          BlocProvider(
            create: (ctx) =>
                NotificationSettingsCubit(ctx.read<NotificationService>()),
          ),
          BlocProvider(
            create: (ctx) {
              final auth = ctx.read<AuthCubit>();
              return AdminAccessCubit(
                ctx.read<AdminRepository>(),
                userIds: auth.stream.map((s) => s.user?.uid).distinct(),
                initialUserId: auth.state.user?.uid,
              );
            },
          ),
          // Tạo ngay lúc mở app để không lỡ giao dịch cửa hàng gửi lại.
          BlocProvider(
            lazy: false,
            create: (ctx) {
              final auth = ctx.read<AuthCubit>();
              return PremiumCubit(
                store: premiumStore ?? InAppPurchaseStore(),
                repository: premiumRepository ?? FirestorePremiumRepository(),
                userIds: auth.stream.map((s) => s.user?.uid).distinct(),
                initialUserId: auth.state.user?.uid,
              )..init();
            },
          ),
        ],
        // Nối thông báo với chuông / cài đặt; trang chủ bắt đầu chạy nó.
        child: MultiRepositoryProvider(
          providers: [
            // Tạo ngay lúc mở app (trước trang đăng nhập) để không lỡ lần bấm
            // thông báo nào.
            RepositoryProvider<NotificationCoordinator>(
              lazy: false,
              create: (ctx) {
                final myList = ctx.read<MyListCubit>();
                return NotificationCoordinator(
                  service: ctx.read<NotificationService>(),
                  inbox: ctx.read<NotificationInboxCubit>(),
                  settings: ctx.read<NotificationSettingsCubit>(),
                  savedLists: myList.stream,
                  initialSaved: myList.state,
                );
              },
              dispose: (c) => c.dispose(),
            ),
            // Dữ liệu có phim mới → tự ghi vào chuông.
            RepositoryProvider<ContentWatcher>(
              create: (ctx) => ContentWatcher(
                inbox: ctx.read<NotificationInboxCubit>(),
                settings: ctx.read<NotificationSettingsCubit>(),
              ),
            ),
          ],
          child: MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,
            darkTheme: theme,
            theme: theme,
            home: const AuthGate(),
          ),
        ),
      ),
    );
  }
}

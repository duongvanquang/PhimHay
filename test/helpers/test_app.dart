import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_2026/blocs/admin/admin_access_cubit.dart';
import 'package:flutter_2026/blocs/auth/auth_cubit.dart';
import 'package:flutter_2026/blocs/avatar/avatar_cubit.dart';
import 'package:flutter_2026/blocs/my_list/my_list_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_settings_cubit.dart';
import 'package:flutter_2026/blocs/premium/premium_cubit.dart';
import 'package:flutter_2026/blocs/user_ratings/user_ratings_cubit.dart';
import 'package:flutter_2026/common/app_assets.dart';
import 'package:flutter_2026/repositories/film_catalog.dart';
import 'package:flutter_2026/repositories/movie_repository.dart';
import 'package:flutter_2026/services/auth_service.dart';
import 'package:flutter_2026/services/ad_service.dart';
import 'package:flutter_2026/services/admin_repository.dart';
import 'package:flutter_2026/services/avatar_storage.dart';
import 'package:flutter_2026/services/internet_archive_api.dart';
import 'package:flutter_2026/services/wikimedia_commons_api.dart';
import 'package:flutter_2026/services/bank_order_service.dart';
import 'package:flutter_2026/services/content_watcher.dart';
import 'package:flutter_2026/services/notification_coordinator.dart';
import 'package:flutter_2026/services/notification_service.dart';
import 'package:flutter_2026/services/premium_store.dart';
import 'package:flutter_2026/services/tmdb_api.dart';

import 'package:flutter_2026/services/account_deletion_service.dart';
import 'package:flutter_2026/services/account_remover.dart';

import '../fakes/fake_account_remover.dart';
import '../fakes/fake_admin_repository.dart';
import '../fakes/fake_bank_order_service.dart';
import '../fakes/fake_my_list_repository.dart';
import '../fakes/fake_notification_service.dart';
import '../fakes/fake_premium_repository.dart';
import '../fakes/fake_premium_store.dart';
import '../fakes/fake_tmdb_client.dart';

import 'package:flutter_2026/repositories/movie_source_repository.dart';

/// Wikimedia Commons giả: Wikidata không có phim nào (không gọi mạng).
WikimediaCommonsApi offlineCommons() => WikimediaCommonsApi(
  client: MockClient(
    (_) async => http.Response('{"query":{"search":[]}}', 200),
  ),
);

/// Nguồn phim không gọi mạng: Commons / Internet Archive giả luôn trả "không có".
MovieSourceRepository offlineMovieSource() => MovieSourceRepository(
  commons: offlineCommons(),
  archive: InternetArchiveApi(
    client: MockClient(
      (_) async => http.Response('{"response":{"docs":[]}}', 200),
    ),
  ),
);

/// Danh sách phim thật của app (đọc thẳng file JSON trong assets/data).
final FilmCatalog testCatalog = FilmCatalog.fromJson(
  vietFilms: File(AppAssets.vietFilms).readAsStringSync(),
  freeClassics: File(AppAssets.freeClassics).readAsStringSync(),
  aiFilms: File(AppAssets.aiFilms).readAsStringSync(),
  cultivationSeries: File(AppAssets.cultivationSeries).readAsStringSync(),
);

/// Tài khoản đăng nhập giả trong [testApp].
const String testUserId = 'test-user';

/// Repository dùng API giả (không cần mạng, không cần khóa thật).
MovieRepository fakeRepository({int statusCode = 200, http.Client? client}) =>
    MovieRepository(
      api: TmdbApi(
        client: client ?? FakeTmdbClient.create(statusCode: statusCode),
        apiKey: 'test-key',
      ),
    );

/// Bọc [home] bằng đủ repository + Cubit dùng chung giống app thật.
/// Quảng cáo luôn tắt; cửa hàng / Firestore là bản giả; đang đăng nhập bằng
/// tài khoản [testUserId] (để mua được gói gỡ quảng cáo).
Widget testApp(
  Widget home, {
  MovieRepository? repository,
  PremiumStore? premiumStore,
  FakePremiumRepository? premiumRepository,
  BankOrderService? bankOrderService,
  AdminRepository? adminRepository,
  MovieSourceRepository? movieSource,
  NotificationService? notificationService,
  FakeMyListRepository? myListRepository,
  AccountRemover? accountRemover,
}) {
  final myList = myListRepository ?? FakeMyListRepository();
  final avatars = AvatarStorage(baseDirectory: Directory.systemTemp.createTemp);
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<FilmCatalog>.value(value: testCatalog),
      RepositoryProvider<MovieRepository>.value(
        value: repository ?? fakeRepository(),
      ),
      RepositoryProvider<AuthService>.value(value: AuthService.instance),
      RepositoryProvider<MovieSourceRepository>.value(
        value: movieSource ?? offlineMovieSource(),
      ),
      RepositoryProvider<AdService>.value(value: const AdService.disabled()),
      RepositoryProvider<BankOrderService>.value(
        value: bankOrderService ?? FakeBankOrderService(),
      ),
      RepositoryProvider<AdminRepository>.value(
        value: adminRepository ?? FakeAdminRepository(),
      ),
      RepositoryProvider<NotificationService>.value(
        value: notificationService ?? FakeNotificationService(),
      ),
      RepositoryProvider<AccountDeletionService>.value(
        value: AccountDeletionService(
          remover: accountRemover ?? FakeAccountRemover(uid: testUserId),
          myList: myList,
          avatars: avatars,
        ),
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(AuthService.instance)),
        BlocProvider(
          create: (ctx) =>
              AvatarCubit(avatars, ImagePicker(), ctx.read<AuthCubit>()),
        ),
        BlocProvider(
          create: (_) => MyListCubit(
            repository: myList,
            userIds: const Stream.empty(),
            initialUserId: testUserId,
          ),
        ),
        BlocProvider(create: (_) => UserRatingsCubit()),
        BlocProvider(create: (_) => NotificationInboxCubit()),
        BlocProvider(
          create: (ctx) =>
              NotificationSettingsCubit(ctx.read<NotificationService>()),
        ),
        BlocProvider(
          create: (ctx) => AdminAccessCubit(
            ctx.read<AdminRepository>(),
            userIds: const Stream.empty(),
            initialUserId: testUserId,
          ),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => PremiumCubit(
            store: premiumStore ?? FakePremiumStore(),
            repository: premiumRepository ?? FakePremiumRepository(),
            userIds: const Stream.empty(),
            initialUserId: testUserId,
          )..init(),
        ),
      ],
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<NotificationCoordinator>(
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
          RepositoryProvider<ContentWatcher>(
            create: (ctx) => ContentWatcher(
              inbox: ctx.read<NotificationInboxCubit>(),
              settings: ctx.read<NotificationSettingsCubit>(),
            ),
          ),
        ],
        child: MaterialApp(home: home),
      ),
    ),
  );
}

/// Màn hình cỡ iPhone 17 Pro Max.
void useIphoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1320, 2868);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

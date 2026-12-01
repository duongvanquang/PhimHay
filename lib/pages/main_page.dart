import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/coming_soon/coming_soon_cubit.dart';
import '../blocs/coming_soon/coming_soon_state.dart';
import '../blocs/free_movies/free_movies_cubit.dart';
import '../blocs/home/home_cubit.dart';
import '../blocs/home/home_state.dart';
import '../blocs/my_list/my_list_cubit.dart';
import '../blocs/notifications/notification_settings_cubit.dart';
import '../blocs/search/search_bloc.dart';
import '../common/app_colors.dart';
import '../common/app_config.dart';
import '../common/app_sizes.dart';
import '../common/app_strings.dart';
import '../common/app_viet_films.dart';
import '../models/main_tab.dart';
import '../models/movie.dart';
import '../models/notification_settings.dart';
import '../repositories/movie_repository.dart';
import '../services/content_watcher.dart';
import '../services/notification_coordinator.dart';
import '../services/notification_service.dart';
import '../widgets/ad_banner.dart';
import 'coming_soon_page.dart';
import 'home_page.dart';
import 'movie_detail_page.dart';
import 'my_list_page.dart';
import 'search_page.dart';

/// Khung chính của app: 4 tab, thanh tab dưới, banner quảng cáo phía trên thanh tab.
/// Tạo Cubit/Bloc của các tab một lần ở đây, để chuyển tab không phải tải lại.
/// Muốn thêm tab: thêm 1 trang vào [_pages] và 1 nút vào [_destinations].
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _tabIndex = MainTab.home.index;

  late final List<Widget> _pages = [
    HomePage(onSearch: () => _selectTab(MainTab.search.index)),
    const SearchPage(),
    const ComingSoonPage(),
    const MyListPage(),
  ];

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home, color: AppColors.primary),
      label: AppStrings.tabHome,
    ),
    NavigationDestination(
      icon: Icon(Icons.search),
      selectedIcon: Icon(Icons.search, color: AppColors.primary),
      label: AppStrings.tabSearch,
    ),
    NavigationDestination(
      icon: Icon(Icons.video_library_outlined),
      selectedIcon: Icon(Icons.video_library, color: AppColors.primary),
      label: AppStrings.tabComingSoon,
    ),
    NavigationDestination(
      icon: Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark, color: AppColors.primary),
      label: AppStrings.myList,
    ),
  ];

  void _selectTab(int index) => setState(() => _tabIndex = index);

  late final NotificationCoordinator _notifications = context
      .read<NotificationCoordinator>();

  /// Danh sách đã lưu lần trước (để biết phim nào vừa lưu / bỏ lưu).
  late List<Movie> _savedBefore;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => unawaited(_notifications.refresh()),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // tạo để nghe app quay lại
    _savedBefore = context.read<MyListCubit>().state;
    // Lần đầu vào trang chủ: hỏi quyền thông báo (một lần), rồi bắt đầu.
    unawaited(_notificationsReady);
    _notifications.attachOpener(_openFromNotification);
  }

  /// Xong khi đã hỏi quyền + đọc cài đặt: so dữ liệu mới SAU mốc này, để lần
  /// tải đầu không "ghi nhớ mà không báo".
  late final Future<void> _notificationsReady = _startNotifications();

  Future<void> _startNotifications() async {
    final watcher = context.read<ContentWatcher>();
    final settings = context.read<NotificationSettingsCubit>();
    // Chuông + mở phim từ thông báo chạy NGAY, không chờ hộp hỏi quyền / mạng.
    await _notifications.start();
    try {
      await settings.init();
    } on Object catch (e) {
      debugPrint('Không khởi tạo được cài đặt thông báo: $e');
    }
    await _notifications.refresh(); // nhắc tới giờ (cần cài đặt đã đọc)
    await watcher.check(WatchedSource.freeClassics, [
      for (final id in AppConfig.freeClassicIds)
        WatchedItem(id: 'movie-$id', movieId: id),
    ]);
    await watcher.check(WatchedSource.vietFilms, [
      for (final f in AppVietFilms.films)
        WatchedItem(id: f.youtubeId, title: f.title, movieId: f.tmdbId),
    ]);
  }

  void _watch(WatchedSource source, List<Movie> movies) {
    final watcher = context.read<ContentWatcher>();
    unawaited(
      _notificationsReady.then(
        (_) => watcher.check(source, [
          for (final m in movies)
            WatchedItem(
              id: m.key,
              title: m.title,
              movieId: m.id,
              mediaType: m.mediaType,
            ),
        ]),
      ),
    );
  }

  /// Mở phim SAU khung hình hiện tại: có thể được gọi ngay lúc trang đang dựng
  /// (vd: vừa đăng nhập lại, có thông báo đang chờ mở).
  void _openFromNotification(NotificationTarget target) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _openNow(target));
    WidgetsBinding.instance.scheduleFrame();
  }

  void _openNow(NotificationTarget target) {
    if (!mounted) return;
    MovieDetailPage.open(
      context,
      Movie(
        id: target.movieId,
        title: '',
        description: '',
        rating: 0,
        mediaType: target.mediaType,
      ),
      'notif-open-${target.mediaType.path}-${target.movieId}',
    );
  }

  @override
  void dispose() {
    _notifications.detachOpener();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<MovieRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeCubit(repository)..load()),
        BlocProvider(create: (_) => SearchBloc(repository)),
        BlocProvider(create: (_) => ComingSoonCubit(repository)..load()),
        BlocProvider(create: (_) => FreeMoviesCubit(repository)..load()),
      ],
      child: MultiBlocListener(
        listeners: [
          // Lưu / bỏ lưu phim → hẹn / hủy nhắc ngày ra mắt.
          BlocListener<MyListCubit, List<Movie>>(
            listener: (context, saved) {
              unawaited(_notifications.onMyListChanged(_savedBefore, saved));
              _savedBefore = saved;
            },
          ),
          // Bật / tắt nhắc → hẹn lại / hủy đúng các nhắc.
          BlocListener<NotificationSettingsCubit, NotificationSettings>(
            listenWhen: (a, b) => a.savedReminders != b.savedReminders,
            listener: (context, s) => unawaited(
              _notifications.remindersChanged(
                on: s.savedReminders,
                saved: context.read<MyListCubit>().state,
              ),
            ),
          ),
          // Dữ liệu có phim mới → ghi vào chuông.
          BlocListener<HomeCubit, HomeState>(
            listenWhen: (a, b) =>
                b.status.isSuccess && a.homeData != b.homeData,
            listener: (context, state) {
              final nowPlaying = state.homeData?.categories
                  .where((c) => c.title == AppStrings.rowNowPlaying)
                  .firstOrNull;
              if (nowPlaying != null) {
                _watch(WatchedSource.nowPlaying, nowPlaying.movies);
              }
            },
          ),
          BlocListener<ComingSoonCubit, ComingSoonState>(
            listenWhen: (a, b) => b.status.isSuccess && a.movies != b.movies,
            listener: (context, state) =>
                _watch(WatchedSource.comingSoon, state.movies),
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(index: _tabIndex, children: _pages),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AdBanner(),
              NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: _selectTab,
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.navIndicator,
                height: AppSizes.navBarHeight,
                destinations: _destinations,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

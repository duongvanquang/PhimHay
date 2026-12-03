import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_2026/app.dart';
import 'package:flutter_2026/services/notification_service.dart';
import 'package:flutter_2026/blocs/my_list/my_list_cubit.dart';
import 'package:flutter_2026/pages/home_page.dart';
import 'package:flutter_2026/blocs/home/home_cubit.dart';
import 'package:flutter_2026/blocs/notifications/notification_inbox_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/pages/free_movies_page.dart';
import 'package:flutter_2026/pages/main_page.dart';
import 'package:flutter_2026/pages/movie_detail_page.dart';
import 'package:flutter_2026/pages/register_page.dart';
import 'package:flutter_2026/services/ad_service.dart';
import 'package:flutter_2026/services/my_list_repository.dart';
import 'package:flutter_2026/widgets/movie_poster.dart';
import 'package:flutter_2026/widgets/skeletons/home_skeleton.dart';
import 'package:flutter_2026/widgets/sliver_movie_grid.dart';

import 'fakes/fake_admin_repository.dart';
import 'fakes/fake_bank_order_service.dart';
import 'fakes/fake_my_list_repository.dart';
import 'fakes/fake_notification_service.dart';
import 'fakes/fake_premium_repository.dart';
import 'fakes/fake_premium_store.dart';
import 'fakes/fake_tmdb_client.dart';
import 'helpers/test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Đăng nhập', () {
    testWidgets('Chưa đăng nhập thì mở trang Đăng nhập', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        MyApp(
          filmCatalog: testCatalog,
          movieRepository: fakeRepository(),
          adService: const AdService.disabled(),
          premiumStore: FakePremiumStore(),
          premiumRepository: FakePremiumRepository(),
          bankOrderService: FakeBankOrderService(),
          adminRepository: FakeAdminRepository(),
          notificationService: FakeNotificationService(),
        ),
      );
      await tester.pump();

      expect(find.text(AppStrings.loginSubtitle), findsOneWidget);
      expect(find.text(AppStrings.continueWithGoogle), findsOneWidget);
    });

    testWidgets('Bấm Đăng nhập khi để trống thì báo lỗi', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        MyApp(
          filmCatalog: testCatalog,
          movieRepository: fakeRepository(),
          adService: const AdService.disabled(),
          premiumStore: FakePremiumStore(),
          premiumRepository: FakePremiumRepository(),
          bankOrderService: FakeBankOrderService(),
          adminRepository: FakeAdminRepository(),
          notificationService: FakeNotificationService(),
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, AppStrings.login));
      await tester.pump();

      expect(find.text(AppStrings.emailRequired), findsOneWidget);
      expect(find.text(AppStrings.passwordRequired), findsOneWidget);
    });

    testWidgets('Đăng ký: mật khẩu nhập lại không khớp', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(
        MyApp(
          filmCatalog: testCatalog,
          movieRepository: fakeRepository(),
          adService: const AdService.disabled(),
          premiumStore: FakePremiumStore(),
          premiumRepository: FakePremiumRepository(),
          bankOrderService: FakeBankOrderService(),
          adminRepository: FakeAdminRepository(),
          notificationService: FakeNotificationService(),
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(TextButton, AppStrings.register));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterPage), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Quang');
      await tester.enterText(fields.at(1), 'test@example.com');
      await tester.enterText(fields.at(2), '123456');
      await tester.enterText(fields.at(3), '654321');
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.register));
      await tester.pump();

      expect(find.text(AppStrings.passwordMismatch), findsOneWidget);
    });
  });

  group('Trang chủ (dữ liệu từ API)', () {
    Widget app({int statusCode = 200}) => testApp(
      const MainPage(),
      repository: fakeRepository(statusCode: statusCode),
    );

    /// Cuộn trang chủ tới hàng phim có tiêu đề [title] (hàng nằm dưới màn hình
    /// thì chưa được dựng).
    Future<void> expectRow(WidgetTester tester, String title) async {
      await tester.scrollUntilVisible(
        find.text(title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(title), findsOneWidget);
    }

    testWidgets('Tải xong thì hiện banner và các hàng phim', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      expect(find.byType(HomeSkeleton), findsOneWidget); // shimmer khi đang tải

      await tester.pumpAndSettle();
      expect(find.text(AppStrings.featuredLabel), findsOneWidget);
      expect(find.text(FakeTmdbClient.featuredTitle), findsOneWidget);
      // Hàng phim kinh điển xem miễn phí ngay trong app, rồi các hàng TMDB.
      await expectRow(tester, AppStrings.rowFreeClassics);
      await expectRow(tester, AppStrings.rowTetFilms);
      await expectRow(tester, AppStrings.rowCultivationSeries);
      await expectRow(tester, AppStrings.rowAiFilms);
      // Hàng phim robot đã bỏ (người dùng không cần nữa).
      expect(
        find.text('Phim robot xem miễn phí', skipOffstage: false),
        findsNothing,
      );
      await expectRow(tester, AppStrings.rowTrending);
    });

    testWidgets('Hàng phim miễn phí: bấm Xem tất cả mở trang lưới', (
      tester,
    ) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text(AppStrings.seeAll),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(AppStrings.seeAll));
      await tester.pumpAndSettle();
      expect(find.byType(FreeMoviesPage), findsOneWidget);
    });

    testWidgets('Lưu phim sắp chiếu → hẹn nhắc ngày ra mắt', (tester) async {
      useIphoneSize(tester);
      final notif = FakeNotificationService();
      await tester.pumpWidget(
        testApp(
          const MainPage(),
          repository: fakeRepository(),
          notificationService: notif,
        ),
      );
      await tester.pumpAndSettle();

      final soon = Movie(
        id: 99,
        title: 'Sắp chiếu',
        description: '',
        rating: 0,
        releaseDate: DateTime.now().add(const Duration(days: 30)),
      );
      tester.element(find.byType(MainPage)).read<MyListCubit>().toggle(soon);
      await tester.pumpAndSettle();
      expect(notif.scheduled.single.movieId, 99);
    });

    testWidgets('Bấm thông báo → mở trang chi tiết phim', (tester) async {
      useIphoneSize(tester);
      final notif = FakeNotificationService();
      await tester.pumpWidget(
        testApp(
          const MainPage(),
          repository: fakeRepository(),
          notificationService: notif,
        ),
      );
      await tester.pumpAndSettle();

      notif.emitOpened(const NotificationTarget(movieId: 1));
      await tester.pumpAndSettle();
      expect(find.byType(MovieDetailPage), findsOneWidget);
    });

    testWidgets('Dữ liệu có phim mới đang chiếu → tự ghi vào chuông', (
      tester,
    ) async {
      // Máy từng thấy danh sách khác → lần này phim của API giả đều là phim mới.
      SharedPreferences.setMockInitialValues({
        'watch_nowPlaying': ['movie-999'],
      });
      useIphoneSize(tester);
      // Người dùng trả lời hộp hỏi quyền SAU khi dữ liệu đã về: vẫn phải báo.
      final notif = FakeNotificationService()..holdPermission = Completer();
      await tester.pumpWidget(
        testApp(
          const MainPage(),
          repository: fakeRepository(),
          notificationService: notif,
        ),
      );
      await tester.pumpAndSettle();
      notif.holdPermission!.complete();
      await tester.pumpAndSettle();

      final inbox = tester
          .element(find.byType(MainPage))
          .read<NotificationInboxCubit>();
      final nowPlaying = tester
          .element(find.byType(HomePage))
          .read<HomeCubit>()
          .state
          .homeData!
          .categories
          .firstWhere((c) => c.title == AppStrings.rowNowPlaying)
          .movies;
      expect(
        inbox.state.map((n) => n.title),
        contains(AppStrings.watchNowPlayingTitle(nowPlaying.length)),
      );
      expect(inbox.state.single.movieId, nowPlaying.first.id);
      // Các nguồn lần đầu thấy: chỉ ghi nhớ, không báo.
      expect(inbox.state, hasLength(1));
      expect(find.text('1'), findsWidgets); // chấm đỏ trên chuông
    });

    testWidgets(
      'Đăng xuất, bấm thông báo, đăng nhập lại → mở phim, không lỗi',
      (tester) async {
        useIphoneSize(tester);
        final notif = FakeNotificationService();
        final signedIn = ValueNotifier(true);
        await tester.pumpWidget(
          testApp(
            ValueListenableBuilder<bool>(
              valueListenable: signedIn,
              builder: (_, on, _) =>
                  on ? const MainPage() : const Scaffold(body: Text('login')),
            ),
            repository: fakeRepository(),
            notificationService: notif,
          ),
        );
        await tester.pumpAndSettle();

        signedIn.value = false; // đăng xuất: gỡ trang chủ
        await tester.pumpAndSettle();
        notif.emitOpened(const NotificationTarget(movieId: 1));
        await tester.pumpAndSettle();

        signedIn.value = true; // đăng nhập lại
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(MovieDetailPage), findsOneWidget);
      },
    );

    testWidgets('API lỗi thì hiện thông báo và nút Thử lại', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app(statusCode: 401));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.invalidApiKey), findsOneWidget);
      expect(find.text(AppStrings.retry), findsOneWidget);
    });

    testWidgets('Bấm Thông tin mở chi tiết, có thời lượng và thể loại', (
      tester,
    ) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.info));
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailPage), findsOneWidget);
      expect(find.text(FakeTmdbClient.featuredOverview), findsOneWidget);
      expect(find.text(AppStrings.duration(2, 8)), findsOneWidget);
      expect(find.text(AppStrings.genreLine('Hành động')), findsOneWidget);

      await tester.tap(find.text(AppStrings.myList).last);
      await tester.pump();
      expect(find.text(AppStrings.addedToList), findsWidgets);
    });

    testWidgets('Lưu phim không được (máy chủ chặn) → báo lỗi, nút về như cũ', (
      tester,
    ) async {
      useIphoneSize(tester);
      final lists = FakeMyListRepository()
        ..failNext = const MyListSaveException('permission-denied');
      await tester.pumpWidget(
        testApp(
          const MainPage(),
          repository: fakeRepository(),
          myListRepository: lists,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.info));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.myList).last);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.myListSaveFailed), findsOneWidget);
      expect(find.text(AppStrings.addedToList), findsNothing);
      expect(lists.keysOf(testUserId), isEmpty);
    });

    testWidgets('Tắt app mở lại: Danh sách của tôi vẫn còn phim đã lưu', (
      tester,
    ) async {
      useIphoneSize(tester);
      final lists = FakeMyListRepository();
      Widget open(Key key) => KeyedSubtree(
        key: key,
        child: testApp(
          const MainPage(),
          repository: fakeRepository(),
          myListRepository: lists,
        ),
      );

      await tester.pumpWidget(open(const ValueKey('lần 1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.info));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.myList).last);
      await tester.pumpAndSettle();

      // Mở lại app (mọi Cubit tạo mới, chỉ còn dữ liệu trên máy chủ).
      await tester.pumpWidget(open(const ValueKey('lần 2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.bookmark_border).last);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.myListEmpty), findsNothing);
      expect(
        tester
            .element(find.byType(MainPage))
            .read<MyListCubit>()
            .state
            .map((m) => m.title),
        [FakeTmdbClient.featuredTitle],
      );
    });

    testWidgets('Chip Phim bộ tải các hàng phim bộ', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tvSeries));
      await tester.pumpAndSettle();
      await expectRow(tester, AppStrings.rowTvTrending);

      // Cuộn lên lại thanh chip, bấm lại thì bỏ lọc.
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, 5000),
        5000,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.tvSeries));
      await tester.pumpAndSettle();
      await expectRow(tester, AppStrings.rowTrending);
    });

    testWidgets('Chip Thể loại: chọn thể loại rồi hiện lưới phim', (
      tester,
    ) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.genre));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.chooseGenre), findsOneWidget);

      await tester.tap(find.text('Hài'));
      await tester.pumpAndSettle();
      expect(find.text('Hài'), findsOneWidget); // chip đổi tên thành thể loại
      expect(find.byType(SliverMovieGrid), findsOneWidget);
    });

    testWidgets('Tab Tìm kiếm gọi API khi gõ tên phim', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tabSearch));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.searchStart), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'phim');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text(FakeTmdbClient.featuredTitle), findsNothing);
      expect(find.byType(MoviePoster), findsWidgets);
    });

    testWidgets('Tab Danh sách của tôi khi chưa lưu phim', (tester) async {
      useIphoneSize(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bookmark_border).last);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.myListEmpty), findsOneWidget);
    });
  });

  test('Movie.fromJson đọc đúng dữ liệu TMDB', () {
    final movie = Movie.fromJson(
      {
        'id': 7,
        'title': '',
        'original_title': 'Original',
        'overview': ' Mô tả ',
        'vote_average': 8,
        'release_date': '2024-05-02',
        'genre_ids': [28, 99],
        'poster_path': '/a.jpg',
        'backdrop_path': null,
        'runtime': 45,
      },
      genreNames: {28: 'Hành động'},
    );

    expect(movie.title, 'Original');
    expect(movie.description, 'Mô tả');
    expect(movie.year, 2024);
    expect(movie.genres, ['Hành động']);
    expect(movie.durationText, '45p');
    expect(movie.posterUrl, 'https://image.tmdb.org/t/p/w500/a.jpg');
    expect(movie.backdropUrl, movie.posterUrl);
  });
}

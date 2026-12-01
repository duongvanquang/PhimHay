import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_2026/blocs/free_movies/free_movies_cubit.dart';
import 'package:flutter_2026/common/app_config.dart';

import '../fakes/fake_tmdb_client.dart';
import '../helpers/test_app.dart';

/// 45 mã phim giả: đủ cho 3 trang (20 + 20 + 5).
final _ids = [for (var i = 0; i < 45; i++) 100 + i];

void main() {
  test('Danh sách phim miễn phí không trùng mã', () {
    expect(
      AppConfig.freeClassicIds.toSet(),
      hasLength(AppConfig.freeClassicIds.length),
    );
  });

  test(
    'load() chỉ tải TRANG ĐẦU, đúng thứ tự (trang chủ không chậm)',
    () async {
      final cubit = FreeMoviesCubit(fakeRepository(), ids: _ids);
      await cubit.load();
      expect(cubit.state.map((m) => m.id), _ids.take(FreeMoviesCubit.pageSize));
      expect(cubit.hasMore, isTrue);
      await cubit.close();
    },
  );

  test('loadMore() tải trang tiếp theo; hết phim thì dừng', () async {
    final cubit = FreeMoviesCubit(fakeRepository(), ids: _ids);
    await cubit.load();
    await cubit.loadMore();
    expect(cubit.state, hasLength(FreeMoviesCubit.pageSize * 2));
    await cubit.loadMore();
    expect(cubit.state.map((m) => m.id), _ids);
    expect(cubit.hasMore, isFalse);

    await cubit.loadMore(); // hết rồi: không làm gì
    expect(cubit.state, hasLength(_ids.length));
    await cubit.close();
  });

  test('Gọi loadMore() liên tục khi đang tải → không tải trùng', () async {
    final cubit = FreeMoviesCubit(fakeRepository(), ids: _ids);
    await Future.wait([cubit.load(), cubit.loadMore(), cubit.loadMore()]);
    expect(cubit.state.map((m) => m.id), _ids.take(FreeMoviesCubit.pageSize));
    await cubit.close();
  });

  test(
    'TMDB lỗi → danh sách rỗng (hàng bị ẩn), không làm hỏng trang chủ',
    () async {
      final cubit = FreeMoviesCubit(fakeRepository(statusCode: 500), ids: _ids);
      await cubit.load();
      expect(cubit.state, isEmpty);
      await cubit.close();
    },
  );

  test('Một phim tải lỗi → chỉ bỏ phim đó, các phim khác vẫn hiện', () async {
    final failing = _ids[1];
    final tmdb = FakeTmdbClient.create();
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/movie/$failing')) {
        return http.Response('{}', 500);
      }
      return tmdb.get(request.url);
    });
    final cubit = FreeMoviesCubit(fakeRepository(client: client), ids: _ids);
    await cubit.load();
    expect(
      cubit.state.map((m) => m.id),
      _ids.take(FreeMoviesCubit.pageSize).where((id) => id != failing),
    );
    await cubit.close();
  });

  test('Tải từng đợt nhỏ, không gọi TMDB dồn dập cùng lúc', () async {
    var inFlight = 0;
    var maxInFlight = 0;
    final tmdb = FakeTmdbClient.create();
    final client = MockClient((request) async {
      inFlight++;
      maxInFlight = max(maxInFlight, inFlight);
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final response = await tmdb.get(request.url);
      inFlight--;
      return response;
    });
    final cubit = FreeMoviesCubit(fakeRepository(client: client), ids: _ids);
    await cubit.load();
    expect(maxInFlight, lessThanOrEqualTo(FreeMoviesCubit.batchSize));
    expect(cubit.state, hasLength(FreeMoviesCubit.pageSize));
    await cubit.close();
  });
}

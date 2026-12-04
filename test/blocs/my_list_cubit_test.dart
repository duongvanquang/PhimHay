import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/blocs/my_list/my_list_cubit.dart';
import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/services/my_list_repository.dart';

import '../fakes/fake_my_list_repository.dart';

/// Kho không bao giờ trả danh sách (mạng chậm / bị chặn).
class _NeverLoads implements MyListRepository {
  @override
  Stream<List<Movie>> watch(String uid) =>
      StreamController<List<Movie>>().stream;

  @override
  Future<void> save(String uid, Movie movie, DateTime savedAt) async {}

  @override
  Future<void> remove(String uid, String key) async {}

  @override
  Future<void> clear(String uid) async {}
}

const _movie = Movie(id: 1, title: 'Phim', description: '', rating: 7);
const _tvWithSameId = Movie(
  id: 1,
  title: 'Phim bộ',
  description: '',
  rating: 7,
  mediaType: MediaType.tv,
);
const _other = Movie(id: 2, title: 'Phim khác', description: '', rating: 6);

List<String> _keys(List<Movie> movies) => [for (final m in movies) m.key];

void main() {
  late FakeMyListRepository repo;
  late StreamController<String?> users;
  final now = DateTime(2026, 12, 2, 8);

  MyListCubit build({String? initialUserId = 'a'}) => MyListCubit(
    repository: repo,
    userIds: users.stream,
    initialUserId: initialUserId,
    clock: () => now,
  );

  setUp(() {
    repo = FakeMyListRepository();
    users = StreamController<String?>.broadcast();
  });

  tearDown(() => users.close());

  test('Mở app đã đăng nhập: tải danh sách đã lưu của tài khoản', () async {
    repo.seed('a', [_other, _movie]);
    final cubit = build();
    await pumpEventQueue();

    expect(_keys(cubit.state), ['movie-2', 'movie-1']);
    expect(cubit.contains(_movie), isTrue);
    await cubit.close();
  });

  test('Lưu / bỏ lưu: đổi ngay, ghi vào đúng tài khoản; phim lẻ và phim bộ '
      'trùng id không lẫn', () async {
    final cubit = build();
    await pumpEventQueue();

    final saving = cubit.toggle(_movie);
    // Giao diện đổi ngay, không chờ máy chủ.
    expect(_keys(cubit.state), ['movie-1']);
    expect(await saving, isTrue);
    expect(await cubit.toggle(_tvWithSameId), isTrue);
    expect(await cubit.toggle(_movie), isTrue);
    await pumpEventQueue();

    expect(_keys(cubit.state), ['tv-1']);
    expect(repo.keysOf('a'), ['tv-1']);
    expect(repo.savedAt['a/tv-1'], now);
    await cubit.close();
  });

  test('Đăng xuất → danh sách rỗng; tài khoản khác đăng nhập → danh sách '
      'của người đó', () async {
    repo
      ..seed('a', [_movie])
      ..seed('b', [_other]);
    final cubit = build();
    await pumpEventQueue();
    expect(_keys(cubit.state), ['movie-1']);

    users.add(null);
    await pumpEventQueue();
    expect(cubit.state, isEmpty);

    users.add('b');
    await pumpEventQueue();
    expect(_keys(cubit.state), ['movie-2']);

    // Danh sách tài khoản cũ đổi sau đó không lọt sang tài khoản mới.
    repo.seed('a', [_movie, _tvWithSameId]);
    await pumpEventQueue();
    expect(_keys(cubit.state), ['movie-2']);
    await cubit.close();
  });

  test('Đổi thẳng sang tài khoản khác: bỏ ngay phim tài khoản cũ', () async {
    repo.seed('a', [_movie]);
    final cubit = build();
    await pumpEventQueue();

    users.add('b');
    // Chưa tải xong danh sách của b: không được hiện phim của a.
    await Future<void>.value();
    expect(cubit.state, isEmpty);
    await cubit.close();
  });

  test('Đăng xuất khi danh sách chưa tải xong vẫn báo ra ngoài (để hủy nhắc '
      'còn treo của tài khoản cũ)', () async {
    final cubit = MyListCubit(
      repository: _NeverLoads(),
      userIds: users.stream,
      initialUserId: 'a',
    );
    final events = <List<Movie>>[];
    final sub = cubit.stream.listen(events.add);

    users.add(null);
    await pumpEventQueue();
    expect(events, hasLength(1));
    expect(events.single, isEmpty);
    await sub.cancel();
    await cubit.close();
  });

  test('Phim chưa tải xong thông tin (mở từ thông báo, chưa có tên) → không '
      'lưu, báo false; bỏ lưu vẫn được', () async {
    const placeholder = Movie(id: 9, title: '', description: '', rating: 0);
    final cubit = build();
    await pumpEventQueue();

    expect(await cubit.toggle(placeholder), isFalse);
    expect(cubit.state, isEmpty);
    expect(repo.keysOf('a'), isEmpty);

    // Bản trống lỡ lưu từ trước vẫn bỏ được.
    repo.seed('a', [placeholder]);
    await pumpEventQueue();
    expect(await cubit.toggle(placeholder), isTrue);
    expect(repo.keysOf('a'), isEmpty);
    await cubit.close();
  });

  test('Ghi lỗi → trả lại như cũ, báo false', () async {
    repo.seed('a', [_other]);
    final cubit = build();
    await pumpEventQueue();

    repo.failNext = const MyListSaveException('permission-denied');
    expect(await cubit.toggle(_movie), isFalse);
    expect(_keys(cubit.state), ['movie-2']);

    repo.failNext = StateError('lỗi lạ');
    expect(await cubit.toggle(_other), isFalse);
    expect(_keys(cubit.state), ['movie-2']);
    expect(repo.keysOf('a'), ['movie-2']);
    await cubit.close();
  });

  test('Chưa đăng nhập → không lưu, báo false', () async {
    final cubit = build(initialUserId: null);
    expect(await cubit.toggle(_movie), isFalse);
    expect(cubit.state, isEmpty);
    expect(repo.lists, isEmpty);
    await cubit.close();
  });
}

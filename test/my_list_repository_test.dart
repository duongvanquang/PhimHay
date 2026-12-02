import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/models/media_type.dart';
import 'package:flutter_2026/models/movie.dart';
import 'package:flutter_2026/services/my_list_repository.dart';

final _saved = DateTime(2026, 12, 2, 8, 30);

void main() {
  group('Chuyển phim ↔ tài liệu Firestore', () {
    test('Giữ đủ thông tin để hiện thẻ phim + hẹn nhắc (không cần TMDB)', () {
      final movie = Movie(
        id: 42,
        title: 'Xóm Nhỏ',
        originalTitle: 'Little Hamlet',
        description: 'Mô tả',
        rating: 7.5,
        mediaType: MediaType.tv,
        releaseDate: DateTime(2026, 12, 10),
        genres: const ['Hài', 'Gia đình'],
        runtimeMinutes: 45,
        isAdult: false,
        posterPath: '/p.jpg',
        backdropPath: '/b.jpg',
      );

      final data = FirestoreMyListRepository.toData(movie, _saved);
      expect(data['mediaType'], 'tv');
      // Chỉ lưu NGÀY (không lệch múi giờ giữa các máy).
      expect(data['releaseDate'], '2026-12-10');
      expect(data['savedAt'], Timestamp.fromDate(_saved));

      final back = FirestoreMyListRepository.fromData(data)!;
      expect(back.key, movie.key);
      expect(back.title, 'Xóm Nhỏ');
      expect(back.originalTitle, 'Little Hamlet');
      expect(back.description, 'Mô tả');
      expect(back.rating, 7.5);
      expect(back.releaseDate, DateTime(2026, 12, 10));
      expect(back.genres, ['Hài', 'Gia đình']);
      expect(back.runtimeMinutes, 45);
      expect(back.isAdult, isFalse);
      expect(back.posterPath, '/p.jpg');
      expect(back.backdropPath, '/b.jpg');
    });

    test('Thiếu trường tùy chọn → vẫn đọc được', () {
      const movie = Movie(id: 7, title: 'Mai', description: '', rating: 0);
      final data = FirestoreMyListRepository.toData(movie, _saved);
      expect(data.containsKey('releaseDate'), isFalse);
      expect(data.containsKey('posterPath'), isFalse);

      final back = FirestoreMyListRepository.fromData(data)!;
      expect(back.key, 'movie-7');
      expect(back.releaseDate, isNull);
      expect(back.posterPath, isNull);
      expect(back.genres, isEmpty);
    });

    test('Dữ liệu hỏng / lạ → null (bỏ phim đó, không lỗi)', () {
      expect(FirestoreMyListRepository.fromData({}), isNull);
      expect(
        FirestoreMyListRepository.fromData({'id': '42', 'title': 'X'}),
        isNull,
      );
      expect(
        FirestoreMyListRepository.fromData({
          'id': 42,
          'mediaType': 'movie',
          'title': 7,
        }),
        isNull,
      );
      // Thể loại lẫn kiểu lạ: bỏ phần lạ, giữ phim.
      final odd = FirestoreMyListRepository.fromData({
        'id': 42,
        'mediaType': 'movie',
        'title': 'X',
        'genres': ['Hài', 3],
        'rating': 'cao',
        'releaseDate': 'không rõ',
      })!;
      expect(odd.genres, ['Hài']);
      expect(odd.rating, 0);
      expect(odd.releaseDate, isNull);
    });
  });
}

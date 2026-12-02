import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/blocs/load_status.dart';
import 'package:flutter_2026/blocs/rate_movie/rate_movie_cubit.dart';
import 'package:flutter_2026/blocs/rate_movie/rate_movie_state.dart';
import 'package:flutter_2026/blocs/user_ratings/user_ratings_cubit.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/models/movie.dart';

import '../helpers/test_app.dart';

const _movie = Movie(id: 1, title: 'Phim', description: '', rating: 7);

void main() {
  blocTest<RateMovieCubit, RateMovieState>(
    'Gửi khi chưa chọn sao thì nhắc chọn sao',
    build: () => RateMovieCubit(fakeRepository(), UserRatingsCubit(), _movie),
    act: (cubit) => cubit.submit(),
    expect: () => [
      const RateMovieState(errorMessage: AppStrings.rateChooseStars),
    ],
  );

  test('Chọn 3 sao rồi gửi thì lưu vào UserRatingsCubit', () async {
    final ratings = UserRatingsCubit();
    final cubit = RateMovieCubit(fakeRepository(), ratings, _movie)
      ..selectStars(3);
    await cubit.submit();

    expect(cubit.state.status, LoadStatus.success);
    expect(ratings.starsOf(_movie), 3);
  });
}

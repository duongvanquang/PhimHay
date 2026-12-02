import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/my_list/my_list_cubit.dart';
import '../models/movie.dart';
import 'app_messages.dart';
import 'app_strings.dart';

/// Nút "Danh sách" trên mọi trang: lưu / bỏ lưu, không ghi được thì báo.
class AppMyList {
  AppMyList._();

  static Future<void> toggle(BuildContext context, Movie movie) async {
    final ok = await context.read<MyListCubit>().toggle(movie);
    if (!ok && context.mounted) {
      AppMessages.show(context, AppStrings.myListSaveFailed);
    }
  }
}

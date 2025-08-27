import 'dart:async';

import 'package:task/views/home/home_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepo _homeRepo = HomeRepo();

  HomeBloc() : super(HomeState()) {
    on<FetchUser>(_fetchUser);
  }

  FutureOr<void> _fetchUser(
    FetchUser event,
    Emitter<HomeState> emit,
  ) async {
    final isInitialLoad = event.page == 1;

    // Show loading indicators accordingly
    if (isInitialLoad) {
      emit(state.copyWith(homeStatus: HomeStatus.loading));
    } else {
      emit(state.copyWith(isFetchingMore: true));
    }

    try {
      final response = await _homeRepo.fetchUserAPI(page: event.page);

      if (!response.success) {
        emit(state.copyWith(
          homeStatus: HomeStatus.failed,
          message: response.message,
          isFetchingMore: false,
        ));
      } else {
        final newList = [
          if (!isInitialLoad) ...?state.userList,
          ...?response.data?.userList
        ];

        emit(state.copyWith(
          homeStatus: HomeStatus.loaded,
          userList: newList,
          page: response.data?.page,
          totalPage: response.data?.totalPages,
          perPage: response.data?.perPage,
          isFetchingMore: false,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        homeStatus: HomeStatus.failed,
        message: e.toString(),
        isFetchingMore: false,
      ));
    }
  }

  @override
  Future<void> close() {
    return super.close();
  }
}

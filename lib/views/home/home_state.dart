import 'home_model.dart';

enum HomeStatus { Init, loading, loaded, failed }

class HomeState {
  final List<User>? userList;
  final HomeStatus homeStatus;
  final String? message;
  final int? totalPage;
  final int? perPage;
  final int? page;
  final bool isFetchingMore; // NEW

  HomeState({
    this.userList,
    this.page,
    this.perPage,
    this.totalPage,
    this.homeStatus = HomeStatus.Init,
    this.message,
    this.isFetchingMore = false,
  });

  HomeState copyWith({
    List<User>? userList,
    int? totalPage,
    int? perPage,
    int? page,
    HomeStatus? homeStatus,
    String? message,
    bool? isFetchingMore, // NEW
  }) {
    return HomeState(
      userList: userList ?? this.userList,
      totalPage: totalPage ?? this.totalPage,
      perPage: perPage ?? this.perPage,
      page: page ?? this.page,
      homeStatus: homeStatus ?? this.homeStatus,
      message: message ?? this.message,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore, // NEW
    );
  }
}

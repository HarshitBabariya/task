abstract class HomeEvent {}


class FetchUser extends HomeEvent{
  final int page;
  FetchUser({required this.page});
}
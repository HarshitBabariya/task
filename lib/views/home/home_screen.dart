import 'package:task/common/widget/common_image_view.dart';
import 'package:task/common/widget/common_progress_indicatior.dart';
import 'package:task/common/widget/common_snackbar.dart';
import 'package:task/views/user_details/user_detail_screen.dart';
import 'package:flutter/Material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../const/const_app_fonts.dart';
import '../../const/const_color.dart';
import 'home_bloc.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static Widget builder(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc()..add(FetchUser(page: 1)),
      child: const HomeScreen(),
    );
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CommonImageView(
                imagePath: imageUrl,
                source: ImageSource.network,
                height: 250,
                width: 250,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Close"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listener: (context, state) {
        if (state.homeStatus == HomeStatus.failed) {
          showCommonSnackbar(context: context, title: state.message!,isError: true);
        }
      },
      builder: (context, state) {
        return CommonProgressIndicator(
          isLoading:
              state.homeStatus == HomeStatus.loading || state.isFetchingMore,
          child: Scaffold(
            backgroundColor: AppColors.white,
            body: state.homeStatus == HomeStatus.failed
                ? Center(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message ?? ""),

                        TextButton(
                          onPressed: () {
                            context.read<HomeBloc>().add(FetchUser(page: 1));
                          },
                          child: Text("Retry"),
                        ),
                      ],
                    ),
                )
                : Column(
                    children: [
                      Container(
                        // height: 50,
                        width: MediaQuery.sizeOf(context).width,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 40, bottom: 10),
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                "User Screen",
                                style: TextStyle(
                                  fontFamily: AppConstFonts.pattayaRegular,
                                  fontSize: 30,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.primaryColor,
                          onRefresh: () async {
                            /// Reset to page 1 when user pulls down
                            context.read<HomeBloc>().add(FetchUser(page: 1));
                          },
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.pixels >=
                                  notification.metrics.maxScrollExtent - 200) {
                                final currentState = context
                                    .read<HomeBloc>()
                                    .state;

                                if (!currentState.isFetchingMore &&
                                    (currentState.page ?? 1) <
                                        (currentState.totalPage ?? 1)) {
                                  context.read<HomeBloc>().add(
                                    FetchUser(
                                      page: (currentState.page ?? 1) + 1,
                                    ),
                                  );
                                }
                              }
                              return false;
                            },
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 5,
                              ),
                              separatorBuilder: (context, ind) {
                                return SizedBox(height: 15);
                              },
                              itemCount: state.userList?.length ?? 0,
                              itemBuilder: (context, index) {
                                final user = state.userList?[index];
                                return Material(
                                  color: AppColors.white,
                                  elevation: 2,
                                  surfaceTintColor: AppColors.white,
                                  shape: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      if (user?.id != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                UserDetailScreen.builder(
                                                  userId: user!.id!,
                                                ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Container(
                                      width: MediaQuery.sizeOf(context).width,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            spacing: 10,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  if (user?.avatar != null) {
                                                    _showImageDialog(
                                                      context,
                                                      user!.avatar!,
                                                    );
                                                  }
                                                },
                                                child: ClipOval(
                                                  child: CommonImageView(
                                                    imagePath:
                                                        user?.avatar ?? "",
                                                    source: ImageSource.network,
                                                    height: 60,
                                                    width: 60,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    (user?.firstName ?? "") +
                                                        " " +
                                                        (user?.lastName ?? ""),
                                                    style: AppFonts
                                                        .ralewaySemiBold
                                                        .copyWith(
                                                          fontSize: 15,
                                                          color: AppColors
                                                              .primaryTextColor,
                                                        ),
                                                  ),
                                                  Row(
                                                    spacing: 8,
                                                    children: [
                                                      Text(
                                                        "ID:${user?.id ?? ""}",
                                                        style: AppFonts
                                                            .ralewayMedium
                                                            .copyWith(
                                                              fontSize: 12,
                                                              color: AppColors
                                                                  .labelHintColor,
                                                            ),
                                                      ),
                                                      Container(
                                                        height: 17,
                                                        alignment:
                                                            Alignment.center,
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 7,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                90,
                                                              ),
                                                          color: AppColors
                                                              .labelBGColor,
                                                        ),
                                                        child: Text(
                                                          user?.email ?? "",
                                                          style: AppFonts
                                                              .ralewayMedium
                                                              .copyWith(
                                                                fontSize: 10,
                                                                color: AppColors
                                                                    .labelColor,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Column _buildShowDetails({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.ralewayMedium.copyWith(
            fontSize: 10,
            color: AppColors.secondaryHintColor,
          ),
        ),
        Text(
          value,
          style: AppFonts.ralewaySemiBold.copyWith(
            fontSize: 13,
            color: AppColors.secondaryLabelColor,
          ),
        ),
      ],
    );
  }

}

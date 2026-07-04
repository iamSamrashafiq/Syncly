import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../presentation/bloc/people_bloc.dart';
import '../widgets/people_tile.dart';
import '../../../chat/presentation/widgets/search_input.dart';
import '../../../chat/presentation/pages/chat_room_page.dart';
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  @override
  void initState() {
    super.initState();

    // We need the logged-in user's ID to exclude them from the people list.
    // We read it from AuthBloc — the Authenticated state always holds the
    // full AuthUser object we populated during sign in / sign up.
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<PeopleBloc>().add(LoadPeople(authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 12.0),
                child: SearchInput(
                  onChanged: (query) {
                    context.read<PeopleBloc>().add(SearchPeople(query));
                  },
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'People',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                        fontSize: 22,
                        color: AppColors.dark,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'View all',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<PeopleBloc, PeopleState>(
                  builder: (context, state) {
                    if (state is PeopleLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary),
                      );
                    }

                    if (state is PeopleLoaded) {
                      final list = state.users;
                      if (list.isEmpty) {
                        return const Center(
                          child: Text(
                            'No users found',
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 16,
                              color: AppColors.grey,
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                            24.0, 0, 24.0, 120.0),
                        itemCount: list.length,
                        physics: const BouncingScrollPhysics(),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final user = list[index];
                          return PeopleTile(
                            user: user,
                            onMessageTap: () {
                              final authState =
                                  context.read<AuthBloc>().state;
                              if (authState is Authenticated) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatRoomPage(
                                      peerId: user.id,
                                      name: user.name,
                                      imageUrl: user.imageUrl,
                                      isOnline: user.isOnline,
                                      currentUserId: authState.user.id,
                                    ),
                                  ),
                                );
                              }
                            },
                            onTap: () {
                              final authState =
                                  context.read<AuthBloc>().state;
                              if (authState is Authenticated) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatRoomPage(
                                      peerId: user.id,
                                      name: user.name,
                                      imageUrl: user.imageUrl,
                                      isOnline: user.isOnline,
                                      currentUserId: authState.user.id,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      );
                    }

                    if (state is PeopleError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                color: AppColors.grey, size: 40),
                            const SizedBox(height: 12),
                            Text(
                              state.message,
                              style: const TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 15,
                                color: AppColors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                final authState =
                                    context.read<AuthBloc>().state;
                                if (authState is Authenticated) {
                                  context.read<PeopleBloc>().add(
                                        LoadPeople(authState.user.id),
                                      );
                                }
                              },
                              child: const Text(
                                'Retry',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

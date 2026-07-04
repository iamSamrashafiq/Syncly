import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import 'core/constants/supabase_constants.dart';
import 'core/services/presence_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/chat/data/datasources/chat_remote_datasource.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/chat/presentation/bloc/message_bloc.dart';
import 'features/chat/presentation/pages/main_navigation_page.dart';
import 'features/people/data/datasources/people_remote_datasource.dart';
import 'features/people/data/repositories/people_repository_impl.dart';
import 'features/people/presentation/bloc/people_bloc.dart';
import 'features/profile/data/datasources/profile_remote_datasource.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    publishableKey: SupabaseConstants.supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;

    // ── Services ──────────────────────────────────────────────────────────
    // Phase 6: single PresenceService instance — lives as long as the app
    final presenceService = PresenceService(client);

    // ── Repositories ──────────────────────────────────────────────────────
    final authRepository =
        AuthRepositoryImpl(AuthRemoteDataSourceImpl(client));

    final peopleRepository =
        PeopleRepositoryImpl(PeopleRemoteDataSourceImpl(client));

    final chatRepository =
        ChatRepositoryImpl(ChatRemoteDataSourceImpl(client));

    final messageRepository =
        MessageRepositoryImpl(MessageRemoteDataSourceImpl(client));

    final profileRepository =
        ProfileRepositoryImpl(ProfileRemoteDataSourceImpl(client));

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          // Pass PresenceService into AuthBloc — it calls initialize/dispose
          // on login, session restore, and logout automatically (Tasks 23 & 24)
          create: (_) => AuthBloc(authRepository, presenceService)
            ..add(const AppStarted()),
        ),
        BlocProvider<ChatBloc>(
          create: (_) => ChatBloc(chatRepository),
        ),
        BlocProvider<PeopleBloc>(
          create: (_) => PeopleBloc(peopleRepository),
        ),
        BlocProvider<MessageBloc>(
          create: (_) => MessageBloc(messageRepository, chatRepository),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => ProfileBloc(profileRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Syncly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BlocBuilder<AuthBloc, SynclyAuthState>(
          builder: (context, state) {
            if (state is AuthInitial) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (state is Authenticated) {
              return const MainNavigationPage();
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}

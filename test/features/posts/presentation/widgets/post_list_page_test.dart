import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_list_page.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_list_view.dart';

class _MockPostListCubit extends MockCubit<PostListState>
    implements PostListCubit {}

void main() {
  late _MockPostListCubit cubit;

  const posts = [
    Post(id: 1, userId: 1, title: 'Hello World', body: 'First body'),
    Post(id: 2, userId: 2, title: 'Another Post', body: 'Second body'),
  ];

  setUp(() {
    cubit = _MockPostListCubit();
  });

  Widget buildTestApp(Widget child) {
    return MaterialApp(home: child);
  }

  group('PostListView', () {
    testWidgets('renders loading indicator while fetching', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const PostListState(status: PostListStatus.loading),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders post list on success', (WidgetTester tester) async {
      when(() => cubit.state).thenReturn(
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
        ),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => cubit.search(any())).thenReturn(null);

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      expect(find.text('Hello World'), findsOneWidget);
      expect(find.text('Another Post'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('renders error message on failure', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const PostListState(
          status: PostListStatus.failure,
          errorMessage: 'Server error',
        ),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => cubit.loadPosts()).thenAnswer((_) async {});

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      expect(find.text('Server error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('search field dispatches query to cubit', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
        ),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => cubit.search(any())).thenReturn(null);

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();

      verify(() => cubit.search('hello')).called(1);
    });

    testWidgets('like button dispatches toggleLike to cubit', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
        ),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => cubit.search(any())).thenReturn(null);
      when(() => cubit.toggleLike(any())).thenReturn(null);

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite_border).first);
      await tester.pump();

      verify(() => cubit.toggleLike(1)).called(1);
    });

    testWidgets('shows empty search state when no matches', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          searchQuery: 'nomatch',
        ),
      );
      when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => cubit.search(any())).thenReturn(null);

      await tester.pumpWidget(
        buildTestApp(
          BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      expect(find.text('No posts match your search'), findsOneWidget);
    });
  });

  group('PostListPage', () {
    testWidgets('provides PostListCubit and triggers loadPosts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          PostListPage(
            dio: Dio(BaseOptions(baseUrl: 'https://example.com'))
              ..interceptors.add(
                InterceptorsWrapper(
                  onRequest: (options, handler) {
                    handler.resolve(
                      Response<List<dynamic>>(
                        requestOptions: options,
                        statusCode: 200,
                        data: [
                          {
                            'userId': 1,
                            'id': 1,
                            'title': 'Loaded Post',
                            'body': 'Loaded body',
                          },
                        ],
                      ),
                    );
                  },
                ),
              ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.text('Loaded Post'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/comments_native_datasource.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/search_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/toggle_post_like.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_list_view.dart';

class _MockPostRepository extends Mock implements PostRepository {}

Future<Object?> _emptyCommentsHandler(MethodCall call) async =>
    <Map<String, Object?>>[];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const posts = [
    Post(id: 1, userId: 1, title: 'First post', body: 'First body'),
    Post(id: 2, userId: 2, title: 'Second post', body: 'Second body'),
  ];

  setUp(() {
    // The comments Method Channel has no native implementation in tests;
    // stub it to return an empty list so PostDetailPage's real
    // CommentsCubit wiring doesn't throw a MissingPluginException.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(commentsMethodChannelName),
          _emptyCommentsHandler,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(commentsMethodChannelName),
          null,
        );
  });

  testWidgets(
    'tapping a post navigates to detail, toggling like there updates the '
    'list on pop',
    (tester) async {
      final repository = _MockPostRepository();
      when(repository.getPosts).thenAnswer((_) async => posts);
      when(
        () => repository.toggleLike(posts: any(named: 'posts'), postId: 1),
      ).thenAnswer((invocation) {
        final input = invocation.namedArguments[#posts] as List<Post>;
        return input
            .map(
              (post) => post.id == 1
                  ? post.copyWith(isLiked: !post.isLiked)
                  : post,
            )
            .toList();
      });
      when(
        () => repository.filterPosts(
          posts: any(named: 'posts'),
          query: any(named: 'query'),
        ),
      ).thenAnswer((invocation) {
        final input = invocation.namedArguments[#posts] as List<Post>;
        final query = invocation.namedArguments[#query] as String;
        if (query.isEmpty) return input;
        return input
            .where(
              (post) => post.title.toLowerCase().contains(
                query.toLowerCase(),
              ),
            )
            .toList();
      });

      final cubit = PostListCubit(
        getPosts: GetPosts(repository),
        searchPosts: SearchPosts(repository),
        togglePostLike: TogglePostLike(repository),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<PostListCubit>.value(
            value: cubit,
            child: const PostListView(),
          ),
        ),
      );

      await cubit.loadPosts();
      await tester.pumpAndSettle();

      expect(find.text('First post'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);

      await tester.tap(find.text('First post'));
      await tester.pumpAndSettle();

      expect(find.text('Post detail'), findsOneWidget);
      expect(find.text('First body'), findsOneWidget);

      await tester.tap(find.text('Like'));
      await tester.pump();

      expect(find.text('Liked'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await cubit.close();
    },
  );
}

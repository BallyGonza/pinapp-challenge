import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_detail_view.dart';

class _MockPostListCubit extends MockCubit<PostListState>
    implements PostListCubit {}

class _MockCommentsCubit extends MockCubit<CommentsState>
    implements CommentsCubit {}

void main() {
  late _MockPostListCubit postListCubit;
  late _MockCommentsCubit commentsCubit;

  const post = Post(
    id: 1,
    userId: 7,
    title: 'Detailed title',
    body: 'Detailed body content',
  );

  setUp(() {
    postListCubit = _MockPostListCubit();
    commentsCubit = _MockCommentsCubit();

    when(() => commentsCubit.state).thenReturn(
      const CommentsState(status: CommentsStatus.loading),
    );
    when(() => commentsCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildTestApp({required int postId}) {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<PostListCubit>.value(value: postListCubit),
          BlocProvider<CommentsCubit>.value(value: commentsCubit),
        ],
        child: PostDetailView(postId: postId),
      ),
    );
  }

  testWidgets('renders full title, body, and byline', (tester) async {
    when(() => postListCubit.state).thenReturn(
      const PostListState(status: PostListStatus.success, posts: [post]),
    );
    when(() => postListCubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(postId: 1));

    expect(find.text('Detailed title'), findsOneWidget);
    expect(find.text('Detailed body content'), findsOneWidget);
    expect(find.text('by user #7'), findsOneWidget);
  });

  testWidgets('like button reflects isLiked and toggles via cubit', (
    tester,
  ) async {
    when(() => postListCubit.state).thenReturn(
      const PostListState(status: PostListStatus.success, posts: [post]),
    );
    when(() => postListCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => postListCubit.toggleLike(any())).thenReturn(null);

    await tester.pumpWidget(buildTestApp(postId: 1));

    expect(find.text('Like'), findsOneWidget);

    await tester.tap(find.text('Like'));
    await tester.pump();

    verify(() => postListCubit.toggleLike(1)).called(1);
  });

  testWidgets('embeds the comments section', (tester) async {
    when(() => postListCubit.state).thenReturn(
      const PostListState(status: PostListStatus.success, posts: [post]),
    );
    when(() => postListCubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(postId: 1));

    expect(find.text('Comments'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders fallback when the post is not found', (tester) async {
    when(() => postListCubit.state).thenReturn(
      const PostListState(status: PostListStatus.success, posts: [post]),
    );
    when(() => postListCubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(postId: 999));

    expect(find.text('Post not found'), findsOneWidget);
  });
}

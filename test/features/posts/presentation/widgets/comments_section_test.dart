import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/comments_section.dart';

class _MockCommentsCubit extends MockCubit<CommentsState>
    implements CommentsCubit {}

void main() {
  late _MockCommentsCubit cubit;

  const comments = [
    Comment(
      id: 1,
      postId: 10,
      name: 'Jane Doe',
      email: 'jane@example.com',
      body: 'Great post!',
    ),
  ];

  setUp(() {
    cubit = _MockCommentsCubit();
  });

  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: BlocProvider<CommentsCubit>.value(value: cubit, child: child),
      ),
    );
  }

  testWidgets('renders loading indicator while fetching', (tester) async {
    when(() => cubit.state).thenReturn(
      const CommentsState(status: CommentsStatus.loading),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(const CommentsSection(postId: 10)));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders comment list on success', (tester) async {
    when(() => cubit.state).thenReturn(
      const CommentsState(status: CommentsStatus.success, comments: comments),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(const CommentsSection(postId: 10)));

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('jane@example.com'), findsOneWidget);
    expect(find.text('Great post!'), findsOneWidget);
  });

  testWidgets('renders empty state when there are no comments', (tester) async {
    when(() => cubit.state).thenReturn(
      const CommentsState(status: CommentsStatus.success),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(buildTestApp(const CommentsSection(postId: 10)));

    expect(find.text('No comments yet'), findsOneWidget);
  });

  testWidgets('renders error and retry calls loadComments again', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const CommentsState(
        status: CommentsStatus.failure,
        errorMessage: 'Failed to load comments',
      ),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.loadComments(any())).thenAnswer((_) async {});

    await tester.pumpWidget(buildTestApp(const CommentsSection(postId: 10)));

    expect(find.text('Failed to load comments'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    verify(() => cubit.loadComments(10)).called(1);
  });
}

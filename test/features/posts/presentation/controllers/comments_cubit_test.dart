import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_comments.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';

class _MockGetComments extends Mock implements GetComments {}

void main() {
  late _MockGetComments getComments;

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
    getComments = _MockGetComments();
  });

  CommentsCubit buildCubit() => CommentsCubit(getComments: getComments);

  group('CommentsCubit', () {
    blocTest<CommentsCubit, CommentsState>(
      'loadComments emits loading then success',
      build: buildCubit,
      act: (cubit) async {
        when(() => getComments(10)).thenAnswer((_) async => comments);
        await cubit.loadComments(10);
      },
      expect: () => [
        const CommentsState(status: CommentsStatus.loading),
        const CommentsState(
          status: CommentsStatus.success,
          comments: comments,
        ),
      ],
    );

    blocTest<CommentsCubit, CommentsState>(
      'loadComments emits loading then success with empty list',
      build: buildCubit,
      act: (cubit) async {
        when(() => getComments(10)).thenAnswer((_) async => []);
        await cubit.loadComments(10);
      },
      expect: () => [
        const CommentsState(status: CommentsStatus.loading),
        const CommentsState(status: CommentsStatus.success),
      ],
    );

    blocTest<CommentsCubit, CommentsState>(
      'loadComments emits loading then failure on NetworkException',
      build: buildCubit,
      act: (cubit) async {
        when(
          () => getComments(10),
        ).thenThrow(const NetworkException('Offline'));
        await cubit.loadComments(10);
      },
      expect: () => [
        const CommentsState(status: CommentsStatus.loading),
        const CommentsState(
          status: CommentsStatus.failure,
          errorMessage: 'Offline',
        ),
      ],
    );

    blocTest<CommentsCubit, CommentsState>(
      'loadComments emits loading then failure on ServerException',
      build: buildCubit,
      act: (cubit) async {
        when(() => getComments(10)).thenThrow(
          const ServerException(message: 'Server down'),
        );
        await cubit.loadComments(10);
      },
      expect: () => [
        const CommentsState(status: CommentsStatus.loading),
        const CommentsState(
          status: CommentsStatus.failure,
          errorMessage: 'Server down',
        ),
      ],
    );

    blocTest<CommentsCubit, CommentsState>(
      'loadComments emits loading then failure on ParseException',
      build: buildCubit,
      act: (cubit) async {
        when(() => getComments(10)).thenThrow(const ParseException('Bad data'));
        await cubit.loadComments(10);
      },
      expect: () => [
        const CommentsState(status: CommentsStatus.loading),
        const CommentsState(
          status: CommentsStatus.failure,
          errorMessage: 'Bad data',
        ),
      ],
    );
  });
}

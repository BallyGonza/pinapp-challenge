import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pinapp_challenge/core/core.dart';
import 'package:pinapp_challenge/features/posts/posts.dart';

/// Root widget for the PinApp challenge application.
class PinAppChallengeApp extends StatelessWidget {
  /// Creates the application shell.
  ///
  /// [dio] is the shared HTTP client injected at startup.
  const PinAppChallengeApp({required this.dio, super.key});

  /// Shared [Dio] instance for network datasources.
  final Dio dio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PinApp Challenge',
      theme: AppTheme.light,
      home: PostListPage(dio: dio),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pinapp_challenge/app.dart';
import 'package:pinapp_challenge/core/core.dart';

void main() {
  final dio = DioClient.create();
  runApp(PinAppChallengeApp(dio: dio));
}

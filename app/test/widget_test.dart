import 'package:bebras_pandai/features/authentication/register/repositories/register_user_repo.dart';
import 'package:bebras_pandai/features/onboarding/presentation/bloc/user_initialization_bloc.dart';
import 'package:bebras_pandai/features/onboarding/presentation/pages/_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnusedRegisterUserRepository extends Fake
    implements RegisterUserRepository {}

void main() {
  testWidgets('Splash screen test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) =>
              UserInitializationBloc(_UnusedRegisterUserRepository()),
          child: const SplashScreen(),
        ),
      ),
    );

    expect(find.byType(Scaffold), findsOneWidget);
  });
}

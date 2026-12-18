import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class BebrasScaffold extends StatelessWidget {
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final FloatingActionButton? floatingActionButton;
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool avoidBottomInset;
  final bool fullWidth;
  const BebrasScaffold({
    required this.body,
    super.key,
    this.avoidBottomInset = true,
    this.fullWidth = false,
    this.bottomNavigationBar,
    this.floatingActionButtonLocation,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: avoidBottomInset,
      body: SafeArea(
        child: kIsWeb && !fullWidth
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: body,
                ),
              )
            : body,
      ),
      floatingActionButtonLocation: floatingActionButtonLocation,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

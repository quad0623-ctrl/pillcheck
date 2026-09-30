import 'package:flutter/material.dart';
import 'package:pillcheck/app.dart';
import 'package:pillcheck/services/locale_prefs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PillCheckRoot());
}

class PillCheckRoot extends StatefulWidget {
  const PillCheckRoot({super.key});

  @override
  State<PillCheckRoot> createState() => _PillCheckRootState();
}

class _PillCheckRootState extends State<PillCheckRoot> {
  final AppLocaleController localeController = AppLocaleController();

  @override
  void initState() {
    super.initState();
    localeController.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) {
        if (!localeController.loaded) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        return PillCheckApp(localeController: localeController);
      },
    );
  }
}

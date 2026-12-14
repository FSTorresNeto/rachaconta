import 'package:flutter/material.dart';

import '../features/split_bill/presentation/split_bill_page.dart';
import 'theme/app_theme.dart';

class RachaContaApp extends StatelessWidget {
  const RachaContaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RachaConta Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplitBillHomePage(),
    );
  }
}

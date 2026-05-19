import 'package:flutter/material.dart';

import '../pages/member_area.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: MemberArea());
  }
}

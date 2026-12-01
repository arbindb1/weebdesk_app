import 'package:flutter/material.dart';

import 'blitz_centerpiece.dart';
import 'blitz_choice_list.dart';
import 'blitz_top_bar.dart';

class BlitzPlayView extends StatelessWidget {
  const BlitzPlayView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        BlitzTopBar(),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: BlitzCenterpiece(),
            ),
          ),
        ),
        BlitzChoiceList(),
      ],
    );
  }
}

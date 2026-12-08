import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import 'FragRecipe.dart';

/// 「我的食谱」独立页 —— 把 Tab 内的 RecipeFragment 包成可 push 的页面
class MyRecipePage extends StatelessWidget {
  const MyRecipePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('我的食谱'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: const RecipeFragment(initialTab: 1),
    );
  }
}

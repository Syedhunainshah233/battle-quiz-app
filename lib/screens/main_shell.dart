import 'package:flutter/material.dart';

import '../widgets/banner_ad_widget.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

/// Lets any screen switch the bottom tab (0 = Home, 1 = Shop).
final ValueNotifier<int> mainTab = ValueNotifier<int>(0);

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: mainTab,
      builder: (context, index, _) => Scaffold(
        backgroundColor: kBg,
        body: IndexedStack(
          index: index,
          children: const [HomeScreen(), ShopScreen()],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(heightFactor: 1, child: BannerAdWidget()),
            NavigationBar(
              backgroundColor: const Color(0xFF111729),
              indicatorColor: kOrange.withValues(alpha: 0.25),
              selectedIndex: index,
              onDestinationSelected: (i) => mainTab.value = i,
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded, color: kOrange),
                    label: 'Home'),
                NavigationDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon:
                        Icon(Icons.storefront_rounded, color: kOrange),
                    label: 'Shop'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

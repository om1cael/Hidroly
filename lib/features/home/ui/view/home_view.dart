import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hidroly/core/ui/helpers/battery_settings_prompt.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await maybeShowBatterySettingsPrompt(context, ref);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            widget.navigationShell.goBranch(index),
        destinations: [
          NavigationDestination(icon: Icon(Icons.home), label: 'home'.tr()),
          NavigationDestination(
            icon: Icon(Icons.insights),
            label: 'summary'.tr(),
          ),
        ],
      ),
    );
  }
}

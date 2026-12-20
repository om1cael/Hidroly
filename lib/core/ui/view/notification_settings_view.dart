import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hidroly/core/ui/view/notification_settings_card.dart';

class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: CustomScrollView(
            physics: ClampingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  spacing: 32,
                  children: [
                    Column(
                      mainAxisAlignment: .center,
                      crossAxisAlignment: .center,
                      spacing: 24,
                      children: [
                        CircleAvatar(radius: 64, child: Icon(Icons.edit_notifications, size: 64,)),
                        Text('notificationsAdjust'.tr(), style: Theme.of(context).textTheme.titleLarge,)
                      ],
                    ),
                    SizedBox(),
                    NotificationSettingsCard(),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          'hydrationHint'.tr(), 
                          textAlign: .center,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
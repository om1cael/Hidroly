import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Privacy Policy')),
      body: SafeArea(
        minimum: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text("Last updated: December 15, 2026"),
              InkWell(
                child: Row(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  spacing: 4,
                  children: [
                    Text("View all updates here", style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary)),
                    Icon(Icons.open_in_new, size: 12),
                  ],
                ),
                onTap: () => launchUrl(Uri.https("github.com", "/om1cael/Hidroly/commits/main/PRIVACY.md")),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text('''
Hidroly does not collect or share personal data. Hydration records and goals are stored locally on your device. Weight and age are only used to calculate your hydration goal and are not stored.

Hidroly optionally uses Android Health Connect to read and write hydration records with your permission. This data is processed locally and never shared with third parties by Hidroly.

Hidroly uses no tracking, analytics, or advertising services.
                    '''),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

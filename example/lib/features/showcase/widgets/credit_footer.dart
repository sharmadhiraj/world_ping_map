import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const _links = <String, String>{
  "Source on GitHub": "https://github.com/sharmadhiraj/world_ping_map",
  "Made by Dhiraj Sharma": "https://sharmadhiraj.com/",
};

class CreditFooter extends StatelessWidget {
  const CreditFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final MapEntry(key: label, value: url) in _links.entries)
          Semantics(
            link: true,
            child: TextButton(
              onPressed: () => launchUrl(Uri.parse(url)),
              child: Text(label),
            ),
          ),
      ],
    );
  }
}

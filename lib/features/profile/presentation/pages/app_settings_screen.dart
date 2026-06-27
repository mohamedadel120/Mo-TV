import 'package:flutter/material.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = sl<AppLocaleController>().value;
  }

  Future<void> _selectLanguage(String code) async {
    await sl<AppLocaleController>().setLanguage(code);
    setState(() {
      _selectedLanguage = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          l10n.appSettings,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(
              l10n.contentLanguage,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.contentLanguageHint,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          RadioGroup<String>(
            groupValue: _selectedLanguage,
            onChanged: (value) => _selectLanguage(value!),
            child: const Column(
              children: [
                RadioListTile<String>(
                  value: 'en',
                  activeColor: Color(0xFFE50914),
                  title: Text('English', style: TextStyle(color: Colors.white)),
                ),
                RadioListTile<String>(
                  value: 'ar',
                  activeColor: Color(0xFFE50914),
                  title: Text('العربية (Arabic)', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

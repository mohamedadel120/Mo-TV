import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mo_tv/core/services/auth_service.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/profile/presentation/pages/about_screen.dart';
import 'package:mo_tv/features/profile/presentation/pages/app_settings_screen.dart';
import 'package:mo_tv/features/profile/presentation/pages/sign_in_screen.dart';
import 'package:mo_tv/features/profile/presentation/pages/watch_history_screen.dart';
import 'package:mo_tv/features/profile/presentation/pages/watchlist_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[950],
        title: Text(l10n.signOut, style: const TextStyle(color: Colors.white)),
        content: Text(l10n.signOutConfirm, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel, style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut, style: const TextStyle(color: Color(0xFFE50914))),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await sl<AuthService>().signOut();
    }
  }

  Widget _buildAccountHeader(BuildContext context, User? user) {
    final l10n = AppLocalizations.of(context)!;
    if (user == null) {
      return InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFE50914),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.signInToSyncTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.signInToSyncHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFFE50914),
          backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
          child: user.photoURL == null
              ? const Icon(Icons.person, size: 60, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          user.email ?? user.displayName ?? l10n.userProfile,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _signOut(context),
          icon: const Icon(Icons.logout, color: Colors.grey, size: 18),
          label: Text(l10n.signOut, style: const TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          l10n.myProfile,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 40),
          StreamBuilder<User?>(
            stream: sl<AuthService>().authStateChanges,
            initialData: sl<AuthService>().currentUser,
            builder: (context, snapshot) => _buildAccountHeader(context, snapshot.data),
          ),
          const SizedBox(height: 40),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.white),
            title: Text(l10n.watchHistory, style: const TextStyle(color: Colors.white)),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WatchHistoryScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border, color: Colors.white),
            title: Text(l10n.myList, style: const TextStyle(color: Colors.white)),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WatchlistScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white),
            title: Text(l10n.appSettings, style: const TextStyle(color: Colors.white)),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.white),
            title: Text(l10n.about, style: const TextStyle(color: Colors.white)),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

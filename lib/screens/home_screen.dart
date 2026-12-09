import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'play_screen.dart';
import 'profile_screen.dart';
import 'offline_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  final pages = const [PlayScreen(), OfflineScreen(), ProfileScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ChessArena'), actions: [
      IconButton(onPressed: () => AuthService().signOut(), icon: const Icon(Icons.logout)),
    ]),
    body: pages[index],
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.public), label: 'Online'),
        NavigationDestination(icon: Icon(Icons.wifi_off), label: 'Offline'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
      ],
    ),
  );
}

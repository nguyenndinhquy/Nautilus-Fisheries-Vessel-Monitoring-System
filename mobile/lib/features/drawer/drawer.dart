import 'package:flutter/material.dart';
import 'package:quanlytauca/features/drawer/account/account_screen.dart';
import 'package:quanlytauca/features/drawer/settings/settings_screen.dart';
import 'package:quanlytauca/features/drawer/help/help_screen.dart';
import 'package:quanlytauca/features/vessel_manage/dashboard/dashboard_page.dart';
import 'package:quanlytauca/features/vessel_manage/crew/crew_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/auth/presentation/cubit/signin_cubit.dart';
import 'package:quanlytauca/features/auth/presentation/screens/signin_screen.dart';

class AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const UserAccountsDrawerHeader(
            accountName: Text("Thuyền trưởng"),
            accountEmail: Text("captain@example.com"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 60, color: Colors.blue),
            ),
            decoration: BoxDecoration(color: Colors.blue),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Tài khoản'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_boat),
            title: const Text('Tàu cá'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const VesselDashboardPage(
                    vesselId: 'default_vessel',
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.group),
            title: const Text('Thuyền viên'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CrewManagementPage(vesselId: 'default_vessel'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Cài đặt'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Trợ giúp'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HelpScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Đăng xuất'),
            onTap: () {
              context.read<SigninCubit>().signOut();
            },
          ),
        ],
      ),
    );
  }
}

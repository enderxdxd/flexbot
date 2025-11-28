import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Tem certeza que deseja sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().signOut();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _handleChangePassword(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.changePassword),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Nova senha',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Digite a nova senha';
              }
              if (!Helpers.isValidPassword(value)) {
                return 'Senha deve ter no mínimo 6 caracteres';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Alterar'),
          ),
        ],
      ),
    );

    if (result != true || !context.mounted) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.updatePassword(passwordController.text);

    if (!context.mounted) return;

    if (success) {
      Helpers.showSnackBar(context, 'Senha alterada com sucesso!');
    } else {
      Helpers.showSnackBar(
        context,
        authProvider.error ?? AppStrings.errorGeneric,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          // User Info Header
          Container(
            padding: const EdgeInsets.all(24),
            color: AppConstants.primaryColor.withOpacity(0.1),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppConstants.primaryColor,
                  child: user.photoUrl != null
                      ? ClipOval(
                          child: Image.network(
                            user.photoUrl!,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildInitials(user.name),
                          ),
                        )
                      : _buildInitials(user.name),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    user.role.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: AppConstants.primaryColor,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Settings
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text(AppStrings.changePassword),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _handleChangePassword(context),
          ),

          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text(AppStrings.notifications),
            trailing: Switch(
              value: true,
              onChanged: (value) {
                // TODO: Implement notification settings
              },
            ),
          ),

          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text(AppStrings.darkMode),
            trailing: Switch(
              value: false,
              onChanged: (value) {
                // TODO: Implement dark mode
              },
            ),
          ),

          const Divider(),

          // Status
          ListTile(
            leading: Icon(
              Icons.circle,
              color: user.isOnline ? Colors.green : Colors.grey,
              size: 16,
            ),
            title: Text(user.isOnline ? AppStrings.online : AppStrings.offline),
            subtitle: user.lastSeen != null
                ? Text('Último acesso: ${Helpers.timeAgo(user.lastSeen!)}')
                : null,
          ),

          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              AppStrings.logout,
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => _handleLogout(context),
          ),

          const SizedBox(height: 24),

          // App Version
          Center(
            child: Text(
              'ChatBotFlex v1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInitials(String name) {
    return Text(
      Helpers.getInitials(name),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 40,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

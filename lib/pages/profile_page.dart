import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sabores_do_campo/app_routes.dart';
import 'package:sabores_do_campo/services/autenticacao_servico.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AutenticacaoServico _authService = AutenticacaoServico();
  final User? _user = FirebaseAuth.instance.currentUser;

  Future<void> _signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      await _authService.deslogar();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao sair: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: colorScheme.onSurface.withAlpha(26),
                      child: Icon(
                        Icons.person_outline,
                        size: 30,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _user?.displayName ?? 'Usuário',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _user?.email ?? 'email@exemplo.com',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withAlpha(200),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _buildProfileOption(
                context,
                icon: Icons.person_pin_outlined,
                title: 'Dados da Conta',
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.profileEditPage);
                },
              ),
              _buildProfileOption(
                context,
                icon: Icons.location_on_outlined,
                title: 'Endereços',
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.addresses);
                },
              ),
              _buildProfileOption(
                context,
                icon: Icons.receipt_long_outlined,
                title: 'Meus Pedidos',
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.orders);
                },
              ),

              const Divider(height: 32, thickness: 0.5, color: Colors.grey),

              _buildProfileOption(
                context,
                icon: Icons.logout_outlined,
                title: 'Sair',
                onTap: _signOut,
                color: colorScheme.error,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final optionColor = color ?? Theme.of(context).colorScheme.onSurface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          child: Row(
            children: [
              Icon(icon, color: Colors.grey[500], size: 26),
              const SizedBox(width: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: optionColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: optionColor.withAlpha(26),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

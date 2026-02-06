import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  PackageInfo _packageInfo = PackageInfo(
    appName: 'Unknown',
    packageName: 'Unknown',
    version: 'Unknown',
    buildNumber: 'Unknown',
    buildSignature: 'Unknown',
    installerStore: 'Unknown',
  );

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre'), centerTitle: true),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const .all(24.0),
            children: [
              const SizedBox(height: 32),
              _buildHeader(theme),
              const SizedBox(height: 48),
              _buildInfoSection(theme, isDesktop),
              const SizedBox(height: 48),
              _buildFooter(theme),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: .1),
            shape: .circle,
          ),
          child: Icon(
            Icons.connect_without_contact,
            size: 50,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Conectados',
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: .bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Versão ${_packageInfo.version}',
          style: GoogleFonts.rubik(
            fontSize: 16,
            color: theme.colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(ThemeData theme, bool isDesktop) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktop) {
          return Row(
            spacing: 16,
            crossAxisAlignment: .start,
            children: [
              Expanded(child: _buildSystemInfoCard(theme)),
              Expanded(child: _buildTechnicalDetailsCard(theme)),
            ],
          );
        } else {
          return Column(
            spacing: 16,
            children: [
              _buildSystemInfoCard(theme),
              _buildTechnicalDetailsCard(theme),
            ],
          );
        }
      },
    );
  }

  Widget _buildSystemInfoCard(ThemeData theme) {
    return _buildCard(
      theme,
      title: 'Informações do Sistema',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('Versão', _packageInfo.version),
        _buildInfoRow('Build Number', _packageInfo.buildNumber),
        _buildInfoRow('Pacote', _packageInfo.packageName),
      ],
    );
  }

  Widget _buildTechnicalDetailsCard(ThemeData theme) {
    return _buildCard(
      theme,
      title: 'Detalhes Técnicos',
      icon: Icons.code,
      children: [
        _buildInfoRow(
          'Plataforma',
          kIsWeb ? 'WEB' : defaultTargetPlatform.name.toUpperCase(),
        ),

        _buildInfoRow(
          'SDK Flutter',
          '3.10.0+',
        ), // Static as per pubspec, or could be dynamic if checking manually
        _buildInfoRow('Desenolvido por', 'Davi Onofre'),
      ],
    );
  }

  Widget _buildCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const .all(20.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: .w600),
                ),
              ],
            ),
            const Divider(height: 32),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const .only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: .right,
              style: const TextStyle(fontWeight: .w600),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    final currentYear = DateTime.now().year;
    return Column(
      children: [
        const Icon(Icons.flutter_dash, color: Colors.grey, size: 32),
        const SizedBox(height: 16),
        Text(
          '© $currentYear Projeto Conectados',
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
        Text(
          'Todos os direitos reservados',
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }
}

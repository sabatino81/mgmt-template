import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ImpostazioniPage extends ConsumerStatefulWidget {
  const ImpostazioniPage({super.key});

  @override
  ConsumerState<ImpostazioniPage> createState() => _ImpostazioniPageState();
}

class _ImpostazioniPageState extends ConsumerState<ImpostazioniPage> {
  String _selectedLanguage = 'IT';
  bool _notifyOrto = true;
  bool _notifyDocuments = true;
  bool _notifyMonthly = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Impostazioni',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Configura le tue preferenze',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),

            // Language selector
            _SettingsSection(
              title: 'Lingua',
              icon: Icons.language,
              child: Wrap(
                spacing: 8,
                children: [
                  _LanguageChip(
                    code: 'IT',
                    label: 'Italiano',
                    selected: _selectedLanguage == 'IT',
                    onTap: () => setState(() => _selectedLanguage = 'IT'),
                  ),
                  _LanguageChip(
                    code: 'EN',
                    label: 'English',
                    selected: _selectedLanguage == 'EN',
                    onTap: () => setState(() => _selectedLanguage = 'EN'),
                  ),
                  _LanguageChip(
                    code: 'FR',
                    label: 'Fran\u00E7ais',
                    selected: _selectedLanguage == 'FR',
                    onTap: () => setState(() => _selectedLanguage = 'FR'),
                  ),
                  _LanguageChip(
                    code: 'DE',
                    label: 'Deutsch',
                    selected: _selectedLanguage == 'DE',
                    onTap: () => setState(() => _selectedLanguage = 'DE'),
                  ),
                  _LanguageChip(
                    code: 'ES',
                    label: 'Espa\u00F1ol',
                    selected: _selectedLanguage == 'ES',
                    onTap: () => setState(() => _selectedLanguage = 'ES'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notifications
            _SettingsSection(
              title: 'Notifiche',
              icon: Icons.notifications,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Aggiornamenti Orto'),
                    subtitle: const Text(
                        'Foto dal campo, stato raccolto, meteo'),
                    value: _notifyOrto,
                    onChanged: (v) => setState(() => _notifyOrto = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Nuovi Documenti'),
                    subtitle: const Text(
                        'Quando vengono caricati nuovi documenti in data room'),
                    value: _notifyDocuments,
                    onChanged: (v) => setState(() => _notifyDocuments = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Monthly Update'),
                    subtitle: const Text(
                        'Report mensile del board e KPI'),
                    value: _notifyMonthly,
                    onChanged: (v) => setState(() => _notifyMonthly = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Account
            _SettingsSection(
              title: 'Account',
              icon: Icons.person,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(Icons.person, color: colorScheme.primary),
                    ),
                    title: const Text('investor@company.com'),
                    subtitle: const Text('Investor - Pre-Seed Round'),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: const Text('investor@company.com'),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('Modifica'),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock),
                    title: const Text('Password'),
                    subtitle: const Text('Ultima modifica: 15 Gen 2026'),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('Cambia'),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.security),
                    title: const Text('Autenticazione a 2 fattori'),
                    subtitle: const Text('Attiva'),
                    trailing: Switch(
                      value: true,
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Support
            _SettingsSection(
              title: 'Supporto',
              icon: Icons.help,
              child: Card(
                elevation: 0,
                color: colorScheme.primaryContainer.withAlpha(40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.headset_mic, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Investor Relations',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ContactRow(
                        icon: Icons.email,
                        label: 'ir@company.com',
                      ),
                      const SizedBox(height: 6),
                      _ContactRow(
                        icon: Icons.phone,
                        label: '+39 081 123 4567',
                      ),
                      const SizedBox(height: 6),
                      _ContactRow(
                        icon: Icons.schedule,
                        label: 'Lun-Ven 9:00-18:00 CET',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.chat),
                          label: const Text('Contatta il Team'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // App info
            Center(
              child: Column(
                children: [
                  Text(
                    'MGMT Template v1.0.0',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Investor Relations Portal',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text('$code - $label'),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
      checkmarkColor: colorScheme.primary,
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

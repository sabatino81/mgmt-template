import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/rbac/access_level.dart';

// ── Models ──

class Invitation {
  Invitation({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
  });

  factory Invitation.fromRow(Map<String, dynamic> row) => Invitation(
        id: row['id'] as String,
        email: row['email'] as String,
        role: row['role'] as String,
        status: row['status'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        acceptedAt: row['accepted_at'] != null
            ? DateTime.parse(row['accepted_at'] as String)
            : null,
      );

  final String id;
  final String email;
  final String role;
  final String status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
}

// ── Providers ──

final invitationsProvider =
    FutureProvider.autoDispose<List<Invitation>>((ref) async {
  final rows = await Supabase.instance.client
      .from('invitations')
      .select()
      .order('created_at', ascending: false);
  return (rows as List).map((r) => Invitation.fromRow(r as Map<String, dynamic>)).toList();
});

// ── Page ──

class InvitaPage extends ConsumerStatefulWidget {
  const InvitaPage({super.key});

  @override
  ConsumerState<InvitaPage> createState() => _InvitaPageState();
}

class _InvitaPageState extends ConsumerState<InvitaPage> {
  final _emailController = TextEditingController();
  String _selectedRole = AppRole.investor;
  bool _sending = false;

  static const _accent = Color(0xFF2D6A4F);
  static final _df = DateFormat('dd/MM/yyyy HH:mm');

  static const _roleLabels = <String, String>{
    AppRole.admin: 'Admin',
    AppRole.team: 'Team',
    AppRole.investor: 'Investor',
    AppRole.advisor: 'Advisor',
    AppRole.financialAdvisor: 'Financial Advisor',
    AppRole.auditor: 'Auditor',
    AppRole.partner: 'Partner',
    AppRole.guest: 'Guest',
  };

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendInvite() async {
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inserisci un\'email valida')),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      await Supabase.instance.client.from('invitations').insert({
        'email': email,
        'role': _selectedRole,
        'invited_by': Supabase.instance.client.auth.currentUser?.id,
      });
      _emailController.clear();
      ref.invalidate(invitationsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invito inviato a $email come ${_roleLabels[_selectedRole]}'),
            backgroundColor: _accent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _revokeInvite(Invitation inv) async {
    try {
      await Supabase.instance.client
          .from('invitations')
          .update({'status': 'revoked'})
          .eq('id', inv.id);
      ref.invalidate(invitationsProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final invAsync = ref.watch(invitationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Invite Form ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _accent.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_add_rounded, color: _accent, size: 22),
                      const SizedBox(width: 8),
                      Text('Nuovo Invito',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1B4332))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            hintText: 'nome@esempio.com',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('invita_role_dropdown'),
                          value: _selectedRole,
                          decoration: InputDecoration(
                            labelText: 'Ruolo',
                            prefixIcon: const Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          items: _roleLabels.entries
                              .where((e) => e.key != AppRole.admin && e.key != AppRole.guest)
                              .map((e) => DropdownMenuItem(
                                  value: e.key, child: Text(e.value)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedRole = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _sending ? null : _sendInvite,
                        icon: _sending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Invia'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Invitations List ──
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _accent.withValues(alpha: 0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      children: [
                        Icon(Icons.mail_outline_rounded,
                            color: _accent, size: 20),
                        const SizedBox(width: 8),
                        Text('Inviti Inviati',
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1B4332))),
                        const Spacer(),
                        IconButton(
                          onPressed: () =>
                              ref.invalidate(invitationsProvider),
                          icon: const Icon(Icons.refresh, size: 20),
                          tooltip: 'Aggiorna',
                        ),
                      ],
                    ),
                  ),
                  Container(
                      height: 1,
                      color: _accent.withValues(alpha: 0.08)),
                  invAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Errore: $e',
                          style: TextStyle(color: Colors.red[400])),
                    ),
                    data: (invitations) {
                      if (invitations.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.mail_outline,
                                    size: 48, color: Colors.grey[300]),
                                const SizedBox(height: 8),
                                Text('Nessun invito inviato',
                                    style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14)),
                              ],
                            ),
                          ),
                        );
                      }
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: WidgetStatePropertyAll(
                            _accent.withValues(alpha: 0.04),
                          ),
                          columns: const [
                            DataColumn(label: Text('Email')),
                            DataColumn(label: Text('Ruolo')),
                            DataColumn(label: Text('Inviato il')),
                            DataColumn(label: Text('Stato')),
                            DataColumn(label: Text('Azioni')),
                          ],
                          rows: invitations.map((inv) {
                            return DataRow(cells: [
                              DataCell(Text(inv.email,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600))),
                              DataCell(_RoleBadge(
                                  role: inv.role, labels: _roleLabels)),
                              DataCell(Text(_df.format(inv.createdAt),
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600]))),
                              DataCell(
                                  _StatusBadge(status: inv.status)),
                              DataCell(
                                inv.status == 'pending'
                                    ? TextButton.icon(
                                        onPressed: () =>
                                            _revokeInvite(inv),
                                        icon: Icon(Icons.close,
                                            size: 14,
                                            color: Colors.red[400]),
                                        label: Text('Revoca',
                                            style: TextStyle(
                                                color: Colors.red[400],
                                                fontSize: 12)),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ]);
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper Widgets ──

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'pending' => ('In attesa', const Color(0xFFFF9800)),
      'accepted' => ('Accettato', const Color(0xFF4CAF50)),
      'expired' => ('Scaduto', const Color(0xFF9E9E9E)),
      'revoked' => ('Revocato', const Color(0xFFF44336)),
      _ => (status, const Color(0xFF9E9E9E)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role, required this.labels});
  final String role;
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF2D6A4F).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(labels[role] ?? role,
          style: const TextStyle(
              color: Color(0xFF2D6A4F),
              fontSize: 11,
              fontWeight: FontWeight.w700)),
    );
  }
}

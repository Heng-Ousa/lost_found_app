import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';
import '../../../core/validators/form_validator.dart';
import '../../auth/presentation/widgets/password_field.dart';

enum SecurityAction {
  changePassword(Icons.lock_outline, LocaleKeys.changePassword),
  deleteAccount(Icons.delete_outline, LocaleKeys.deleteAccount);

  const SecurityAction(this.icon, this.label);
  final IconData icon;
  final String label;
  String get title => label.tr;
}

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key, required this.action});

  final SecurityAction action;

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();
  final _hideCurrent = true.obs;
  final _hideNew = true.obs;
  final _hideConfirmation = true.obs;
  bool _acknowledged = false;
  bool _submitted = false;
  bool _complete = false;

  bool get _deleting => widget.action == SecurityAction.deleteAccount;

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirmation.dispose();
    _hideCurrent.close();
    _hideNew.close();
    _hideConfirmation.close();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_form.currentState!.validate() || (_deleting && !_acknowledged)) {
      return;
    }
    if (_deleting) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(LocaleKeys.confirmDeletion.tr),
          content: Text(LocaleKeys.finalDeletion.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(LocaleKeys.keepAccount.tr),
            ),
            FilledButton(
              style: _dangerStyle(context),
              onPressed: () => Navigator.pop(context, true),
              child: Text(LocaleKeys.deleteAccount.tr),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    _current.clear();
    _newPassword.clear();
    _confirmation.clear();
    setState(() => _complete = true);
  }

  ButtonStyle _dangerStyle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: colors.error,
      foregroundColor: colors.onError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.action.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Align(
              alignment: _complete ? Alignment.center : Alignment.centerLeft,
              child: CircleAvatar(
                radius: 32,
                backgroundColor: _deleting && !_complete
                    ? colors.errorContainer
                    : colors.primaryContainer,
                foregroundColor: _deleting && !_complete
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
                child: Icon(
                  _complete ? Icons.check_rounded : widget.action.icon,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_complete) ...[
              Text(
                (_deleting
                        ? LocaleKeys.deletionPreviewDone
                        : LocaleKeys.passwordPreviewDone)
                    .tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                (_deleting
                        ? LocaleKeys.accountUnchanged
                        : LocaleKeys.passwordUnchanged)
                    .tr,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(LocaleKeys.backToSettings.tr),
              ),
            ] else ...[
              Text(
                (_deleting
                        ? LocaleKeys.beforeDeletion
                        : LocaleKeys.securityIntro)
                    .tr,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                (_deleting ? LocaleKeys.deletionLoss : LocaleKeys.securityHint)
                    .tr,
              ),
              const SizedBox(height: 12),
              Text(
                LocaleKeys.securityPreview.tr,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Form(
                key: _form,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  children: [
                    PasswordField(
                      controller: _current,
                      obscure: _hideCurrent,
                      label: LocaleKeys.currentPassword.tr,
                      validator: FormValidator.loginPassword,
                    ),
                    if (!_deleting) ...[
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _newPassword,
                        obscure: _hideNew,
                        label: LocaleKeys.newPassword.tr,
                        validator: (value) =>
                            FormValidator.password(value) ??
                            (value == _current.text
                                ? LocaleKeys.passwordReused.tr
                                : null),
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _confirmation,
                        obscure: _hideConfirmation,
                        label: LocaleKeys.confirmPassword.tr,
                        validator: (value) =>
                            FormValidator.loginPassword(value) ??
                            (value != _newPassword.text
                                ? LocaleKeys.passwordMismatch.tr
                                : null),
                      ),
                    ],
                  ],
                ),
              ),
              if (_deleting) ...[
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _acknowledged,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(LocaleKeys.deletionConsent.tr),
                  onChanged: (value) =>
                      setState(() => _acknowledged = value == true),
                ),
                if (_submitted && !_acknowledged)
                  Text(
                    LocaleKeys.consentRequired.tr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                    ),
                  ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                style: _deleting ? _dangerStyle(context) : null,
                child: Text(
                  (_deleting
                          ? LocaleKeys.deleteAccount
                          : LocaleKeys.savePassword)
                      .tr,
                ),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(LocaleKeys.securityCancel.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

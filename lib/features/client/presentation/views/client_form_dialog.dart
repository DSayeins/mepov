import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:uuid/uuid.dart';

/// Création ou modification d'un client. Retourne le client envoyé au [ClientBloc] (null si annulé) ;
/// son enregistrement est confirmé par `ClientOperationSuccess`.
class ClientFormDialog extends StatefulWidget {
  const ClientFormDialog({super.key, this.client});

  final Client? client;

  static Future<Client?> show(BuildContext context, {Client? client}) {
    return showDialog<Client>(
      // Formulaire : un clic à côté ne ferme pas (saisie perdue) ; Échap non plus, seul Annuler ferme.
      barrierDismissible: false,
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ClientBloc>(),
        child: ClientFormDialog(client: client),
      ),
    );
  }

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  bool get _isEdit => widget.client != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.client?.name);
    _phone = TextEditingController(text: widget.client?.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final client = Client(
      id: Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      createdAt: DateTime.now(),
    );

    final saved = _isEdit ? widget.client!.copyWith(name: client.name, phone: client.phone) : client;
    context.read<ClientBloc>().add(_isEdit ? UpdateClientRequested(saved) : CreateClientRequested(saved));

    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 440,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isEdit ? AppTexts.edit : AppTexts.clientNew, style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xs),
                Text(_isEdit ? AppTexts.clientEditSubtitle : AppTexts.clientAddSubtitle, style: AppTextStyles.bodySm),
                const SizedBox(height: AppSpacing.xxl),
                AppFormField(
                  controller: _name,
                  label: AppTexts.clientName,
                  hint: 'Ex : Mamadou Diallo',
                  autofocus: true,
                  validator: (v) => v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _phone,
                  label: AppTexts.clientPhone,
                  hint: 'Ex : 77 000 00 00',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [PhoneInputFormatter()],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(onPressed: _submit, child: Text(_isEdit ? AppTexts.save : AppTexts.add)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

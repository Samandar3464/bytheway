import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/count_field.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/driver_verification.dart';
import 'driver_view_model.dart';
import 'photo_field.dart';

class DriverForm extends ConsumerStatefulWidget {
  const DriverForm({this.vehicle, super.key});

  /// Rad etilgan arizadagi mashina, qayta yozmaslik uchun.
  final Vehicle? vehicle;

  @override
  ConsumerState<DriverForm> createState() => _DriverFormState();
}

class _DriverFormState extends ConsumerState<DriverForm> {
  static const _maxSeats = 8;
  static const _defaultSeats = 4;
  static final _platePattern = RegExp(r'^[0-9A-Za-z][0-9A-Za-z -]{3,14}$');

  final _form = GlobalKey<FormState>();
  late final _model = TextEditingController(text: widget.vehicle?.model);
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late final _color = TextEditingController(text: widget.vehicle?.color);
  late int _seats = widget.vehicle?.seats ?? _defaultSeats;
  String? _licensePath;
  String? _registrationPath;
  bool _submitting = false;

  @override
  void dispose() {
    _model.dispose();
    _plate.dispose();
    _color.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _form.currentState!;
    if (!form.validate()) return;
    form.save();
    setState(() => _submitting = true);
    try {
      await ref.read(driverProvider.notifier).submit(_application());
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  DriverApplication _application() => DriverApplication(
    vehicle: Vehicle(
      model: _model.text.trim(),
      plate: _plate.text.trim(),
      color: _color.text.trim(),
      seats: _seats,
    ),
    driverLicensePath: _licensePath!,
    vehicleRegistrationPath: _registrationPath!,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        spacing: AppSpacing.medium,
        children: [
          _textField(
            _model,
            l10n.vehicleModel,
            hint: l10n.vehicleModelHint,
            maxLength: 60,
          ),
          _textField(
            _plate,
            l10n.vehiclePlate,
            hint: '01 A 123 BC',
            maxLength: 15,
            capitalization: TextCapitalization.characters,
            validator: (value) =>
                _platePattern.hasMatch(value) ? null : l10n.plateInvalid,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.small,
            children: [
              Expanded(
                child: _textField(_color, l10n.vehicleColor, maxLength: 30),
              ),
              Expanded(
                child: CountField(
                  label: l10n.vehicleSeats,
                  value: _seats,
                  max: _maxSeats,
                  onChanged: (seats) => _seats = seats,
                ),
              ),
            ],
          ),
          PhotoField(
            label: l10n.driverLicense,
            onSaved: (path) => _licensePath = path,
          ),
          PhotoField(
            label: l10n.vehicleRegistration,
            onSaved: (path) => _registrationPath = path,
          ),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(l10n.submit),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    required int maxLength,
    String? hint,
    TextCapitalization capitalization = TextCapitalization.sentences,
    String? Function(String value)? validator,
  }) {
    final l10n = AppLocalizations.of(context);
    return LabeledField(
      label: label,
      child: TextFormField(
        controller: controller,
        maxLength: maxLength,
        textCapitalization: capitalization,
        decoration: InputDecoration(hintText: hint, counterText: ''),
        validator: (value) {
          final text = value!.trim();
          return text.isEmpty ? l10n.fieldRequired : validator?.call(text);
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/vehicle.dart';
import '../providers/vehicle_provider.dart';

class VehicleScreen extends StatefulWidget {
  final void Function(String) go;
  final Vehicle? vehicle;

  const VehicleScreen({super.key, required this.go, this.vehicle});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _makeCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _plateCtrl;
  late final TextEditingController _vinCtrl;
  late final TextEditingController _mileageCtrl;
  bool _saving = false;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _makeCtrl = TextEditingController(text: v?.make ?? '');
    _modelCtrl = TextEditingController(text: v?.model ?? '');
    _yearCtrl = TextEditingController(text: v?.year.toString() ?? '');
    _plateCtrl = TextEditingController(text: v?.licensePlate ?? '');
    _vinCtrl = TextEditingController(text: v?.vin ?? '');
    _mileageCtrl = TextEditingController(text: v?.mileage.toString() ?? '');
  }

  @override
  void dispose() {
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _plateCtrl.dispose();
    _vinCtrl.dispose();
    _mileageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final vp = context.read<VehicleProvider>();
    final id = widget.vehicle?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

    await vp.addVehicle(Vehicle(
      id: id,
      make: _makeCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      year: int.parse(_yearCtrl.text.trim()),
      licensePlate: _plateCtrl.text.trim().toUpperCase(),
      mileage: int.tryParse(_mileageCtrl.text.trim()) ?? 0,
      vin: _vinCtrl.text.trim().isNotEmpty ? _vinCtrl.text.trim() : null,
    ));

    if (mounted) widget.go('fleet');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier le véhicule' : 'Ajouter un véhicule',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => widget.go('fleet'),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Enregistrer', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionHeader('INFORMATIONS VÉHICULE'),
            const SizedBox(height: 8),
            _textField('Marque', _makeCtrl, 'Ex: Toyota', validator: true),
            const SizedBox(height: 12),
            _textField('Modèle', _modelCtrl, 'Ex: Corolla', validator: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _textField('Année', _yearCtrl, 'Ex: 2012',
                    validator: true, keyboardType: TextInputType.number,
                    validatorFn: (v) {
                      if (v == null || v.isEmpty) return 'Requis';
                      final y = int.tryParse(v);
                      if (y == null || y < 1980 || y > 2030) return 'Année invalide';
                      return null;
                    }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _textField('Kilométrage', _mileageCtrl, 'Ex: 50000',
                    keyboardType: TextInputType.number,
                    validatorFn: (v) {
                      if (v != null && v.isNotEmpty && (int.tryParse(v) ?? 0) < 0) return 'Invalide';
                      return null;
                    }),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _sectionHeader('IMMATRICULATION'),
            const SizedBox(height: 8),
            _textField('Plaque d\'immatriculation', _plateCtrl, 'Ex: AB-123-CD', validator: true),
            const SizedBox(height: 12),
            _textField('VIN (optionnel)', _vinCtrl, 'Ex: JTDBR32E4CJ012345',
              validatorFn: (v) {
                if (v != null && v.isNotEmpty && v.length < 11) return 'VIN trop court (17 car.)';
                return null;
              }),
            const SizedBox(height: 24),
            _sectionHeader('BOÎTIER OBD-II'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.blanc,
                border: Border.all(color: const Color(0xFFEEEEEE)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.vertL,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(child: Icon(Icons.bluetooth, color: AppColors.vert, size: 20)),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ELM327 v1.5 Bluetooth',
                          style: TextStyle(color: AppColors.noir, fontSize: 12, fontWeight: FontWeight.w600)),
                        Text('Connecté automatiquement',
                          style: TextStyle(color: AppColors.gris, fontSize: 9)),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: AppColors.vert, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_isEditing)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<VehicleProvider>().removeVehicle(widget.vehicle!.id);
                    widget.go('fleet');
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Supprimer ce véhicule', style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rouge,
                    side: const BorderSide(color: AppColors.rouge),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(text,
      style: const TextStyle(
        color: AppColors.vert,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ));
  }

  Widget _textField(String label, TextEditingController ctrl, String hint,
      {bool validator = false, TextInputType keyboardType = TextInputType.text,
       String? Function(String?)? validatorFn}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13, color: AppColors.noir),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 13),
        labelStyle: const TextStyle(color: AppColors.gris, fontSize: 11),
        filled: true,
        fillColor: AppColors.blanc,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.vert, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.rouge),
        ),
      ),
      validator: validatorFn ?? (validator
        ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null
        : null),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field_widget.dart';
import '../../../auth/presentation/widgets/primary_button_widget.dart';
import '../../data/models/address_model.dart';
import '../../data/models/location_model.dart';
import '../providers/checkout_provider.dart';
import '../providers/location_provider.dart';

/// Manage shipping addresses.
///
/// - Checkout picker mode ([manageMode] = false): tapping a card selects it
///   for the current order and pops back.
/// - Account manage mode ([manageMode] = true): tapping does nothing; use the
///   per-card menu to edit / set default / delete.
class AddressScreen extends ConsumerWidget {
  final bool manageMode;

  const AddressScreen({super.key, this.manageMode = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressesProvider);
    final selected = ref.watch(selectedAddressProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(manageMode ? 'Địa chỉ của tôi' : 'Chọn địa chỉ giao hàng'),
      ),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Có lỗi xảy ra: $e'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(addressesProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Chưa có địa chỉ nào.\nBấm "Thêm địa chỉ mới" để bắt đầu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final address = addresses[index];
              final isSelected =
                  address.id == selected?.id ||
                  (selected == null && address.isDefault);
              return _AddressCard(
                address: address,
                selected: !manageMode && isSelected,
                onTap: manageMode
                    ? null
                    : () {
                        ref
                            .read(selectedAddressProvider.notifier)
                            .select(address);
                        context.pop();
                      },
                onSetDefault: address.isDefault
                    ? null
                    : () => _setDefault(context, ref, address.id),
                onEdit: () => _openForm(context, ref, existing: address),
                onDelete: () => _confirmDelete(context, ref, address.id),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: OutlinedButton.icon(
          onPressed: () => _openForm(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Thêm địa chỉ mới'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setDefault(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    try {
      await ref.read(checkoutRepositoryProvider).setDefaultAddress(id);
      ref.invalidate(addressesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa địa chỉ này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(checkoutRepositoryProvider).deleteAddress(id);
      final selected = ref.read(selectedAddressProvider);
      if (selected?.id == id) {
        ref.invalidate(selectedAddressProvider);
      }
      ref.invalidate(addressesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _openForm(
    BuildContext context,
    WidgetRef ref, {
    AddressModel? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _AddressForm(existing: existing),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressCard({
    required this.address,
    required this.selected,
    required this.onTap,
    required this.onSetDefault,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.accent : context.palette.inputFill,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            address.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          address.phone,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.palette.textSecondary,
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Mặc định',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.fullAddress,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.palette.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: context.palette.textSecondary),
              onSelected: (value) {
                switch (value) {
                  case 'default':
                    onSetDefault?.call();
                  case 'edit':
                    onEdit();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (context) => [
                if (onSetDefault != null)
                  const PopupMenuItem(
                    value: 'default',
                    child: Text('Đặt làm mặc định'),
                  ),
                const PopupMenuItem(value: 'edit', child: Text('Sửa')),
                const PopupMenuItem(value: 'delete', child: Text('Xóa')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom-sheet form to add or edit an address.
class _AddressForm extends ConsumerStatefulWidget {
  final AddressModel? existing;

  const _AddressForm({this.existing});

  @override
  ConsumerState<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<_AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _streetController;
  // Province/ward are chosen from the location API dropdowns
  Province? _province;
  String? _ward;
  bool _prefilled = false;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.fullName ?? '');
    _phoneController = TextEditingController(text: e?.phone ?? '');
    _streetController = TextEditingController(text: e?.street ?? '');
    _ward = (e != null && e.ward.isNotEmpty) ? e.ward : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_province == null || _ward == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn tỉnh/thành và phường/xã')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(checkoutRepositoryProvider);
      if (_isEdit) {
        await repo.updateAddress(
          id: widget.existing!.id,
          fullName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          street: _streetController.text.trim(),
          ward: _ward!,
          district: '',
          city: _province!.name,
        );
      } else {
        final address = await repo.createAddress(
          fullName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          street: _streetController.text.trim(),
          ward: _ward!,
          district: '',
          city: _province!.name,
        );
        ref.read(selectedAddressProvider.notifier).select(address);
      }
      ref.invalidate(addressesProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Sửa địa chỉ' : 'Thêm địa chỉ mới',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _nameController,
                label: 'Họ tên người nhận',
                hint: 'Nguyễn Văn A',
                validator: (v) => Validators.notEmpty(v, 'họ tên'),
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _phoneController,
                label: 'Số điện thoại',
                hint: '0912345678',
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || !RegExp(r'^0\d{9,10}$').hasMatch(v.trim())) {
                    return 'Số điện thoại không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _streetController,
                label: 'Số nhà, tên đường',
                hint: 'nhập địa điểm chính xác',
                validator: (v) => Validators.notEmpty(v, 'địa chỉ'),
              ),
              const SizedBox(height: 14),
              _buildProvinceField(),
              const SizedBox(height: 14),
              _buildWardField(),
              const SizedBox(height: 20),
              PrimaryButton(
                label: _isEdit ? 'Cập nhật' : 'Lưu địa chỉ',
                isLoading: _saving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProvinceField() {
    final provincesAsync = ref.watch(provincesProvider);
    return provincesAsync.when(
      loading: () => _loadingField('Tỉnh/Thành phố'),
      error: (e, _) => _errorField(
        'Không tải được tỉnh/thành',
        () => ref.invalidate(provincesProvider),
      ),
      data: (provinces) {
        // On edit, preselect the province matching the saved city name (once)
        if (_isEdit && !_prefilled) {
          _prefilled = true;
          final match = provinces.where((p) => p.name == widget.existing!.city);
          if (match.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _province = match.first);
            });
          }
        }
        return DropdownMenu<int>(
          key: ValueKey('province_${_province?.code}'),
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 320,
          label: const Text('Tỉnh/Thành phố'),
          initialSelection: _province?.code,
          dropdownMenuEntries: provinces
              .map((p) => DropdownMenuEntry(value: p.code, label: p.name))
              .toList(),
          onSelected: (code) {
            if (code == null) return;
            setState(() {
              _province = provinces.firstWhere((p) => p.code == code);
              _ward = null;
            });
          },
        );
      },
    );
  }

  Widget _buildWardField() {
    if (_province == null) {
      return _disabledField('Phường/Xã', 'Chọn tỉnh/thành trước');
    }
    final wardsAsync = ref.watch(wardsProvider(_province!.code));
    return wardsAsync.when(
      loading: () => _loadingField('Phường/Xã'),
      error: (e, _) => _errorField(
        'Không tải được phường/xã',
        () => ref.invalidate(wardsProvider(_province!.code)),
      ),
      data: (wards) {
        final names = wards.map((w) => w.name).toSet();
        final initial = (_ward != null && names.contains(_ward)) ? _ward : null;
        return DropdownMenu<String>(
          key: ValueKey('ward_${_province!.code}_$initial'),
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 320,
          label: const Text('Phường/Xã'),
          initialSelection: initial,
          dropdownMenuEntries: wards
              .map((w) => DropdownMenuEntry(value: w.name, label: w.name))
              .toList(),
          onSelected: (name) => setState(() => _ward = name),
        );
      },
    );
  }

  Widget _fieldShell(String label, Widget child) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
  }

  Widget _loadingField(String label) => _fieldShell(
    label,
    const SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );

  Widget _disabledField(String label, String hint) => _fieldShell(
    label,
    Text(hint, style: const TextStyle(color: AppColors.textSecondary)),
  );

  Widget _errorField(String message, VoidCallback onRetry) {
    return Row(
      children: [
        Expanded(
          child: Text(message, style: const TextStyle(color: AppColors.error)),
        ),
        TextButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../providers/coffee_supply_provider.dart';
import '../services/device_feature_service.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/failure_banner.dart';
import '../widgets/quantity_stepper.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _isCheckingOut = false;
  bool _isFetchingLocation = false;
  bool _isPickingImage = false;
  String _locationLabel = '';
  String? _locationNotice;
  bool _locationNoticeIsError = false;
  String _attachmentName = '';
  String? _attachmentNotice;
  bool _attachmentNoticeIsError = false;

  @override
  void dispose() {
    _recipientController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isFetchingLocation = true;
      _locationNotice = null;
    });

    final deviceService = context.read<DeviceFeatureService>();
    final result = await deviceService.getCurrentLocation();
    if (!mounted) return;

    setState(() {
      _isFetchingLocation = false;
      _locationNotice = result.message;
      _locationNoticeIsError = !result.isSuccess;
      if (result.isSuccess) {
        _locationLabel = result.formattedCoordinates;
        if (_addressController.text.trim().isEmpty) {
          _addressController.text =
              'Titik pengiriman GPS: ${result.formattedCoordinates}';
        }
      }
    });
  }

  Future<void> _pickAttachment(ImageSource source) async {
    setState(() {
      _isPickingImage = true;
      _attachmentNotice = null;
    });

    final deviceService = context.read<DeviceFeatureService>();
    final result = await deviceService.pickOrderAttachment(source: source);
    if (!mounted) return;

    setState(() {
      _isPickingImage = false;
      _attachmentNotice = result.message;
      _attachmentNoticeIsError =
          !result.isSuccess && result.status != DeviceFeatureStatus.cancelled;
      if (result.isSuccess && result.fileName != null) {
        _attachmentName = result.fileName!;
      }
    });
  }

  Future<void> _handleCheckout(
    CoffeeSupplyProvider provider,
    AuthProvider auth,
  ) async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }
    final token = auth.session?.token;
    if (token == null || token.isEmpty) return;

    setState(() => _isCheckingOut = true);
    final result = await provider.checkout(
      token: token,
      recipientName: _recipientController.text,
      shippingAddress: _addressController.text,
      notes: _notesController.text,
      locationLabel: _locationLabel,
      attachmentName: _attachmentName,
    );
    if (!mounted) return;
    setState(() => _isCheckingOut = false);

    if (result.isSuccess) {
      _recipientController.clear();
      _addressController.clear();
      _notesController.clear();
      setState(() {
        _locationLabel = '';
        _locationNotice = null;
        _attachmentName = '';
        _attachmentNotice = null;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.savedOffline
                  ? 'Mode offline: Pesanan #${result.order!.id} disimpan lokal & siap disinkronkan.'
                  : 'Pesanan #${result.order!.id} berhasil dikirim ke server!',
            ),
          ),
        );
    }
  }

  Widget _buildNoticeBox(String message, bool isError) {
    final bg = isError ? Colors.orange.shade50 : Colors.green.shade50;
    final border = isError ? Colors.orange.shade300 : Colors.green.shade300;
    final fg = isError ? Colors.orange.shade900 : Colors.green.shade900;
    final icon = isError ? Icons.warning_amber_rounded : Icons.check_circle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeSupplyProvider>();
    final auth = context.watch<AuthProvider>();
    final items = provider.cartItems;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            'Keranjang',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.espressoDark,
            ),
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 56,
                        color: AppTheme.mutedText,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Keranjang masih kosong',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pilih biji kopi atau perlengkapan dari katalog untuk memulai pesanan bisnis Anda.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => provider.setNavIndex(1),
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Buka Katalog'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (provider.lastFailure != null) ...[
                  FailureBanner(
                    failure: provider.lastFailure!,
                    onRelogin: () => auth.logout(reason: provider.lastFailure),
                    onDismiss: provider.clearFailure,
                  ),
                  const SizedBox(height: 12),
                ],
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.roast} · Kemasan ${item.packSizeKg} kg',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppTheme.mutedText,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${formatRupiah(item.product.pricePerKg)} / kg',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: AppTheme.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      provider.removeFromCart(item.key),
                                  icon: const Icon(Icons.close, size: 20),
                                  tooltip: 'Hapus item',
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                QuantityStepper(
                                  valueLabel: '${item.packCount} pak',
                                  onDecrement: () =>
                                      provider.updateCartPackCount(
                                    item.key,
                                    item.packCount - 1,
                                  ),
                                  onIncrement: () =>
                                      provider.updateCartPackCount(
                                    item.key,
                                    item.packCount + 1,
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${item.totalKg} kg',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppTheme.mutedText,
                                      ),
                                    ),
                                    Text(
                                      formatRupiah(item.subtotal),
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.espresso,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Form(
                  key: _formKey,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                color: AppTheme.espresso,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Informasi Pengiriman',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _recipientController,
                            textInputAction: TextInputAction.next,
                            validator: AppValidators.validateRecipient,
                            decoration: const InputDecoration(
                              labelText: 'Nama Bisnis / Penerima *',
                              hintText: 'Contoh: Kedai Kopi Nusantara',
                              prefixIcon: Icon(Icons.storefront_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressController,
                            minLines: 2,
                            maxLines: 3,
                            validator: AppValidators.validateAddress,
                            decoration: const InputDecoration(
                              labelText: 'Alamat Pengiriman *',
                              hintText:
                                  'Contoh: Jl. Melati No. 12, Bandung, Jawa Barat',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _isFetchingLocation
                                    ? null
                                    : _useCurrentLocation,
                                icon: _isFetchingLocation
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.my_location, size: 18),
                                label: const Text('Gunakan Lokasi Saat Ini'),
                              ),
                              if (_locationLabel.isNotEmpty)
                                InputChip(
                                  label: Text('GPS: $_locationLabel'),
                                  onDeleted: () => setState(() {
                                    _locationLabel = '';
                                    _locationNotice = null;
                                  }),
                                ),
                            ],
                          ),
                          if (_locationNotice != null) ...[
                            const SizedBox(height: 8),
                            _buildNoticeBox(
                              _locationNotice!,
                              _locationNoticeIsError,
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            'Lampiran Bukti / Foto Kedai (Opsional)',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _isPickingImage
                                    ? null
                                    : () => _pickAttachment(ImageSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 18,
                                ),
                                label: const Text('Ambil Foto'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _isPickingImage
                                    ? null
                                    : () =>
                                        _pickAttachment(ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 18,
                                ),
                                label: const Text('Pilih Galeri'),
                              ),
                              if (_attachmentName.isNotEmpty)
                                InputChip(
                                  avatar: const Icon(Icons.attachment, size: 16),
                                  label: Text(_attachmentName),
                                  onDeleted: () => setState(() {
                                    _attachmentName = '';
                                    _attachmentNotice = null;
                                  }),
                                ),
                            ],
                          ),
                          if (_attachmentNotice != null) ...[
                            const SizedBox(height: 8),
                            _buildNoticeBox(
                              _attachmentNotice!,
                              _attachmentNoticeIsError,
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _notesController,
                            maxLength: 200,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Catatan (Opsional)',
                              hintText:
                                  'Tulis catatan pengiriman atau permintaan khusus...',
                              prefixIcon: Icon(Icons.note_alt_outlined),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal (${provider.totalCartKg} kg)',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppTheme.mutedText,
                              ),
                            ),
                            Text(
                              formatRupiah(provider.totalCartPrice),
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                formatRupiah(provider.totalCartPrice),
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.espresso,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isCheckingOut
                                ? null
                                : () => _handleCheckout(provider, auth),
                            icon: _isCheckingOut
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                              _isCheckingOut ? 'Memproses...' : 'Checkout',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

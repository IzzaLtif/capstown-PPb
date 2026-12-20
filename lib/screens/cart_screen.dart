import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/coffee_supply_provider.dart';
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

  @override
  void dispose() {
    _recipientController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateRecipient(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Nama bisnis atau penerima wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Minimal 3 karakter.';
    }
    if (!RegExp(r'[a-zA-Z0-9]').hasMatch(trimmed)) {
      return 'Masukkan nama bisnis atau penerima yang valid.';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Alamat pengiriman wajib diisi.';
    }
    if (trimmed.length < 10) {
      return 'Alamat terlalu singkat (minimal 10 karakter).';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(trimmed)) {
      return 'Masukkan alamat pengiriman yang jelas.';
    }
    return null;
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
    );
    if (!mounted) return;
    setState(() => _isCheckingOut = false);

    if (result.isSuccess) {
      _recipientController.clear();
      _addressController.clear();
      _notesController.clear();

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
                            validator: _validateRecipient,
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
                            validator: _validateAddress,
                            decoration: const InputDecoration(
                              labelText: 'Alamat Pengiriman *',
                              hintText:
                                  'Contoh: Jl. Melati No. 12, Bandung, Jawa Barat',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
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

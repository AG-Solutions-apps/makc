import 'package:flutter/material.dart';
import 'package:makc/Model/dc_model.dart';
import 'package:makc/Utils/api_helper.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/shared_pref.dart';

typedef DcDetailFetcher = Future<Map<String, dynamic>> Function(
  int dcId,
  String token,
);
typedef DcStatusUpdater = Future<Map<String, dynamic>> Function(
  int dcId,
  String dcStatus,
  String token,
);

Color dcStatusBg(String status) {
  switch (status.trim().toLowerCase()) {
    case 'accept':
      return const Color(0xFFEFF6FF);
    case 'cancel':
      return const Color(0xFFFEF2F2);
    case 'complete':
      return const Color(0xFFECFDF5);
    default:
      return const Color(0xFFFFFBEB);
  }
}

Color dcStatusFg(String status) {
  switch (status.trim().toLowerCase()) {
    case 'accept':
      return const Color(0xFF1D4ED8);
    case 'cancel':
      return const Color(0xFFB91C1C);
    case 'complete':
      return const Color(0xFF047857);
    default:
      return const Color(0xFFB45309);
  }
}

class DcDetailPage extends StatefulWidget {
  const DcDetailPage({
    super.key,
    required this.dcId,
    this.initialDc,
    this.fetchDcDetail,
    this.showReceivedButton = false,
    this.initiallyReceived = false,
    this.updateDcStatus,
    this.onReceivedSubmitted,
  });

  final int dcId;
  final DcModel? initialDc;
  final DcDetailFetcher? fetchDcDetail;
  final bool showReceivedButton;
  final bool initiallyReceived;
  final DcStatusUpdater? updateDcStatus;
  final VoidCallback? onReceivedSubmitted;

  @override
  State<DcDetailPage> createState() => _DcDetailPageState();
}

class _DcDetailPageState extends State<DcDetailPage> {
  bool _isLoading = true;
  bool _isSubmittingReceived = false;
  late bool _hasSubmittedReceived;
  String? _errorMessage;
  DcDetailModel? _detail;

  Future<void> _markAsReceived() async {
    if (_isSubmittingReceived || _hasSubmittedReceived) return;
    setState(() => _isSubmittingReceived = true);

    try {
      final token = await SharedPref.isLoggedToken() ?? '';
      final res = widget.updateDcStatus != null
          ? await widget.updateDcStatus!(widget.dcId, 'Complete', token)
          : await ApiHelper.apiHelper.updateDcStatus(
              dcId: widget.dcId,
              dcStatus: 'Complete',
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200) {
        setState(() {
          _isSubmittingReceived = false;
          _hasSubmittedReceived = true;
        });
        widget.onReceivedSubmitted?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('DC status updated to Complete'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        setState(() => _isSubmittingReceived = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (res['message'] ?? 'Failed to update DC status').toString(),
            ),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmittingReceived = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _hasSubmittedReceived = widget.initiallyReceived;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final token = await SharedPref.isLoggedToken() ?? '';
    try {
      final res = widget.fetchDcDetail != null
          ? await widget.fetchDcDetail!(widget.dcId, token)
          : await ApiHelper.apiHelper.fetchDcDetail(
              dcId: widget.dcId,
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200 && res['data'] is DcDetailModel) {
        setState(() {
          _detail = res['data'] as DcDetailModel;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              res['message']?.toString() ?? 'Failed to load DC details.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerDc = _detail?.dc ?? widget.initialDc;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        color: const Color(0xff2D3290),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(headerDc),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xff2D3290),
                  ),
                ),
              )
            else if (_errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildErrorState(),
              )
            else if (_detail != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildDcInfoCard(_detail!.dc),
                    const SizedBox(height: 16),
                    Text(
                      'DC Items (${_detail!.subs.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._detail!.subs.map(
                      (sub) => _DcSubItemCard(
                        sub: sub,
                        imageUrl:
                            _detail!.resolveProductImageUrl(sub.productImage),
                      ),
                    ),
                    if (_detail!.subs.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Text(
                          'No DC items found.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showReceivedButton && !_isLoading && _detail != null
          ? SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (_isSubmittingReceived || _hasSubmittedReceived)
                        ? null
                        : _markAsReceived,
                    icon: _isSubmittingReceived
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _hasSubmittedReceived
                                ? Icons.check_circle_rounded
                                : Icons.inventory_rounded,
                            size: 18,
                          ),
                    label: Text(
                      _isSubmittingReceived ? 'Updating...' : 'Received',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE2E8F0),
                      disabledForegroundColor: const Color(0xFF64748B),
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(DcModel? dc) {
    final status =
        _hasSubmittedReceived ? 'Complete' : (dc?.dcStatus ?? 'Pending');
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 10,
        18,
        22,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xff1E2265),
            Color(0xff2D3290),
            Color.fromARGB(255, 1, 111, 207),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dc?.dcRef ?? 'DC #${widget.dcId}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      dc?.displayProjectRef ?? 'Delivery Challan',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: dcStatusBg(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: dcStatusFg(status),
                  ),
                ),
              ),
            ],
          ),
          if (dc != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dc.displayProjectRef,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Year ${dc.year ?? '-'} • ${dc.dcDate ?? '-'}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDcInfoCard(DcModel dc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.infoBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 17,
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Challan Information',
                style: AppTheme.style(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          _DcInfoRow('DC Ref', dc.dcRef),
          _DcInfoRow('DC No', dc.dcNo ?? '-'),
          _DcInfoRow('DC Date', dc.dcDate ?? '-'),
          _DcInfoRow('Year', dc.year ?? '-'),
          _DcInfoRow('Project Ref', dc.projectRef ?? '-'),
          _DcInfoRow('Project Rev', dc.projectRefRev ?? '-'),
          if (dc.dcRemarks != null && dc.dcRemarks!.trim().isNotEmpty)
            _DcInfoRow('DC Remarks', dc.dcRemarks!),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to load DC details',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadDetail,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff2D3290),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DcSubItemCard extends StatelessWidget {
  const _DcSubItemCard({
    required this.sub,
    this.imageUrl,
  });

  final DcSubModel sub;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: AppColors.cardDecoration(radius: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (sub.productImage != null &&
              sub.productImage!.trim().isNotEmpty &&
              imageUrl != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl!,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            )
          else
            Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xff2D3290),
                size: 20,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        sub.productName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    if (sub.productModule != null &&
                        sub.productModule!.trim().isNotEmpty) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          sub.productModule!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Qty ${sub.dcSubQnty}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xff2D3290),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DcInfoRow extends StatelessWidget {
  const _DcInfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

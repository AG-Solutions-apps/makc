import 'package:flutter/material.dart';
import 'package:makc/Model/dc_model.dart';
import 'package:makc/Screens/dc_detail_page.dart';
import 'package:makc/Utils/api_helper.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/shared_pref.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef DcListFetcher = Future<Map<String, dynamic>> Function(
  String status,
  String token,
);

const List<String> kDcStatuses = ['Pending', 'Cancel', 'Complete'];

class DcPage extends StatefulWidget {
  const DcPage({
    super.key,
    this.fetchDcList,
    this.fetchDcDetail,
    this.updateDcStatus,
    this.onLogout,
  });

  final DcListFetcher? fetchDcList;
  final DcDetailFetcher? fetchDcDetail;
  final DcStatusUpdater? updateDcStatus;
  final VoidCallback? onLogout;

  @override
  State<DcPage> createState() => _DcPageState();
}

class _DcPageState extends State<DcPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = kDcStatuses.first;
  String _searchQuery = '';

  final Map<String, List<DcModel>> _itemsByStatus = {
    for (final status in kDcStatuses) status: [],
  };
  final Map<String, bool> _loadingByStatus = {
    for (final status in kDcStatuses) status: false,
  };
  final Map<String, String?> _errorByStatus = {
    for (final status in kDcStatuses) status: null,
  };
  final Set<int> _updatingDcIds = {};
  final Set<int> _receivedDcIds = {};
  static const String _receivedPrefsKey = 'dc_received_ids';

  @override
  void initState() {
    super.initState();
    _loadPersistedReceivedIds();
    _loadAllStatuses();
  }

  Future<void> _loadPersistedReceivedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawIds = prefs.getStringList(_receivedPrefsKey) ?? const [];
      if (!mounted) return;
      setState(() {
        _receivedDcIds
          ..clear()
          ..addAll(rawIds.map(int.tryParse).whereType<int>());
      });
    } catch (_) {}
  }

  Future<void> _markDcReceivedLocally(int dcId) async {
    setState(() => _receivedDcIds.add(dcId));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _receivedPrefsKey,
        _receivedDcIds.map((e) => e.toString()).toList(),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllStatuses() async {
    final token = await SharedPref.isLoggedToken() ?? '';
    await Future.wait(
      kDcStatuses.map((status) => _loadStatus(status, existingToken: token)),
    );
  }

  Future<void> _loadStatus(
    String status, {
    String? existingToken,
    bool showLoader = true,
  }) async {
    if (showLoader && mounted) {
      setState(() {
        _loadingByStatus[status] = true;
        _errorByStatus[status] = null;
      });
    }

    final token = existingToken ?? await SharedPref.isLoggedToken() ?? '';
    try {
      final res = widget.fetchDcList != null
          ? await widget.fetchDcList!(status, token)
          : await ApiHelper.apiHelper.fetchDcList(
              status: status,
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200) {
        final list = (res['data'] as List<DcModel>?) ?? <DcModel>[];
        setState(() {
          _itemsByStatus[status] = list;
          _loadingByStatus[status] = false;
          _errorByStatus[status] = null;
        });
      } else {
        setState(() {
          _loadingByStatus[status] = false;
          _errorByStatus[status] =
              res['message']?.toString() ?? 'Failed to load $status DCs.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingByStatus[status] = false;
        _errorByStatus[status] = e.toString();
      });
    }
  }

  void _onSelectStatus(String status) {
    setState(() => _selectedStatus = status);
    _loadStatus(
      status,
      showLoader: (_itemsByStatus[status] ?? const []).isEmpty,
    );
  }

  List<DcModel> get _activeFilteredList {
    final list = _itemsByStatus[_selectedStatus] ?? const <DcModel>[];
    if (_searchQuery.trim().isEmpty) return list;
    return list.where((dc) => dc.matchesQuery(_searchQuery)).toList();
  }

  void _openDcDetails(DcModel dc) {
    final isPendingTab = _selectedStatus == 'Pending';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DcDetailPage(
          dcId: dc.id,
          initialDc: dc,
          fetchDcDetail: widget.fetchDcDetail,
          showReceivedButton: isPendingTab,
          initiallyReceived: _receivedDcIds.contains(dc.id),
          updateDcStatus: widget.updateDcStatus,
          onReceivedSubmitted: () {
            _markDcReceivedLocally(dc.id);
            _loadAllStatuses();
          },
        ),
      ),
    );
  }

  Future<void> _directUpdateStatus(DcModel dc, String newStatus) async {
    if (_updatingDcIds.contains(dc.id)) return;
    setState(() => _updatingDcIds.add(dc.id));

    try {
      final token = await SharedPref.isLoggedToken() ?? '';
      final res = widget.updateDcStatus != null
          ? await widget.updateDcStatus!(dc.id, newStatus, token)
          : await ApiHelper.apiHelper.updateDcStatus(
              dcId: dc.id,
              dcStatus: newStatus,
              token: token,
            );

      if (!mounted) return;
      setState(() => _updatingDcIds.remove(dc.id));

      if (res['code'] == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('DC status updated to $newStatus'),
            backgroundColor: const Color(0xFF047857),
            behavior: SnackBarBehavior.floating,
          ),
        );
        await _loadAllStatuses();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (res['message'] ?? 'Failed to update DC status').toString(),
            ),
            backgroundColor: const Color(0xFFB91C1C),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _updatingDcIds.remove(dc.id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error. Please try again.'),
          backgroundColor: Color(0xFFB91C1C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _activeFilteredList;
    final isLoading = _loadingByStatus[_selectedStatus] ?? false;
    final errorMsg = _errorByStatus[_selectedStatus];

    return RefreshIndicator(
      onRefresh: () => _loadStatus(_selectedStatus),
      color: const Color(0xff2D3290),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: _buildStatusTabs(),
            ),
          ),
          if (isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xff2D3290),
                ),
              ),
            )
          else if (errorMsg != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildErrorState(errorMsg),
            )
          else if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final dc = filtered[index];
                    return _DcCard(
                      dc: dc,
                      isUpdating: _updatingDcIds.contains(dc.id),
                      onAcceptTap: () => _directUpdateStatus(dc, 'Accept'),
                      onCancelTap: () => _directUpdateStatus(dc, 'Cancel'),
                      onDetailsTap: () => _openDcDetails(dc),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 14,
        18,
        20,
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
        boxShadow: [
          BoxShadow(
            color: Color(0x281E2265),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Image.asset(
                  'assets/mac.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Image.asset(
                    'assets/bulb.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.local_shipping_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MAKC Field Operations',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Delivery Challans (DC)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _DcHeaderIconBtn(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh',
                onTap: () => _loadStatus(_selectedStatus),
              ),
              if (widget.onLogout != null) ...[
                const SizedBox(width: 8),
                _DcHeaderIconBtn(
                  icon: Icons.logout_rounded,
                  tooltip: 'Logout',
                  onTap: widget.onLogout!,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Search DC ref, project ref, field team...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xff2D3290),
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          color: Color(0xFF64748B),
                          size: 18,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: kDcStatuses.map((status) {
          final isSelected = _selectedStatus == status;
          final count = (_itemsByStatus[status] ?? const []).length;
          final accentColor = dcStatusFg(status);
          return Expanded(
            child: InkWell(
              onTap: () => _onSelectStatus(status),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xff1E2265), Color(0xff2D3290)],
                        )
                      : null,
                  color: isSelected ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.18)
                              : accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.white : accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildErrorState(String message) {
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
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _loadStatus(_selectedStatus),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                size: 32,
                color: Color(0xff2D3290),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _searchQuery.trim().isNotEmpty
                  ? 'No matching DCs found'
                  : 'No $_selectedStatus DCs',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _searchQuery.trim().isNotEmpty
                  ? 'Try adjusting your search keywords'
                  : 'Pull down to refresh DC list',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DcHeaderIconBtn extends StatelessWidget {
  const _DcHeaderIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _DcCard extends StatelessWidget {
  const _DcCard({
    required this.dc,
    required this.onDetailsTap,
    this.onAcceptTap,
    this.onCancelTap,
    this.isUpdating = false,
  });

  final DcModel dc;
  final VoidCallback onDetailsTap;
  final VoidCallback? onAcceptTap;
  final VoidCallback? onCancelTap;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = dc.dcStatus.trim().toLowerCase();
    final isPending = normalizedStatus == 'pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppColors.cardDecoration(radius: 18),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onDetailsTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xff2D3290).withValues(alpha: 0.18),
                        ),
                      ),
                      child: Text(
                        dc.dcRef,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff2D3290),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (dc.year != null && dc.year!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      dc.year!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: dcStatusBg(dc.dcStatus),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dc.dcStatus,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: dcStatusFg(dc.dcStatus),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                dc.displayProjectRef,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
              ),
              if (dc.projectRef != null &&
                  dc.projectRef!.trim().isNotEmpty &&
                  dc.projectRef!.trim() != dc.displayProjectRef) ...[
                const SizedBox(height: 3),
                Text(
                  'Base Ref: ${dc.projectRef!}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    dc.dcDate ?? '-',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (dc.fieldName != null &&
                      dc.fieldName!.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: Color(0xFF94A3B8))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${dc.fieldName!}${dc.fieldMobile != null ? ' (${dc.fieldMobile})' : ''}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else
                    const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              if (isPending)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isUpdating ? null : onAcceptTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.success,
                          side: const BorderSide(color: AppColors.success),
                          backgroundColor: const Color(0xFFF0FDF4),
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isUpdating)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF047857),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 15,
                                ),
                              const SizedBox(width: 4),
                              const Text(
                                'Accept',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isUpdating ? null : onCancelTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger),
                          backgroundColor: AppColors.dangerBg,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cancel_outlined, size: 15),
                              SizedBox(width: 4),
                              Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onDetailsTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_outlined, size: 15),
                              SizedBox(width: 4),
                              Text(
                                'Details',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onDetailsTap,
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

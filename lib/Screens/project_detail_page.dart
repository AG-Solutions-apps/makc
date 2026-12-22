import 'package:flutter/material.dart';
import 'package:makc/Model/project_model.dart';
import 'package:makc/Utils/api_helper.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/currency_helper.dart';
import 'package:makc/Utils/shared_pref.dart';
import 'package:makc/Widgets/project_work_item_card.dart';

typedef ProjectDetailFetcher = Future<Map<String, dynamic>> Function(
  int projectId,
  String token,
);

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({
    super.key,
    required this.projectId,
    this.initialProject,
    this.fetchDetail,
  });

  final int projectId;
  final ProjectModel? initialProject;
  final ProjectDetailFetcher? fetchDetail;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  bool _isLoading = true;
  String? _errorMessage;
  ProjectDetailModel? _detail;
  String _selectedFloor = 'All';

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final token = await SharedPref.isLoggedToken() ?? '';
    try {
      final res = widget.fetchDetail != null
          ? await widget.fetchDetail!(widget.projectId, token)
          : await ApiHelper.apiHelper.fetchRevProjectDetail(
              projectId: widget.projectId,
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200 && res['data'] is ProjectDetailModel) {
        setState(() {
          _detail = res['data'] as ProjectDetailModel;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              res['message']?.toString() ?? 'Failed to load project details.';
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

  List<ProjectSubModel> get _filteredSubs {
    final subs = _detail?.subs ?? const <ProjectSubModel>[];
    if (_selectedFloor == 'All') return subs;
    return subs
        .where((s) => (s.floorName ?? '').trim() == _selectedFloor)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final headerProject = _detail?.project ?? widget.initialProject;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        color: const Color(0xff2D3290),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(headerProject),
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
                    _buildFinancialCard(_detail!),
                    const SizedBox(height: 14),
                    _buildCredentialsCard(_detail!.project),
                    const SizedBox(height: 14),
                    _buildTimelineAndTeam(_detail!),
                    if (_detail!.project.serviceNames.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _ChipGroupCard(
                        title:
                            'Services (${_detail!.project.serviceNames.length})',
                        items: _detail!.project.serviceNames,
                        bgColor: const Color(0xFFEFF6FF),
                        fgColor: const Color(0xff2D3290),
                      ),
                    ],
                    if (_detail!.project.categoryNames.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _ChipGroupCard(
                        title:
                            'Categories (${_detail!.project.categoryNames.length})',
                        items: _detail!.project.categoryNames,
                        bgColor: const Color(0xFFF1F5F9),
                        fgColor: const Color(0xFF334155),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _buildSubsHeader(_detail!),
                    const SizedBox(height: 10),
                    ..._filteredSubs.map(
                      (sub) => ProjectWorkItemCard(
                        sub: sub,
                        imageUrl:
                            _detail!.resolveProductImageUrl(sub.productImage),
                      ),
                    ),
                    if (_filteredSubs.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Text(
                          'No items found for this floor.',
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
    );
  }

  Widget _buildHeader(ProjectModel? project) {
    final isComplete = project?.isCompleted ?? false;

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
                      project?.displayRef ?? 'Project #${widget.projectId}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      project?.buyerName ?? 'Project Details',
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
              if (project != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? const Color(0xFF10B981).withValues(alpha: 0.22)
                        : const Color(0xFFF59E0B).withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    project.quotationStatus,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _loadDetail,
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
          if (project != null) ...[
            const SizedBox(height: 16),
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
                          project.propertyName ?? 'Property',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Year ${project.year ?? '-'} • ${project.quotationDateRev ?? project.quotationDate ?? '-'}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatIndianCurrency(project.quotationAmount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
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

  Widget _buildFinancialCard(ProjectDetailModel detail) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quotation Summary & Terms',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricBox(
                  label: 'Consultancy & Design',
                  value: formatIndianCurrency(
                    detail.quotationConsultancyDesign ?? '0',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricBox(
                  label: 'Installation',
                  value: formatIndianCurrency(
                    detail.quotationInstallationAmount ?? '0',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MetricBox(
                  label: 'Discount',
                  value: formatIndianCurrency(
                    detail.quotationDiscountAmount ?? '0',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricBox(
                  label: 'Grand Total',
                  value: formatIndianCurrency(detail.project.quotationAmount),
                  highlight: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (detail.quotationBookingConfirmation != null)
                _TermPill(
                  'Booking ${detail.quotationBookingConfirmation}%',
                ),
              if (detail.quotationHardware != null)
                _TermPill('Hardware ${detail.quotationHardware}%'),
              if (detail.quotationInstallation != null)
                _TermPill('Installation ${detail.quotationInstallation}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCredentialsCard(ProjectModel project) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppColors.cardDecoration(radius: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.vpn_key_rounded,
              color: Color(0xff2D3290),
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quotation Credentials',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  project.hasCredentials
                      ? project.quotationCredentials!
                      : 'Not configured yet',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: project.hasCredentials
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineAndTeam(ProjectDetailModel detail) {
    final p = detail.project;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Project Info & Team',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          _InfoRow('Quotation Ref', p.quotationRef),
          if (p.quotationRefRev != null)
            _InfoRow('Revision Ref', p.quotationRefRev!),
          _InfoRow('Quotation Date', p.quotationDate ?? '-'),
          _InfoRow('Revised Date', p.quotationDateRev ?? '-'),
          _InfoRow('Start Date', p.projectStartDate ?? '-'),
          _InfoRow('Finish Work Date', p.quotationFinishWorkDate ?? '-'),
          _InfoRow(
            'Prepared By',
            '${p.preparedName ?? '-'}${p.preparedMobile != null ? ' (${p.preparedMobile})' : ''}',
          ),
          _InfoRow(
            'Sales Team',
            '${p.salesName ?? '-'}${p.salesMobile != null ? ' (${p.salesMobile})' : ''}',
          ),
          if (detail.quotationRemarks != null &&
              detail.quotationRemarks!.trim().isNotEmpty)
            _InfoRow('Remarks', detail.quotationRemarks!),
        ],
      ),
    );
  }

  Widget _buildSubsHeader(ProjectDetailModel detail) {
    final floors = ['All', ...detail.floorNames];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Work Items (${detail.subs.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              'Showing ${_filteredSubs.length}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        if (floors.length > 1) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: floors.map((floor) {
                final selected = _selectedFloor == floor;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(floor),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedFloor = floor),
                    selectedColor: const Color(0xff2D3290),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color:
                          selected ? Colors.white : const Color(0xFF334155),
                    ),
                    side: BorderSide(
                      color: selected
                          ? const Color(0xff2D3290)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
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
              _errorMessage ?? 'Unable to load project details',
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

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? const Color(0xff2D3290).withValues(alpha: 0.25)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.style(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? AppColors.brandPrimary
                  : AppColors.textPrimary,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _TermPill extends StatelessWidget {
  const _TermPill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF334155),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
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

class _ChipGroupCard extends StatelessWidget {
  const _ChipGroupCard({
    required this.title,
    required this.items,
    required this.bgColor,
    required this.fgColor,
  });

  final String title;
  final List<String> items;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: items
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

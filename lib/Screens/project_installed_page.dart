import 'package:flutter/material.dart';
import 'package:makc/Model/project_model.dart';
import 'package:makc/Screens/project_detail_page.dart';
import 'package:makc/Utils/api_helper.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/shared_pref.dart';
import 'package:makc/Widgets/project_work_item_card.dart';

typedef InstalledUpdater = Future<Map<String, dynamic>> Function(
  int projectId,
  List<Map<String, int>> installedData,
  String token,
);

class ProjectInstalledPage extends StatefulWidget {
  const ProjectInstalledPage({
    super.key,
    required this.projectId,
    this.initialProject,
    this.fetchDetail,
    this.updateInstalled,
  });

  final int projectId;
  final ProjectModel? initialProject;
  final ProjectDetailFetcher? fetchDetail;
  final InstalledUpdater? updateInstalled;

  @override
  State<ProjectInstalledPage> createState() => _ProjectInstalledPageState();
}

class _ProjectInstalledPageState extends State<ProjectInstalledPage> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  ProjectDetailModel? _detail;
  String _selectedFloor = 'All';
  String _selectedService = 'All';
  final Map<int, bool> _checkedBySubId = {};

  @override
  void initState() {
    super.initState();
    _loadWorkItems();
  }

  Future<void> _loadWorkItems() async {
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
        final detail = res['data'] as ProjectDetailModel;
        _checkedBySubId.clear();
        for (final sub in detail.subs) {
          _checkedBySubId[sub.id] = sub.isInstalled;
        }
        setState(() {
          _detail = detail;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              res['message']?.toString() ?? 'Failed to load work items.';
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
    final detail = _detail;
    if (detail == null) return const [];
    return detail.subs.where((s) {
      final matchesFloor =
          _selectedFloor == 'All' || (s.floorName ?? '').trim() == _selectedFloor;
      final matchesService = _selectedService == 'All' ||
          (s.subServiceName ?? '').trim() == _selectedService;
      return matchesFloor && matchesService;
    }).toList();
  }

  int get _installedCount {
    final detail = _detail;
    if (detail == null) return 0;
    return detail.subs
        .where((s) => _checkedBySubId[s.id] ?? false)
        .length;
  }

  Future<void> _submitUpdate() async {
    final detail = _detail;
    if (detail == null || detail.subs.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);
    final payload = detail.subs
        .map(
          (sub) => <String, int>{
            'id': sub.id,
            'quotation_sub_isInstalled':
                (_checkedBySubId[sub.id] ?? false) ? 1 : 0,
          },
        )
        .toList();

    try {
      final token = await SharedPref.isLoggedToken() ?? '';
      final res = widget.updateInstalled != null
          ? await widget.updateInstalled!(widget.projectId, payload, token)
          : await ApiHelper.apiHelper.updateOnGoingProjectInstalled(
              projectId: widget.projectId,
              installedData: payload,
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              (res['message'] ?? 'Failed to update installed status')
                  .toString(),
            ),
            backgroundColor: const Color(0xFFB91C1C),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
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
    final headerProject = _detail?.project ?? widget.initialProject;
    final totalCount = _detail?.subs.length ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: RefreshIndicator(
        onRefresh: _loadWorkItems,
        color: const Color(0xff2D3290),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(headerProject, totalCount),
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
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildWorkItemsHeader(_detail!),
                    const SizedBox(height: 12),
                    ..._filteredSubs.map(
                      (sub) => ProjectWorkItemCard(
                        sub: sub,
                        imageUrl:
                            _detail!.resolveProductImageUrl(sub.productImage),
                        showCheckbox: true,
                        isChecked: _checkedBySubId[sub.id] ?? false,
                        onCheckedChanged: _isSaving
                            ? null
                            : (checked) {
                                setState(() {
                                  _checkedBySubId[sub.id] = checked;
                                });
                              },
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
                          'No work items match the selected filters.',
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
      bottomNavigationBar: _isLoading || _detail == null || totalCount == 0
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_installedCount / $totalCount Selected',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const Text(
                            'Tap cards or checkboxes to mark',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _submitUpdate,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline_rounded,
                              size: 18),
                      label: Text(
                        _isSaving ? 'Updating...' : 'Update',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF047857),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader(ProjectModel? project, int totalCount) {
    final progress =
        totalCount > 0 ? (_installedCount / totalCount).clamp(0.0, 1.0) : 0.0;
    final percent = (progress * 100).round();

    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 10,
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
                      '${project?.displayRef ?? 'Project #${widget.projectId}'} • Installed Checklist',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project?.buyerName ?? 'Work Items',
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
              if (totalCount > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$_installedCount/$totalCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          if (!_isLoading && _errorMessage == null && totalCount > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Installation Progress',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: AppTheme.style(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF34D399),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_installedCount of $totalCount items installed',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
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

  Widget _buildWorkItemsHeader(ProjectDetailModel detail) {
    final floors = detail.floorNames;
    final services = detail.subServiceNames;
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
        if (floors.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Filter by Floor',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          _buildFilterChipsRow(
            options: ['All', ...floors],
            selectedValue: _selectedFloor,
            allLabel: 'All Floors',
            onSelected: (val) => setState(() => _selectedFloor = val),
          ),
        ],
        if (services.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Filter by Service',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          _buildFilterChipsRow(
            options: ['All', ...services],
            selectedValue: _selectedService,
            allLabel: 'All Services',
            onSelected: (val) => setState(() => _selectedService = val),
          ),
        ],
      ],
    );
  }

  Widget _buildFilterChipsRow({
    required List<String> options,
    required String selectedValue,
    required String allLabel,
    required ValueChanged<String> onSelected,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          final selected = selectedValue == option;
          final label = option == 'All' ? allLabel : option;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: selected,
              onSelected: (_) => onSelected(option),
              selectedColor: AppColors.brandPrimary,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF334155),
              ),
              side: BorderSide(
                color: selected ? AppColors.brandPrimary : AppColors.border,
              ),
            ),
          );
        }).toList(),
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
              _errorMessage ?? 'Unable to load work items',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadWorkItems,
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

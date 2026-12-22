import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:makc/Controller/controller.dart';
import 'package:makc/Model/profile_model.dart';
import 'package:makc/Model/project_model.dart';
import 'package:makc/Screens/about_us_page.dart';
import 'package:makc/Screens/dc_detail_page.dart';
import 'package:makc/Screens/dc_page.dart';
import 'package:makc/Screens/login_page.dart';
import 'package:makc/Screens/profile_page.dart';
import 'package:makc/Screens/project_detail_page.dart';
import 'package:makc/Screens/project_installed_page.dart';
import 'package:makc/Utils/api_helper.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/shared_pref.dart';

typedef ProjectFetcher = Future<Map<String, dynamic>> Function(String token);
typedef ProfileFetcher = Future<dynamic> Function(String token);
typedef CredentialsUpdater = Future<Map<String, dynamic>> Function(
  int projectId,
  String credentials,
  String token,
);

class NewDashboardPage extends StatefulWidget {
  const NewDashboardPage({
    super.key,
    this.fetchOngoing,
    this.fetchCompleted,
    this.fetchProfile,
    this.fetchDetail,
    this.updateCredentials,
    this.updateInstalled,
    this.fetchDcList,
    this.fetchDcDetail,
    this.updateDcStatus,
  });

  final ProjectFetcher? fetchOngoing;
  final ProjectFetcher? fetchCompleted;
  final ProfileFetcher? fetchProfile;
  final ProjectDetailFetcher? fetchDetail;
  final CredentialsUpdater? updateCredentials;
  final InstalledUpdater? updateInstalled;
  final DcListFetcher? fetchDcList;
  final DcDetailFetcher? fetchDcDetail;
  final DcStatusUpdater? updateDcStatus;

  @override
  State<NewDashboardPage> createState() => _NewDashboardPageState();
}

class _NewDashboardPageState extends State<NewDashboardPage> {
  final Controller _controller = Get.put(Controller());
  final TextEditingController _searchController = TextEditingController();

  int _navIndex = 0;
  int _projectTabIndex = 0; // 0 = Pending, 1 = Completed
  String _searchQuery = '';

  bool _isLoadingPending = true;
  bool _isLoadingCompleted = true;
  String? _pendingError;
  String? _completedError;

  List<ProjectModel> _pendingProjects = [];
  List<ProjectModel> _completedProjects = [];
  final Map<int, double> _progressByProjectId = {};

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final token = await SharedPref.isLoggedToken() ?? '';
    _controller.isLoginToken.value = token;

    await Future.wait([
      _loadProfile(token),
      _loadPendingProjects(token),
      _loadCompletedProjects(token),
    ]);
  }

  Future<void> _loadProfile(String token) async {
    if (token.isEmpty && widget.fetchProfile == null) return;
    try {
      final res = widget.fetchProfile != null
          ? await widget.fetchProfile!(token)
          : await ApiHelper.apiHelper.fetchProfile(token: token);
      if (res is Map && res['data'] is Map) {
        _controller.profileData.value =
            ProfileModel.fromJson(Map<String, dynamic>.from(res['data']));
      }
    } catch (_) {
      // Keep fallback user label if profile fetch fails
    }
  }

  Future<void> _loadPendingProjects([String? existingToken]) async {
    setState(() {
      _isLoadingPending = true;
      _pendingError = null;
    });

    final token = existingToken ?? await SharedPref.isLoggedToken() ?? '';
    try {
      final res = widget.fetchOngoing != null
          ? await widget.fetchOngoing!(token)
          : await ApiHelper.apiHelper.fetchOnGoingProjects(token: token);

      if (!mounted) return;
      if (res['code'] == 200) {
        final list = (res['data'] as List<ProjectModel>?) ?? <ProjectModel>[];
        setState(() {
          _pendingProjects = list;
          _isLoadingPending = false;
        });
        await _loadProgressForProjects(list, token);
      } else {
        setState(() {
          _pendingError =
              res['message']?.toString() ?? 'Failed to load pending projects.';
          _isLoadingPending = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pendingError = e.toString();
        _isLoadingPending = false;
      });
    }
  }

  Future<void> _loadProgressForProjects(
    List<ProjectModel> projects,
    String token,
  ) async {
    if (projects.isEmpty) return;
    await Future.wait(
      projects.map((project) async {
        try {
          final res = widget.fetchDetail != null
              ? await widget.fetchDetail!(project.id, token)
              : await ApiHelper.apiHelper.fetchRevProjectDetail(
                  projectId: project.id,
                  token: token,
                );
          if (!mounted) return;
          if (res['code'] == 200 && res['data'] is ProjectDetailModel) {
            final detail = res['data'] as ProjectDetailModel;
            final total = detail.subs.length;
            final installed = detail.subs.where((s) => s.isInstalled).length;
            final ratio = total > 0 ? installed / total : 0.0;
            setState(() {
              _progressByProjectId[project.id] = ratio.clamp(0.0, 1.0);
            });
          }
        } catch (_) {
          // Keep default 0% progress if detail fetch fails for an item
        }
      }),
    );
  }

  Future<void> _loadCompletedProjects([String? existingToken]) async {
    setState(() {
      _isLoadingCompleted = true;
      _completedError = null;
    });

    final token = existingToken ?? await SharedPref.isLoggedToken() ?? '';
    try {
      final res = widget.fetchCompleted != null
          ? await widget.fetchCompleted!(token)
          : await ApiHelper.apiHelper.fetchCompletedProjects(token: token);

      if (!mounted) return;
      if (res['code'] == 200) {
        final list = (res['data'] as List<ProjectModel>?) ?? <ProjectModel>[];
        setState(() {
          _completedProjects = list;
          _isLoadingCompleted = false;
        });
      } else {
        setState(() {
          _completedError = res['message']?.toString() ??
              'Failed to load completed projects.';
          _isLoadingCompleted = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _completedError = e.toString();
        _isLoadingCompleted = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _controller.performLogout();
      Get.offAll(() => const LoginPage());
    }
  }

  List<ProjectModel> get _activeFilteredList {
    final source =
        _projectTabIndex == 0 ? _pendingProjects : _completedProjects;
    if (_searchQuery.trim().isEmpty) return source;
    return source.where((p) => p.matchesQuery(_searchQuery)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: _navIndex == 0
          ? _buildDashboardBody()
          : _navIndex == 1
              ? DcPage(
                  fetchDcList: widget.fetchDcList,
                  fetchDcDetail: widget.fetchDcDetail,
                  updateDcStatus: widget.updateDcStatus,
                  onLogout: _handleLogout,
                )
              : _navIndex == 2
                  ? const ProfilePage()
                  : const AboutUsPage(),
      bottomNavigationBar: _buildOfficialNavbar(),
    );
  }

  Widget _buildDashboardBody() {
    final filtered = _activeFilteredList;
    final isLoading =
        _projectTabIndex == 0 ? _isLoadingPending : _isLoadingCompleted;
    final errorMsg = _projectTabIndex == 0 ? _pendingError : _completedError;

    return RefreshIndicator(
      onRefresh: _loadAll,
      color: const Color(0xff2D3290),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _buildOfficialHeader(),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: _buildTabSwitcher(),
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
                    final project = filtered[index];
                    final isPending = _projectTabIndex == 0;
                    return _ProjectCard(
                      project: project,
                      isPending: isPending,
                      progressRatio:
                          isPending ? _progressByProjectId[project.id] : null,
                      onDetailsTap: () => _openProjectDetails(project),
                      onCredentialsTap: isPending
                          ? () => _openCredentialsDialog(project)
                          : null,
                      onInstalledTap: isPending
                          ? () => _openProjectInstalled(project)
                          : null,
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

  Widget _buildOfficialHeader() {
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
                      Icons.layers_rounded,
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
                      'MAKC Projects',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Obx(() {
                      final name = _controller.profileData.value.name;
                      return Text(
                        (name != null && name.trim().isNotEmpty)
                            ? name
                            : 'Project Dashboard',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    }),
                  ],
                ),
              ),
              _HeaderIconBtn(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh',
                onTap: _loadAll,
              ),
              const SizedBox(width: 8),
              _HeaderIconBtn(
                icon: Icons.logout_rounded,
                tooltip: 'Logout',
                onTap: _handleLogout,
              ),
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
                hintText: 'Search ref, client, property, service...',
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

  Widget _buildTabSwitcher() {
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
        children: [
          Expanded(
            child: _TabPill(
              title: 'Pending',
              count: _pendingProjects.length,
              isSelected: _projectTabIndex == 0,
              accentColor: const Color(0xFFD97706),
              onTap: () => setState(() => _projectTabIndex = 0),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _TabPill(
              title: 'Completed',
              count: _completedProjects.length,
              isSelected: _projectTabIndex == 1,
              accentColor: const Color(0xFF059669),
              onTap: () => setState(() => _projectTabIndex = 1),
            ),
          ),
        ],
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
              onPressed: _projectTabIndex == 0
                  ? () => _loadPendingProjects()
                  : () => _loadCompletedProjects(),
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
    final isPending = _projectTabIndex == 0;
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
              child: Icon(
                isPending
                    ? Icons.pending_actions_rounded
                    : Icons.task_alt_rounded,
                size: 32,
                color: const Color(0xff2D3290),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _searchQuery.trim().isNotEmpty
                  ? 'No matching projects found'
                  : (isPending
                      ? 'No pending projects'
                      : 'No completed projects'),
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
                  : 'Pull down to refresh project status',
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

  Widget _buildOfficialNavbar() {
    return Container(
      height: 68,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF020B24),
            Color(0xFF0A2A7D),
            Color.fromARGB(255, 1, 111, 207),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: _NavbarItem(
                title: 'Dashboard',
                svgAsset: 'assets/bottom/home.svg',
                fallbackIcon: Icons.dashboard_rounded,
                isSelected: _navIndex == 0,
                onTap: () => setState(() => _navIndex = 0),
              ),
            ),
            Expanded(
              child: _NavbarItem(
                title: 'DC',
                svgAsset: null,
                fallbackIcon: Icons.local_shipping_outlined,
                isSelected: _navIndex == 1,
                onTap: () => setState(() => _navIndex = 1),
              ),
            ),
            Expanded(
              child: _NavbarItem(
                title: 'Profile',
                svgAsset: 'assets/bottom/profile.svg',
                fallbackIcon: Icons.person_rounded,
                isSelected: _navIndex == 2,
                onTap: () => setState(() => _navIndex = 2),
              ),
            ),
            Expanded(
              child: _NavbarItem(
                title: 'About',
                svgAsset: 'assets/bottom/about.svg',
                fallbackIcon: Icons.info_rounded,
                isSelected: _navIndex == 3,
                onTap: () => setState(() => _navIndex = 3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openProjectDetails(ProjectModel project) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProjectDetailPage(
          projectId: project.id,
          initialProject: project,
          fetchDetail: widget.fetchDetail,
        ),
      ),
    );
  }

  Future<void> _openProjectInstalled(ProjectModel project) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProjectInstalledPage(
          projectId: project.id,
          initialProject: project,
          fetchDetail: widget.fetchDetail,
          updateInstalled: widget.updateInstalled,
        ),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Installed status updated successfully'),
          backgroundColor: Color(0xFF047857),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadPendingProjects();
    }
  }

  Future<void> _openCredentialsDialog(ProjectModel project) async {
    final updatedCredentials = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CredentialsDialog(
        project: project,
        updateCredentials: widget.updateCredentials,
      ),
    );

    if (updatedCredentials != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Credentials updated successfully'),
          backgroundColor: Color(0xFF047857),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadPendingProjects();
    }
  }
}

class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({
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

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.title,
    required this.count,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final int count;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xff1E2265), Color(0xff2D3290)],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : const Color(0xFF475569),
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.18)
                    : accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavbarItem extends StatelessWidget {
  const _NavbarItem({
    required this.title,
    required this.svgAsset,
    required this.fallbackIcon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String? svgAsset;
  final IconData fallbackIcon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected ? const Color(0xff2D3290) : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(32),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(40),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (svgAsset != null)
                  SvgPicture.asset(
                    svgAsset!,
                    height: 19,
                    width: 19,
                    colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
                    placeholderBuilder: (_) =>
                        Icon(fallbackIcon, size: 19, color: fgColor),
                  )
                else
                  Icon(fallbackIcon, size: 19, color: fgColor),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: fgColor,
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

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.isPending,
    required this.onDetailsTap,
    this.progressRatio,
    this.onCredentialsTap,
    this.onInstalledTap,
  });

  final ProjectModel project;
  final bool isPending;
  final double? progressRatio;
  final VoidCallback onDetailsTap;
  final VoidCallback? onCredentialsTap;
  final VoidCallback? onInstalledTap;

  @override
  Widget build(BuildContext context) {
    final visibleServices = project.serviceNames.take(3).toList();
    final extraServiceCount =
        project.serviceNames.length - visibleServices.length;
    final dateText = project.quotationDateRev ?? project.quotationDate ?? '-';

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.buyerName,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (project.propertyName != null &&
                            project.propertyName!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.home_work_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  project.propertyName!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF475569),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                const Color(0xff2D3290).withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          project.displayRef,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff2D3290),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 11.5,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dateText,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              if (visibleServices.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final service in visibleServices)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          service,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    if (extraServiceCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+$extraServiceCount more',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff2D3290),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (isPending) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onCredentialsTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandPrimary,
                          side: const BorderSide(color: AppColors.brandPrimary),
                          backgroundColor: const Color(0xFFF8FAFF),
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 8,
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
                              Icon(
                                project.hasCredentials
                                    ? Icons.edit_note_rounded
                                    : Icons.vpn_key_outlined,
                                size: 15,
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'Credentials',
                                style: TextStyle(
                                  fontSize: 12.5,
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
                        onPressed: onInstalledTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 8,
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
                              Icon(Icons.fact_check_outlined, size: 15),
                              SizedBox(width: 5),
                              Text(
                                'Progress',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _TaskPieProgressIndicator(
                      progress: progressRatio ?? 0.0,
                      onTap: onInstalledTap,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _CredentialsDialog extends StatefulWidget {
  const _CredentialsDialog({
    required this.project,
    this.updateCredentials,
  });

  final ProjectModel project;
  final CredentialsUpdater? updateCredentials;

  @override
  State<_CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends State<_CredentialsDialog> {
  late final TextEditingController _textController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.project.quotationCredentials ?? '',
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _textController.text.trim();
    if (value.isEmpty) {
      setState(() => _errorText = 'Please enter credentials');
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    try {
      final token = await SharedPref.isLoggedToken() ?? '';
      final res = widget.updateCredentials != null
          ? await widget.updateCredentials!(widget.project.id, value, token)
          : await ApiHelper.apiHelper.updateOnGoingProjectCredentials(
              projectId: widget.project.id,
              quotationCredentials: value,
              token: token,
            );

      if (!mounted) return;
      if (res['code'] == 200) {
        Navigator.of(context).pop(value);
      } else {
        setState(() {
          _isSaving = false;
          _errorText =
              (res['message'] ?? 'Failed to update credentials').toString();
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = 'Network error. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.vpn_key_outlined,
              color: Color(0xff2D3290),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Project Credentials',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '${widget.project.displayRef} • ${widget.project.buyerName}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter or update the credentials for this ongoing project.',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            maxLines: 3,
            minLines: 2,
            autofocus: true,
            enabled: !_isSaving,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: 'Quotation Credentials',
              hintText: 'Type credentials here...',
              errorText: _errorText,
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xff2D3290),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff2D3290),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Update',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}

class _TaskPieProgressIndicator extends StatelessWidget {
  const _TaskPieProgressIndicator({
    required this.progress,
    this.onTap,
  });

  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final hasProgress = percent > 0;

    return Tooltip(
      message: 'Task progress: $percent%',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: hasProgress
                ? const Color(0xFFECFDF5)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: hasProgress
                  ? const Color(0xFFA7F3D0)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CustomPaint(
                  painter: _PieProgressPainter(
                    progress: clamped,
                    fillColor: AppColors.success,
                    trackColor: hasProgress
                        ? const Color(0xFFD1FAE5)
                        : const Color(0xFFE2E8F0),
                    borderColor: hasProgress
                        ? const Color(0xFF10B981)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$percent%',
                style: AppTheme.style(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: hasProgress
                      ? const Color(0xFF047857)
                      : AppColors.textSecondary,
                  tabular: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PieProgressPainter extends CustomPainter {
  const _PieProgressPainter({
    required this.progress,
    required this.fillColor,
    required this.trackColor,
    required this.borderColor,
  });

  final double progress;
  final Color fillColor;
  final Color trackColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 1;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        true,
        fillPaint,
      );
    }

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, radius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PieProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.borderColor != borderColor;
  }
}

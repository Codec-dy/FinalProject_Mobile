import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';
import '../widgets/predictive_card.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  static const _sampleVehicle = <String, dynamic>{
    'year': 2022,
    'make': 'Honda',
    'model': 'Civic',
    'trim': 'Touring',
    'engine': '2.0L 4-cylinder',
    'fuel_type': 'Regular',
    'mileage': 42680,
  };

  String? _observedVehicleId;
  bool _hasObservedVehicle = false;
  int _loadGeneration = 0;
  bool _isLoadingMaintenance = true;
  bool _isLoadingHealth = true;
  String? _maintenanceError;
  String? _healthError;
  List<Map<String, dynamic>> _maintenanceRecords = [];
  List<PredictiveSystem> _healthSystems = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = context.watch<UserData>().vehicleInfo?['id']?.toString();
    if (!_hasObservedVehicle || id != _observedVehicleId) {
      _hasObservedVehicle = true;
      _observedVehicleId = id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadDashboardData(id);
      });
    }
  }

  Future<void> _loadDashboardData(String? vehicleId) async {
    final generation = ++_loadGeneration;
    setState(() {
      _isLoadingMaintenance = vehicleId != null;
      _isLoadingHealth = vehicleId != null;
      _maintenanceError = null;
      _healthError = null;
      _maintenanceRecords = [];
      _healthSystems = [];
    });

    if (vehicleId == null || vehicleId.isEmpty) {
      setState(() {
        _isLoadingMaintenance = false;
        _isLoadingHealth = false;
      });
      return;
    }

    final responses = await Future.wait([
      ApiService.fetchData(
        dest: 'maintenance?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
      ),
      ApiService.fetchData(
        dest:
            'system_health_assessments?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
      ),
    ]);
    if (!mounted || generation != _loadGeneration) return;

    final maintenanceResponse = responses[0];
    if (maintenanceResponse == null ||
        maintenanceResponse['success'] != true ||
        maintenanceResponse['maintenance'] is! List) {
      _maintenanceError = 'Could not load upcoming maintenance.';
    } else {
      _maintenanceRecords =
          (maintenanceResponse['maintenance'] as List)
              .whereType<Map>()
              .map((record) => Map<String, dynamic>.from(record))
              .toList();
    }
    _isLoadingMaintenance = false;

    final healthResponse = responses[1];
    final assessments = healthResponse?['assessments'];
    if (healthResponse?['success'] != true || assessments is! List) {
      _healthError = 'Could not load vehicle health.';
    } else {
      _healthSystems = assessments
          .whereType<Map>()
          .map(
            (assessment) => PredictiveSystem.fromJson(
              Map<String, dynamic>.from(assessment),
            ),
          )
          .toList();
    }
    _isLoadingHealth = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final userData = context.watch<UserData>();
    final vehicle = userData.vehicleInfo;
    final isSampleVehicle = vehicle == null || vehicle.isEmpty;
    final vehicleInfo = vehicle == null || vehicle.isEmpty
        ? _sampleVehicle
        : vehicle;
    final firstName = userData.userData?['first_name']?.toString().trim() ?? '';
    final vehicleName = _vehicleName(vehicleInfo);
    final mileage = _formatMileage(vehicleInfo['mileage']);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildGreeting(firstName),
              const SizedBox(height: 22),
              _buildVehicleCard(
                context,
                vehicleInfo: vehicleInfo,
                vehicleName: vehicleName,
                mileage: mileage,
                isSample: isSampleVehicle,
              ),
              const SizedBox(height: 24),
              _buildSectionHeading(
                title: 'At a glance',
                subtitle: 'A quick look at your vehicle',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSpecCard(
                      icon: Icons.speed_rounded,
                      label: 'Mileage',
                      value: mileage,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSpecCard(
                      icon: Icons.settings_rounded,
                      label: 'Engine',
                      value: _valueOr(vehicleInfo['engine'], 'Not provided'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSpecCard(
                      icon: Icons.local_gas_station_rounded,
                      label: 'Fuel',
                      value: _valueOr(vehicleInfo['fuel_type'], 'Not provided'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildHealthCard(context),
              const SizedBox(height: 24),
              _buildSectionHeading(
                title: 'Coming up',
                subtitle: 'A little maintenance goes a long way',
                action: TextButton(
                  onPressed: () => context.push('/maintenance'),
                  child: const Text('View all'),
                ),
              ),
              const SizedBox(height: 12),
              _buildMaintenanceCard(),
              const SizedBox(height: 24),
              _buildSectionHeading(
                title: 'Quick access',
                subtitle: 'Everything you need for the road',
              ),
              const SizedBox(height: 12),
              _buildQuickActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(String firstName) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? '$greeting' : '$greeting, $firstName',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Your drive, at a glance.',
                style: TextStyle(fontSize: 14, color: Colors.white60),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.lightBlueAccent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.lightBlueAccent.withValues(alpha: 0.2),
            ),
          ),
          child: const Icon(
            Icons.wb_sunny_outlined,
            color: Colors.lightBlueAccent,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleCard(
    BuildContext context, {
    required Map<String, dynamic> vehicleInfo,
    required String vehicleName,
    required String mileage,
    required bool isSample,
  }) {
    final trim = _valueOr(vehicleInfo['trim'], '');
    final engine = _valueOr(vehicleInfo['engine'], '');

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF173B58), Color(0xFF0A2034), Color(0xFF081827)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -34,
            top: 28,
            child: Icon(
              Icons.directions_car_filled_rounded,
              size: 190,
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSample
                          ? Icons.auto_awesome_rounded
                          : Icons.verified_rounded,
                      size: 15,
                      color: isSample
                          ? const Color(0xFFFFD180)
                          : Colors.greenAccent,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      isSample ? 'SAMPLE VEHICLE' : 'YOUR VEHICLE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: isSample
                            ? const Color(0xFFFFD180)
                            : Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  vehicleName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                if (trim.isNotEmpty || engine.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    [
                      trim,
                      engine,
                    ].where((item) => item.isNotEmpty).join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.white60),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Icon(
                      Icons.speed_rounded,
                      size: 18,
                      color: Colors.lightBlueAccent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mileage,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => context.push('/my-car'),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('Vehicle details'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.lightBlueAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
            ],
          ),
        ),
        if (action != null) action,
      ],
    );
  }

  Widget _buildSpecCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.fromLTRB(11, 13, 9, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.lightBlueAccent),
          const SizedBox(height: 11),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Vehicle health',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/predictive_maintenance'),
                child: const Text('Details'),
              ),
            ],
          ),
          if (_isLoadingHealth)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_healthError != null)
            Text(
              _healthError!,
              style: const TextStyle(fontSize: 13, color: Colors.white60),
            )
          else if (_healthSystems.isEmpty)
            const Text(
              'No system health assessments are available yet.',
              style: TextStyle(fontSize: 13, color: Colors.white60),
            )
          else
            ..._healthSystems.map(_buildSystemHealthRow),
        ],
      ),
    );
  }

  Widget _buildMaintenanceCard() {
    if (_isLoadingMaintenance) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final error = _maintenanceError;
    if (error != null) {
      return _dashboardMessage(error);
    }

    final upcoming = _maintenanceRecords
        .where((record) => record['completed'] != true)
        .toList()
      ..sort((first, second) {
        final firstDate = DateTime.tryParse(
          first['scheduled_date']?.toString() ?? '',
        );
        final secondDate = DateTime.tryParse(
          second['scheduled_date']?.toString() ?? '',
        );
        if (firstDate == null) return secondDate == null ? 0 : 1;
        if (secondDate == null) return -1;
        return firstDate.compareTo(secondDate);
      });

    if (upcoming.isEmpty) {
      return _dashboardMessage('No upcoming maintenance is scheduled.');
    }

    final displayedItems = upcoming.take(2).toList();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < displayedItems.length; index++) ...[
            if (index > 0)
              const Divider(
                height: 1,
                indent: 58,
                endIndent: 16,
                color: Colors.white12,
              ),
            _MaintenanceItem(
              icon: Icons.build_circle_outlined,
              title: displayedItems[index]['title']?.toString() ??
                  'Maintenance',
              due: _maintenanceDateLabel(
                displayedItems[index]['scheduled_date']?.toString(),
              ),
              isOverdue: _isOverdue(
                displayedItems[index]['scheduled_date']?.toString(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSystemHealthRow(PredictiveSystem system) {
    final statusColor = _healthStatusColor(system.status);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.lightBlueAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              system.icon,
              color: Colors.lightBlueAccent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        system.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      system.statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                if (system.summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    system.summary,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashboardMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: Colors.white60),
      ),
    );
  }

  String _maintenanceDateLabel(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return 'Date unavailable';
    final dateLabel = DateFormat.yMMMd().format(date);
    return _isOverdue(value) ? 'Overdue · $dateLabel' : 'Due · $dateLabel';
  }

  bool _isOverdue(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return false;
    final today = DateTime.now();
    return date.isBefore(DateTime(today.year, today.month, today.day));
  }

  Color _healthStatusColor(String status) {
    switch (status) {
      case 'good':
        return const Color(0xFF65D6A3);
      case 'monitor':
      case 'investigation_recommended':
        return const Color(0xFFFFC66D);
      case 'urgent_attention':
        return const Color(0xFFFF7373);
      default:
        return Colors.lightBlueAccent;
    }
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.65,
      children: [
        _QuickAction(
          icon: Icons.troubleshoot_rounded,
          title: 'Diagnostics',
          onTap: () => context.push('/diagnostics'),
        ),
        _QuickAction(
          icon: Icons.smart_toy_outlined,
          title: 'Vehicle assistant',
          onTap: () => context.push('/chatbox'),
        ),
        _QuickAction(
          icon: Icons.route_rounded,
          title: 'Trip history',
          onTap: () => context.push('/history'),
        ),
      ],
    );
  }

  String _vehicleName(Map<String, dynamic> vehicleInfo) {
    final parts = [
      vehicleInfo['year'],
      vehicleInfo['make'],
      vehicleInfo['model'],
    ].where((value) => value != null && value.toString().trim().isNotEmpty);
    return parts.isEmpty ? 'Vehicle overview' : parts.join(' ');
  }

  String _formatMileage(dynamic value) {
    final mileage = int.tryParse(value?.toString() ?? '');
    return mileage == null
        ? 'Not provided'
        : '${NumberFormat('#,##0').format(mileage)} mi';
  }

  String _valueOr(dynamic value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }
}

class _MaintenanceItem extends StatelessWidget {
  const _MaintenanceItem({
    required this.icon,
    required this.title,
    required this.due,
    required this.isOverdue,
  });

  final IconData icon;
  final String title;
  final String due;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isOverdue
                  ? const Color(0xFFFFC56E).withValues(alpha: 0.12)
                  : Colors.lightBlueAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 19,
              color: isOverdue
                  ? const Color(0xFFFFC56E)
                  : Colors.lightBlueAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  due,
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue
                        ? const Color(0xFFFFC56E)
                        : Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white38),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0A2034),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: Colors.lightBlueAccent),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: Colors.white38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

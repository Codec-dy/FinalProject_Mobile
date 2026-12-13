import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Util/api_service.dart';
import '../Util/user_data.dart';
import '../widgets/history_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasLoaded = false;
  bool _hasVehicle = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoaded) {
      _hasLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadHistory();
        }
      });
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final Map<String, dynamic>? vehicle = context.read<UserData>().vehicleInfo;
    final String? vehicleId = (vehicle?['id'] ?? vehicle?['vehicle_id'])
        ?.toString();

    if (vehicleId == null || vehicleId.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() {
        _sessions = [];
        _hasVehicle = false;
        _isLoading = false;
      });
      return;
    }

    final Map<String, dynamic>? response = await ApiService.fetchData(
      dest:
          'driving_sessions?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );

    if (!mounted) {
      return;
    }

    if (response == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load trip history. Please try again.';
      });
      return;
    }

    final dynamic sessionList = response['session_list'];
    if (sessionList is! List) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Trip history data could not be read.';
      });
      return;
    }

    setState(() {
      _hasVehicle = true;
      _sessions = sessionList
          .whereType<Map>()
          .map((session) => Map<String, dynamic>.from(session))
          .where((session) => session['end_time'] != null)
          .toList();
      _isLoading = false;
    });
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
    String? buttonText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 36.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.lightBlueAccent, size: 42.0),
          const SizedBox(height: 14.0),
          Text(
            title,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6.0),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.0,
              height: 1.4,
              color: Colors.white70,
            ),
          ),
          if (buttonText != null) ...[
            const SizedBox(height: 16.0),
            OutlinedButton.icon(
              onPressed: _loadHistory,
              icon: const Icon(Icons.refresh_rounded, size: 18.0),
              label: Text(buttonText),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadHistory,
      color: Colors.lightBlueAccent,
      backgroundColor: const Color(0xFF0A2034),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20.0, 22.0, 20.0, 28.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Trip history',
                  style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6.0),
                const Text(
                  'Review your completed drives and trip details.',
                  style: TextStyle(fontSize: 14.0, color: Colors.white70),
                ),
                const SizedBox(height: 20.0),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60.0),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.lightBlueAccent,
                      ),
                    ),
                  )
                else if (_errorMessage != null)
                  _buildEmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'History unavailable',
                    message: _errorMessage!,
                    buttonText: 'Try again',
                  )
                else if (!_hasVehicle)
                  _buildEmptyState(
                    icon: Icons.directions_car_outlined,
                    title: 'No vehicle connected',
                    message: 'Connect a vehicle to see your completed trips.',
                  )
                else if (_sessions.isEmpty)
                  _buildEmptyState(
                    icon: Icons.route_outlined,
                    title: 'No trips yet',
                    message:
                        'Completed drives will appear here once trip history is available.',
                  )
                else ...[
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Completed trips',
                          style: TextStyle(
                            fontSize: 17.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${_sessions.length} ${_sessions.length == 1 ? 'trip' : 'trips'}',
                        style: const TextStyle(
                          fontSize: 12.0,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),
                  ..._sessions.map((session) => HistoryCard(data: session)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

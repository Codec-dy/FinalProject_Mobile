import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeCard extends StatelessWidget {
  const HomeCard({super.key});

  static const _highlights = [
    ('01', 'Make sense of diagnostics', 'Clear explanations when something needs attention.'),
    ('02', 'Learn from every drive', 'Build a more personal picture of vehicle health over time.'),
    ('03', 'Keep car care on track', 'Bring maintenance and trip history into one place.'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 22, 26, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildMasthead(),
                const SizedBox(height: 17),
                const _RoadGraphic(),
                const SizedBox(height: 15),
                const Text(
                  'A better\nrelationship\nwith your car.',
                  style: TextStyle(
                    fontSize: 43,
                    height: 0.99,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.7,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'DriveSense AI turns vehicle data into insight you can actually use — helping you understand what’s happening and what to do next.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: Color(0xFFB4C5D4),
                  ),
                ),
                const SizedBox(height: 26),
                ..._highlights.map(_buildHighlight),
                const SizedBox(height: 24),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => context.push('/signup'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF72D7E8),
                      foregroundColor: const Color(0xFF06202A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Start driving smarter',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 9),
                        Icon(Icons.arrow_forward_rounded, size: 19),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Already have an account?',
                        style: TextStyle(fontSize: 13, color: Colors.white54),
                      ),
                      TextButton(
                        onPressed: () => context.push('/login'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF8FE5F0),
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sign in',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMasthead() {
    return Row(
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: const Color(0xFF72D7E8).withValues(alpha: 0.12),
            border: Border.all(
              color: const Color(0xFF72D7E8).withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.route_rounded,
            color: Color(0xFF72D7E8),
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'DRIVESENSE',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
        const Spacer(),
        const Text(
          'YOUR CAR, IN CONTEXT',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
            color: Colors.white38,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlight((String, String, String) highlight) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 37,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                highlight.$1,
                style: const TextStyle(
                  color: Color(0xFF72D7E8),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight.$2,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  highlight.$3,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadGraphic extends StatelessWidget {
  const _RoadGraphic();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 163,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 3,
            top: 14,
            child: Container(
              width: 126,
              height: 126,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF72D7E8).withValues(alpha: 0.15),
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 31,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF72D7E8).withValues(alpha: 0.22),
                ),
              ),
            ),
          ),
          Positioned(
            right: 41,
            top: 52,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF72D7E8).withValues(alpha: 0.12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF72D7E8).withValues(alpha: 0.16),
                    blurRadius: 28,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                color: Color(0xFF9DECF2),
                size: 25,
              ),
            ),
          ),
          Positioned(
            left: 2,
            bottom: 14,
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFF72D7E8),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'EVERY TRIP TELLS YOU MORE',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.15,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 6,
            top: 14,
            child: Container(
              width: 87,
              height: 1,
              color: const Color(0xFF72D7E8).withValues(alpha: 0.5),
            ),
          ),
          Positioned(
            left: 92,
            top: 10,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF72D7E8),
              ),
            ),
          ),
          Positioned(
            left: 7,
            top: 27,
            child: Text(
              'LISTEN TO THE SIGNALS',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.38),
                fontSize: 8,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

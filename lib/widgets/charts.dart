import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Charts extends StatefulWidget {
  final List<FlSpot> data;
  final List<String> timeLabels;
  final String yAxisUnit;

  const Charts({
    super.key,
    required this.data,
    required this.timeLabels,
    required this.yAxisUnit,
  });

  @override
  State<Charts> createState() => _ChartsState();
}

class _ChartsState extends State<Charts> {
  static const double _pointSpacing = 50.0;
  static const double _maximumZoom = 4.0;
  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_handleTransformChanged);
  }

  void _handleTransformChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  double get _chartMaximumY {
    final double highestValue = widget.data
        .map((spot) => spot.y)
        .reduce(math.max);
    return highestValue > 0 ? highestValue * 1.1 : 1.0;
  }

  double get _yInterval => _chartMaximumY / 4;

  bool get _isZoomed =>
      _transformationController.value.getMaxScaleOnAxis() > 1.01;

  String _formatAxisValue(double value) {
    return value >= 100 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
  }

  Widget _buildYAxis() {
    final double interval = _yInterval;
    return SizedBox(
      width: 58.0,
      height: 250.0,
      child: Padding(
        padding: const EdgeInsets.only(top: 15.0, bottom: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(5, (index) {
            final double value = _chartMaximumY - interval * index;
            return Text(
              '${_formatAxisValue(value)} ${widget.yAxisUnit}',
              maxLines: 1,
              style: const TextStyle(fontSize: 9.0, color: Colors.white54),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildChart(double width) {
    final double maximumX = widget.data.last.x > 0 ? widget.data.last.x : 1;

    return SizedBox(
      width: width,
      height: 250.0,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: maximumX,
          minY: 0,
          maxY: _chartMaximumY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _yInterval,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withValues(alpha: 0.08),
              strokeWidth: 1.0,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false, reservedSize: 0),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final int index = value.toInt();
                  if (index < 0 || index >= widget.timeLabels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      widget.timeLabels[index],
                      style: const TextStyle(
                        fontSize: 9.0,
                        color: Colors.white60,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: widget.data,
              isCurved: true,
              color: const Color(0xFF39BDF8),
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 3.5,
                    color: const Color(0xFF39BDF8),
                    strokeWidth: 1.5,
                    strokeColor: const Color(0xFF071726),
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF39BDF8).withValues(alpha: 0.12),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final int index = spot.x.toInt();
                  final String time =
                      index >= 0 && index < widget.timeLabels.length
                      ? widget.timeLabels[index]
                      : '';
                  return LineTooltipItem(
                    '$time\n${spot.y.toStringAsFixed(1)} ${widget.yAxisUnit}',
                    const TextStyle(color: Colors.white, fontSize: 12.0),
                  );
                }).toList();
              },
            ),
          ),
        ),
        duration: const Duration(milliseconds: 120),
      ),
    );
  }

  @override
  void dispose() {
    _transformationController.removeListener(_handleTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(child: Text('No telemetry data available')),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pinch to zoom · Drag to explore',
                style: TextStyle(fontSize: 11.0, color: Colors.white54),
              ),
            ),
            if (_isZoomed)
              TextButton(
                onPressed: () {
                  _transformationController.value = Matrix4.identity();
                  setState(() {});
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reset'),
              ),
          ],
        ),
        const SizedBox(height: 4.0),
        LayoutBuilder(
          builder: (context, constraints) {
            final double viewportWidth = constraints.maxWidth - 64.0;
            final double chartWidth = math.max(
              viewportWidth,
              widget.data.length * _pointSpacing,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildYAxis(),
                const SizedBox(width: 6.0),
                SizedBox(
                  width: viewportWidth,
                  height: 250.0,
                  child: ClipRect(
                    child: InteractiveViewer(
                      transformationController: _transformationController,
                      constrained: false,
                      alignment: Alignment.topLeft,
                      minScale: 1.0,
                      maxScale: _maximumZoom,
                      panEnabled: true,
                      scaleEnabled: true,
                      boundaryMargin: EdgeInsets.zero,
                      child: _buildChart(chartWidth),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

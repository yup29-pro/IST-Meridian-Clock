import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  runApp(const WorldClockApp());
}

class WorldClockApp extends StatelessWidget {
  const WorldClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'World Clock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        colorScheme: const ColorScheme.dark(
          surface: Colors.black,
          primary: Colors.redAccent,
        ),
      ),
      home: const ClockHomeShell(),
    );
  }
}

class ClockHomeShell extends StatefulWidget {
  const ClockHomeShell({super.key});

  @override
  State<ClockHomeShell> createState() => _ClockHomeShellState();
}

class _ClockHomeShellState extends State<ClockHomeShell> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: const [
            IstClockPage(),
            WorldZonesPage(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        iconSize: 28,
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time_filled),
            label: 'IST',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: 'World',
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PAGE 1: DYNAMIC 4-SEASON ANALOG CLOCK (IST)
// =============================================================================
enum ClockSeason { winter, summer, spring, rain }

class IstClockPage extends StatefulWidget {
  const IstClockPage({super.key});

  @override
  State<IstClockPage> createState() => _IstClockPageState();
}

class _IstClockPageState extends State<IstClockPage>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  late tz.TZDateTime _nowIst;
  late final tz.Location _istLocation;
  late final AnimationController _animController;
  ClockSeason _season = ClockSeason.winter;

  @override
  void initState() {
    super.initState();
    _istLocation = tz.getLocation('Asia/Kolkata');
    _nowIst = tz.TZDateTime.now(_istLocation);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _nowIst = tz.TZDateTime.now(_istLocation);
      });
    });
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _timer.cancel();
    _animController.dispose();
    super.dispose();
  }

  String _seasonLabel(ClockSeason s) {
    switch (s) {
      case ClockSeason.winter:
        return 'Winter';
      case ClockSeason.summer:
        return 'Summer';
      case ClockSeason.spring:
        return 'Spring';
      case ClockSeason.rain:
        return 'Rain';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final clockSize = min(screenWidth * 0.78, 320.0);

    return Stack(
      children: [
        // Animated seasonal background particles behind the clock
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, _) {
              return CustomPaint(
                painter: _SeasonBackgroundPainter(
                  season: _season,
                  progress: _animController.value,
                ),
              );
            },
          ),
        ),

        // Foreground: Season switcher + Clock + Digital Readout
        Column(
          children: [
            const SizedBox(height: 36),
            // Compact minimal pill/chip switcher
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ClockSeason.values.map((s) {
                  final selected = s == _season;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _season = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.redAccent.withValues(alpha: 0.18)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Colors.redAccent
                                : Colors.white.withValues(alpha: 0.14),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _seasonLabel(s),
                          style: GoogleFonts.inter(
                            color:
                                selected ? Colors.white : Colors.grey.shade400,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Big Centered Analog Clock with Seasonal Frame
                  Center(
                    child: SizedBox(
                      width: clockSize,
                      height: clockSize,
                      child: AnimatedBuilder(
                        animation: _animController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: AnalogClockPainter(
                              dateTime: _nowIst,
                              season: _season,
                              animValue: _animController.value,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  // Digital Time Preview (taller vertically)
                  Transform.scale(
                    scaleY: 1.25,
                    child: Text(
                      DateFormat('hh:mm:ss a').format(_nowIst),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Region Label: IST
                  Text(
                    'IST',
                    style: GoogleFonts.inter(
                      color: Colors.redAccent.shade200,
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'India Standard Time  •  UTC+5:30',
                    style: GoogleFonts.inter(
                      color: Colors.grey.shade400,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SeasonBackgroundPainter extends CustomPainter {
  final ClockSeason season;
  final double progress;

  _SeasonBackgroundPainter({
    required this.season,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    if (season == ClockSeason.winter) {
      // Crisp 6-point branching snowflakes gently swaying as they fall
      final flakePaint = Paint()
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < 28; i++) {
        final seed = i * 37.3;
        final speed = 0.45 + (i % 4) * 0.18;
        final y =
            ((progress * speed + (seed % 100) / 100.0) % 1.0) * size.height;
        final x = ((seed * 19.7) % size.width) +
            sin(progress * 2 * pi + i) * 16;
        final flakeRadius = 3.5 + (i % 3) * 1.8;
        flakePaint
          ..color = Colors.white.withValues(alpha: 0.28 + (i % 3) * 0.18)
          ..strokeWidth = 1.0;

        for (int b = 0; b < 6; b++) {
          final angle = (b * 60) * pi / 180 + progress * pi * 0.5;
          final end = Offset(
            x + flakeRadius * cos(angle),
            y + flakeRadius * sin(angle),
          );
          canvas.drawLine(Offset(x, y), end, flakePaint);
        }
      }
    } else if (season == ClockSeason.summer) {
      // Warm amber/gold dust motes floating upward
      for (int i = 0; i < 32; i++) {
        final seed = i * 41.1;
        final speed = 0.5 + (i % 3) * 0.25;
        final y = (1.0 - ((progress * speed + (seed % 100) / 100.0) % 1.0)) *
            size.height;
        final x = ((seed * 23.3) % size.width) +
            cos(progress * 2 * pi + i) * 10;
        paint.color = Color.lerp(
          Colors.amber,
          Colors.orangeAccent,
          (i % 5) / 4.0,
        )!
            .withValues(alpha: 0.22 + (i % 3) * 0.1);
        canvas.drawCircle(Offset(x, y), 1.5 + (i % 3) * 0.8, paint);
      }
    } else if (season == ClockSeason.spring) {
      // Falling leaves/petals swaying gently side-to-side
      for (int i = 0; i < 24; i++) {
        final seed = i * 53.7;
        final speed = 0.45 + (i % 3) * 0.2;
        final y = ((progress * speed + (seed % 100) / 100.0) % 1.0) * size.height;
        final x = ((seed * 17.9) % size.width) +
            sin(progress * 2 * pi * 2 + i) * 22;

        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(progress * 2 * pi + i);
        paint.color = (i % 2 == 0
                ? const Color(0xFFA5D6A7) // soft green
                : const Color(0xFFF8BBD0)) // blush-white
            .withValues(alpha: 0.45);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 16, height: 9),
          paint,
        );
        canvas.restore();
      }
    } else if (season == ClockSeason.rain) {
      // Smooth falling teardrop water droplets (no line streaks)
      final dropPaint = Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.32)
        ..style = PaintingStyle.fill;

      for (int i = 0; i < 34; i++) {
        final seed = i * 29.3;
        final speed = 1.0 + (i % 4) * 0.25;
        final y =
            ((progress * speed + (seed % 100) / 100.0) % 1.0) * size.height;
        final x = (seed * 31.7) % size.width;
        final dropSize = 4.5 + (i % 3) * 1.8;

        final dropPath = Path()
          ..moveTo(x, y - dropSize) // pointed top
          ..quadraticBezierTo(
            x + dropSize * 0.85,
            y + dropSize * 0.15,
            x,
            y + dropSize, // rounded bottom
          )
          ..quadraticBezierTo(
            x - dropSize * 0.85,
            y + dropSize * 0.15,
            x,
            y - dropSize,
          )
          ..close();

        canvas.drawPath(dropPath, dropPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SeasonBackgroundPainter oldDelegate) {
    return oldDelegate.season != season || oldDelegate.progress != progress;
  }
}

class AnalogClockPainter extends CustomPainter {
  final DateTime dateTime;
  final ClockSeason season;
  final double animValue;

  AnalogClockPainter({
    required this.dateTime,
    required this.season,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Seasonal outer decorations behind/around the dial
    if (season == ClockSeason.winter) {
      // Hut / Cabin Roof sitting snugly on top of the clock's outer ring
      final roofLeft =
          Offset(center.dx - radius * 1.02, center.dy - radius * 0.56);
      final roofTop = Offset(center.dx, center.dy - radius * 1.16);
      final roofRight =
          Offset(center.dx + radius * 1.02, center.dy - radius * 0.56);

      // Subtle chimney on the right slope
      final chimneyRect = Rect.fromLTWH(
        center.dx + radius * 0.40,
        center.dy - radius * 1.05,
        14,
        22,
      );
      canvas.drawRect(
        chimneyRect,
        Paint()..color = Colors.grey.shade800,
      );

      final roofPaint = Paint()
        ..color = Colors.grey.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final roofPath = Path()
        ..moveTo(roofLeft.dx, roofLeft.dy)
        ..lineTo(roofTop.dx, roofTop.dy)
        ..lineTo(roofRight.dx, roofRight.dy);
      canvas.drawPath(roofPath, roofPaint);

      // 5-Minute Snow Accumulation (0-275s) & 25-Second Slow Drift (275-300s)
      final subSec = (animValue * 12.0) % 1.0;

      // DEV TEST (10s loop — comment this out when done testing):
      // final cycleSeconds = ((dateTime.second % 10) + subSec) * 30.0;

      // REAL 5-MIN CYCLE (uncomment both lines below when done testing):
      final cycleSeconds =
          ((dateTime.minute % 5) * 60 + dateTime.second) + subSec;

      if (cycleSeconds < 275.0) {
        final buildup = (cycleSeconds / 275.0).clamp(0.05, 1.0);
        final snowThickness = 2.0 + buildup * 7.5;
        final snowPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.90)
          ..style = PaintingStyle.stroke
          ..strokeWidth = snowThickness
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(
          Offset(roofLeft.dx + 4, roofLeft.dy - snowThickness * 0.45),
          Offset(roofTop.dx, roofTop.dy - snowThickness * 0.45),
          snowPaint,
        );
        canvas.drawLine(
          Offset(roofTop.dx, roofTop.dy - snowThickness * 0.45),
          Offset(roofRight.dx - 4, roofRight.dy - snowThickness * 0.45),
          snowPaint,
        );
        // Tiny snow cap on chimney
        canvas.drawLine(
          Offset(chimneyRect.left - 1, chimneyRect.top - 1),
          Offset(chimneyRect.right + 1, chimneyRect.top - 1),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.90)
            ..strokeWidth = 1.5 + buildup * 3.0
            ..strokeCap = StrokeCap.round,
        );
      } else {
        // 275s-300s: 25-second eased slow drift down slopes and off the eaves
        final slideProgress = ((cycleSeconds - 275.0) / 25.0).clamp(0.0, 1.0);
        final easedSlide = Curves.easeInOutCubic.transform(slideProgress);
        final fadeOut =
            easedSlide < 0.72 ? 1.0 : (1.0 - (easedSlide - 0.72) / 0.28);
        final snowPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.90 * fadeOut)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9.0 * (1.0 - easedSlide * 0.25)
          ..strokeCap = StrokeCap.round;

        // Left slab slides gently down slope then drifts off the left eave
        final leftSlide = (easedSlide * 1.25).clamp(0.0, 1.0);
        final leftDrop =
            easedSlide > 0.35 ? (easedSlide - 0.35) * 45.0 : 0.0;
        final lStart = Offset.lerp(roofTop, roofLeft, leftSlide)!
            .translate(-leftDrop * 0.15, leftDrop);
        final lEnd = Offset(
          roofLeft.dx - leftSlide * 18 - leftDrop * 0.2,
          roofLeft.dy + leftSlide * 12 + leftDrop,
        );
        canvas.drawLine(lStart, lEnd, snowPaint);

        // Right slab slides gently down slope then drifts off the right eave
        final rStart = Offset.lerp(roofTop, roofRight, leftSlide)!
            .translate(leftDrop * 0.15, leftDrop);
        final rEnd = Offset(
          roofRight.dx + leftSlide * 18 + leftDrop * 0.2,
          roofRight.dy + leftSlide * 12 + leftDrop,
        );
        canvas.drawLine(rStart, rEnd, snowPaint);

        // Falling snow clumps drifting off both eaves
        final clumpPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * fadeOut);
        for (int b = 0; b < 6; b++) {
          final dy = easedSlide * (18.0 + b * 5.0);
          canvas.drawCircle(
            Offset(roofLeft.dx - 6 - b * 4.0, roofLeft.dy + dy),
            2.3,
            clumpPaint,
          );
          canvas.drawCircle(
            Offset(roofRight.dx + 6 + b * 4.0, roofRight.dy + dy),
            2.3,
            clumpPaint,
          );
        }
      }
    } else if (season == ClockSeason.summer) {
      // Minimal sunburst rotating radial sun-ray ticks
      final rayPaint = Paint()
        ..color = Colors.amber.withValues(alpha: 0.45)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      final rotOffset = animValue * 2 * pi;
      for (int i = 0; i < 24; i++) {
        final angle = (i * 15) * pi / 180 + rotOffset;
        final inner = radius + 2;
        final outer = radius + (i % 2 == 0 ? 14 : 8);
        canvas.drawLine(
          Offset(center.dx + inner * cos(angle), center.dy + inner * sin(angle)),
          Offset(center.dx + outer * cos(angle), center.dy + outer * sin(angle)),
          rayPaint,
        );
      }
    } else if (season == ClockSeason.rain) {
      // Subtle concentric water-ripple rings around bezel
      for (int r = 0; r < 2; r++) {
        final phase = (animValue * 2 + r * 0.5) % 1.0;
        final rippleRadius = radius + phase * 18;
        final ripplePaint = Paint()
          ..color =
              Colors.lightBlueAccent.withValues(alpha: (1.0 - phase) * 0.20)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(center, rippleRadius, ripplePaint);
      }
    }

    // 1. Black dial background
    final dialPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, dialPaint);

    // Subtle outer border ring
    final borderPaint = Paint()
      ..color = season == ClockSeason.summer
          ? Colors.amber.withValues(alpha: 0.4)
          : Colors.grey.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius - 2, borderPaint);

    // 2. Minute & Hour tick marks
    for (int i = 0; i < 60; i++) {
      final angle = (i * 6) * pi / 180;
      final isHourTick = i % 5 == 0;
      final tickLength = isHourTick ? 12.0 : 5.0;

      final start = Offset(
        center.dx + (radius - 10) * cos(angle - pi / 2),
        center.dy + (radius - 10) * sin(angle - pi / 2),
      );
      final end = Offset(
        center.dx + (radius - 10 - tickLength) * cos(angle - pi / 2),
        center.dy + (radius - 10 - tickLength) * sin(angle - pi / 2),
      );

      if (season == ClockSeason.spring && isHourTick) {
        // Soft green / blush-white petal hour markers
        canvas.save();
        canvas.translate(start.dx, start.dy);
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 5), width: 4.5, height: 9),
          Paint()
            ..color = (i % 10 == 0
                    ? const Color(0xFFA5D6A7)
                    : const Color(0xFFF8BBD0))
                .withValues(alpha: 0.85),
        );
        canvas.restore();
      } else {
        final tickPaint = Paint()
          ..color = isHourTick ? Colors.white70 : Colors.grey.shade700
          ..strokeWidth = isHourTick ? 2.5 : 1.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(start, end, tickPaint);
      }
    }

    // 3. Numbers 1 - 12
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 1; i <= 12; i++) {
      final angle = (i * 30) * pi / 180;
      final numberRadius = radius - 38;
      final x = center.dx + numberRadius * cos(angle - pi / 2);
      final y = center.dy + numberRadius * sin(angle - pi / 2);

      textPainter.text = TextSpan(
        text: '$i',
        style: GoogleFonts.inter(
          color: i % 3 == 0 ? Colors.white : Colors.grey.shade300,
          fontSize: i % 3 == 0 ? 23 : 19,
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }

    // 4. Hour Hand (WHITE)
    final hourAngle =
        ((dateTime.hour % 12) * 30 + dateTime.minute * 0.5) * pi / 180;
    final hourHandEnd = Offset(
      center.dx + radius * 0.48 * cos(hourAngle - pi / 2),
      center.dy + radius * 0.48 * sin(hourAngle - pi / 2),
    );
    final hourPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, hourHandEnd, hourPaint);

    // 5. Minute Hand (WHITE)
    final minuteAngle = (dateTime.minute * 6 + dateTime.second * 0.1) * pi / 180;
    final minuteHandEnd = Offset(
      center.dx + radius * 0.68 * cos(minuteAngle - pi / 2),
      center.dy + radius * 0.68 * sin(minuteAngle - pi / 2),
    );
    final minutePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, minuteHandEnd, minutePaint);

    // 6. Second Hand (DARK BRIGHT RED)
    final secondAngle = (dateTime.second * 6) * pi / 180;
    final secondHandEnd = Offset(
      center.dx + radius * 0.78 * cos(secondAngle - pi / 2),
      center.dy + radius * 0.78 * sin(secondAngle - pi / 2),
    );
    final secondPaint = Paint()
      ..color = const Color(0xFFD50000)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, secondHandEnd, secondPaint);

    // 7. Center Pin
    canvas.drawCircle(center, 7, Paint()..color = Colors.redAccent);
    canvas.drawCircle(center, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant AnalogClockPainter oldDelegate) {
    return oldDelegate.dateTime.second != dateTime.second ||
        oldDelegate.dateTime.minute != dateTime.minute ||
        oldDelegate.dateTime.hour != dateTime.hour ||
        oldDelegate.season != season ||
        oldDelegate.animValue != animValue;
  }
}

// =============================================================================
// PAGE 2: BLACK WORLD GLOBE + ALPHABETICAL TIME ZONE LIST
// =============================================================================
class WorldZonesPage extends StatefulWidget {
  const WorldZonesPage({super.key});

  @override
  State<WorldZonesPage> createState() => _WorldZonesPageState();
}

class _WorldZonesPageState extends State<WorldZonesPage> {
  late Timer _timer;
  late List<String> _timeZones;
  String _selectedZone = 'Asia/Kolkata';

  @override
  void initState() {
    super.initState();
    // Load all available time zones and sort alphabetically
    _timeZones = tz.timeZoneDatabase.locations.keys.toList()..sort();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatOffset(tz.TZDateTime dt) {
    final offset = dt.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return 'UTC$sign$hours:$minutes';
  }

  @override
  Widget build(BuildContext context) {
    final selectedLocation = tz.getLocation(_selectedZone);
    final selectedTime = tz.TZDateTime.now(selectedLocation);

    return Column(
      children: [
        // Top Header showing selected zone
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedZone.replaceAll('_', ' '),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${DateFormat('EEE, d MMM').format(selectedTime)}  •  ${_formatOffset(selectedTime)}',
                      style: GoogleFonts.inter(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormat('hh:mm:ss a').format(selectedTime),
                style: GoogleFonts.inter(
                  color: Colors.redAccent,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        // Expanded Interactive Globe (fills all space above the 4 rows)
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxSize = min(constraints.maxWidth, constraints.maxHeight);
              final globeRadius = (maxSize * 0.45).clamp(110.0, 190.0);
              return Center(
                child: DotMatrixGlobe(
                  selectedZone: _selectedZone,
                  radius: globeRadius,
                ),
              );
            },
          ),
        ),

        const Divider(color: Colors.white12, height: 1),

        // Strictly 5 visible stack items below (scrollable alphabetically)
        SizedBox(
          height: 280, // 5 items x 56px each
          child: ListView.separated(
            itemCount: _timeZones.length,
            separatorBuilder: (_, __) =>
                const Divider(color: Colors.white10, height: 1),
            itemBuilder: (context, index) {
              final zoneName = _timeZones[index];
              final isSelected = zoneName == _selectedZone;
              final loc = tz.getLocation(zoneName);
              final zoneTime = tz.TZDateTime.now(loc);

              return SizedBox(
                height: 55,
                child: ListTile(
                  dense: true,
                  tileColor: isSelected
                      ? Colors.redAccent.withValues(alpha: 0.14)
                      : Colors.black,
                  title: Text(
                    zoneName.replaceAll('_', ' '),
                    style: GoogleFonts.inter(
                      color: isSelected ? Colors.redAccent : Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    _formatOffset(zoneTime),
                    style: GoogleFonts.inter(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Text(
                    DateFormat('hh:mm a').format(zoneTime),
                    style: GoogleFonts.inter(
                      color: isSelected ? Colors.white : Colors.grey.shade300,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedZone = zoneName;
                    });
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}


class DotMatrixGlobe extends StatefulWidget {
  final String selectedZone;
  final double radius;

  const DotMatrixGlobe({
    super.key,
    required this.selectedZone,
    this.radius = 138,
  });

  @override
  State<DotMatrixGlobe> createState() => _DotMatrixGlobeState();
}

class _DotMatrixGlobeState extends State<DotMatrixGlobe>
    with SingleTickerProviderStateMixin {
  double _rotationY = -1.38; // Centered on India (78.96°E)
  double _rotationX = 0.36; // Slight tilt toward Northern Hemisphere
  late final AnimationController _autoRotateController;
  late final List<List<double>> _landPoints;

  // Compact equirectangular world land mask (72 x 24, 1 = land, 0 = ocean)
  static const List<String> _worldMask = [
    '000000000000000000000000111110000000000000000000000000000000000000000000',
    '000000000011111111100011111111000000000000000011111111111111100000000000',
    '000001111111111111110011111100000001100011111111111111111111111100000000',
    '000001111111111111110001110000000111111111111111111111111111111000000000',
    '000000011111111111000000000000001111111111111111111111111111100000000000',
    '000000001111111110000000000000001111111111111111111111111111000000000000',
    '000000000111111100000000000000001111111111111111111111111110000000000000',
    '000000000011111000000000000000000111111111111111111111111000000000000000',
    '000000000001110000000000000000000111111111111111111111110000000000000000',
    '000000000000111000000000000000001111111111111111111111000000000000000000',
    '000000000000001100000000000000011111111111111111111000000000000000000000',
    '000000000000000111000000000000011111111111111111100110000000000000000000',
    '000000000000000011111100000000011111111110111100110000000000000000000000',
    '000000000000000011111111000000001111111100011000000000000000000000000000',
    '000000000000000001111111100000000001111000000000000000000000000000000000',
    '000000000000000000111111100000000001111000000000000110000000000000000000',
    '000000000000000000111111000000000001110000000000000111111000000000000000',
    '000000000000000000111110000000000001100000000000001111111100000000000000',
    '000000000000000000011100000000000001000000000000001111111100000000000000',
    '000000000000000000011000000000000000000000000000000111110000000000000000',
    '000000000000000000010000000000000000000000000000000000000000000000000000',
    '000000000000000000000000000000000000000000000000000000000000000000000000',
    '000000000000000000000000000000000000000000000000000000000000000000000000',
    '000000000000000000000000000000000000000000000000000000000000000000000000',
  ];

  // Key timezone coordinates (lat, lon)
  static const Map<String, List<double>> _zoneCoords = {
    'Asia/Kolkata': [20.59, 78.96],
    'Asia/Tokyo': [35.67, 139.65],
    'Asia/Dubai': [25.20, 55.27],
    'Asia/Singapore': [1.35, 103.82],
    'Europe/London': [51.50, -0.12],
    'Europe/Paris': [48.85, 2.35],
    'America/New_York': [40.71, -74.00],
    'America/Los_Angeles': [34.05, -118.24],
    'America/Sao_Paulo': [-23.55, -46.63],
    'Africa/Abidjan': [5.36, -4.00],
    'Africa/Algiers': [36.75, 3.04],
    'Africa/Cairo': [30.04, 31.23],
    'Africa/Johannesburg': [-26.20, 28.04],
    'Australia/Sydney': [-33.86, 151.20],
  };

  @override
  void initState() {
    super.initState();
    _landPoints = _buildLandPoints();
    _focusZone(widget.selectedZone);
    _autoRotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..addListener(() {
        setState(() {
          _rotationY += 0.005;
        });
      });
    _autoRotateController.repeat();
  }

  @override
  void dispose() {
    _autoRotateController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DotMatrixGlobe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedZone != widget.selectedZone) {
      _focusZone(widget.selectedZone);
    }
  }

  void _focusZone(String zone) {
    final coords = _zoneCoords[zone] ?? _estimateCoords(zone);
    final latRad = coords[0] * pi / 180;
    final lonRad = coords[1] * pi / 180;
    setState(() {
      _rotationY = -lonRad;
      _rotationX = latRad.clamp(-0.85, 0.85);
    });
  }

  List<double> _estimateCoords(String zone) {
    if (zone.startsWith('America/')) return [20.0, -90.0];
    if (zone.startsWith('Europe/')) return [48.0, 12.0];
    if (zone.startsWith('Africa/')) return [8.0, 20.0];
    if (zone.startsWith('Asia/')) return [28.0, 88.0];
    if (zone.startsWith('Australia/') || zone.startsWith('Pacific/')) {
      return [-25.0, 135.0];
    }
    return [20.59, 78.96];
  }

  List<List<double>> _buildLandPoints() {
    final points = <List<double>>[];
    final rows = _worldMask.length;
    final cols = _worldMask[0].length;

    for (int r = 0; r < rows; r++) {
      final lat = 82.0 - (r / (rows - 1)) * 164.0;
      final latRad = lat * pi / 180;
      // Thin out dots near the poles so they don't bunch into rings
      final step = lat.abs() > 65 ? 2 : 1;
      for (int c = 0; c < cols; c += step) {
        if (_worldMask[r][c] == '1') {
          final lon = -180.0 + (c / (cols - 1)) * 360.0;
          final lonRad = lon * pi / 180;
          points.add([latRad, lonRad]);
        }
      }
    }
    return points;
  }

  @override
  Widget build(BuildContext context) {
    final markerCoords =
        _zoneCoords[widget.selectedZone] ?? _estimateCoords(widget.selectedZone);

    return GestureDetector(
      onPanStart: (_) => _autoRotateController.stop(),
      onPanUpdate: (details) {
        setState(() {
          // Faster drag-to-rotate speed
          _rotationY += details.delta.dx * 0.1;
          _rotationX = (_rotationX + details.delta.dy * 0.016).clamp(-1.1, 1.1);
        });
      },
      onPanEnd: (_) => _autoRotateController.repeat(),
      child: CustomPaint(
        size: Size(widget.radius * 2.15, widget.radius * 2.15),
        painter: _DotGlobePainter(
          landPoints: _landPoints,
          markerLatRad: markerCoords[0] * pi / 180,
          markerLonRad: markerCoords[1] * pi / 180,
          rotationY: _rotationY,
          rotationX: _rotationX,
          radius: widget.radius,
        ),
      ),
    );
  }
}

class _DotGlobePainter extends CustomPainter {
  final List<List<double>> landPoints;
  final double markerLatRad;
  final double markerLonRad;
  final double rotationY;
  final double rotationX;
  final double radius;

  _DotGlobePainter({
    required this.landPoints,
    required this.markerLatRad,
    required this.markerLonRad,
    required this.rotationY,
    required this.rotationX,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Pure black sphere base + subtle outer rim
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF050505));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final dotPaint = Paint()..style = PaintingStyle.fill;

    // 1. Draw BACK half first (dimmer & smaller so you see 360° depth)
    for (final p in landPoints) {
      final latRad = p[0];
      final lonRad = p[1];

      final x = cos(latRad) * sin(lonRad + rotationY);
      final y0 = sin(latRad);
      final z0 = cos(latRad) * cos(lonRad + rotationY);

      final y = y0 * cos(rotationX) - z0 * sin(rotationX);
      final z = y0 * sin(rotationX) + z0 * cos(rotationX);

      if (z <= 0.0) {
        final px = center.dx + x * radius;
        final py = center.dy - y * radius;
        final alpha = (0.04 + (z + 1.0) * 0.10).clamp(0.04, 0.14);
        dotPaint.color = Colors.white.withValues(alpha: alpha);
        canvas.drawCircle(Offset(px, py), 0.75, dotPaint);
      }
    }

    // 2. Draw FRONT half (crisp & bright)
    for (final p in landPoints) {
      final latRad = p[0];
      final lonRad = p[1];

      final x = cos(latRad) * sin(lonRad + rotationY);
      final y0 = sin(latRad);
      final z0 = cos(latRad) * cos(lonRad + rotationY);

      final y = y0 * cos(rotationX) - z0 * sin(rotationX);
      final z = y0 * sin(rotationX) + z0 * cos(rotationX);

      if (z > 0.0) {
        final px = center.dx + x * radius;
        final py = center.dy - y * radius;
        final alpha = (0.22 + z * 0.76).clamp(0.0, 1.0);
        final dotSize = 1.0 + z * 0.75;
        dotPaint.color = Colors.white.withValues(alpha: alpha);
        canvas.drawCircle(Offset(px, py), dotSize, dotPaint);
      }
    }

    // 3. Selected timezone glowing red marker (fades if rotated to the back)
    final mx = cos(markerLatRad) * sin(markerLonRad + rotationY);
    final my0 = sin(markerLatRad);
    final mz0 = cos(markerLatRad) * cos(markerLonRad + rotationY);
    final my = my0 * cos(rotationX) - mz0 * sin(rotationX);
    final mz = my0 * sin(rotationX) + mz0 * cos(rotationX);

    final markerPos = Offset(center.dx + mx * radius, center.dy - my * radius);
    final markerAlpha = mz > 0 ? 1.0 : 0.25;

    canvas.drawCircle(
      markerPos,
      11,
      Paint()..color = Colors.redAccent.withValues(alpha: 0.28 * markerAlpha),
    );
    canvas.drawCircle(
      markerPos,
      5,
      Paint()..color = Colors.redAccent.withValues(alpha: markerAlpha),
    );
    canvas.drawCircle(
      markerPos,
      2,
      Paint()..color = Colors.white.withValues(alpha: markerAlpha),
    );
  }

  @override
  bool shouldRepaint(covariant _DotGlobePainter oldDelegate) {
    return oldDelegate.rotationY != rotationY ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.markerLatRad != markerLatRad ||
        oldDelegate.markerLonRad != markerLonRad;
  }
}

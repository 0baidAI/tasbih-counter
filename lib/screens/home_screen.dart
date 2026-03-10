import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tasbih_session.dart';
import '../services/storage_service.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _count = 0;
  int _target = 33;
  int _selectedDhikrIndex = 0;
  String _customDhikrName = '';
  String _customDhikrArabic = '';

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _countBounceController;
  late Animation<double> _countBounceAnimation;

  final List<Map<String, String>> _dhikrList = [
    {'name': 'SubhanAllah',             'arabic': 'سُبْحَانَ اللَّهِ',                        'meaning': 'Glory be to Allah'},
    {'name': 'Alhamdulillah',           'arabic': 'الْحَمْدُ لِلَّهِ',                        'meaning': 'Praise be to Allah'},
    {'name': 'Allahu Akbar',            'arabic': 'اللَّهُ أَكْبَرُ',                         'meaning': 'Allah is the Greatest'},
    {'name': 'La ilaha illallah',       'arabic': 'لَا إِلَهَ إِلَّا اللَّهُ',               'meaning': 'There is no god but Allah'},
    {'name': 'Astaghfirullah',          'arabic': 'أَسْتَغْفِرُ اللَّهَ',                     'meaning': 'I seek forgiveness from Allah'},
    {'name': 'Hasbunallah',             'arabic': 'حَسْبُنَا اللَّهُ',                        'meaning': 'Allah is Sufficient for us'},
    {'name': 'La hawla wala quwwah',    'arabic': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ','meaning': 'No power except with Allah'},
    {'name': 'Salawat an-Nabi',         'arabic': 'صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ',       'meaning': 'Blessings on the Prophet'},
    {'name': 'SubhanAllah wa bihamdihi','arabic': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',           'meaning': 'Glory and Praise be to Allah'},
    {'name': 'Rabbighfirli',            'arabic': 'رَبِّ اغْفِرْ لِي',                        'meaning': 'My Lord, forgive me'},
    {'name': 'Tawakkalt ala Allah',     'arabic': 'تَوَكَّلْتُ عَلَى اللَّهِ',               'meaning': 'I put my trust in Allah'},
    {'name': 'Ya Rahman',               'arabic': 'يَا رَحْمَٰن',                             'meaning': 'O Most Merciful'},
    {'name': 'Ya Allah',                'arabic': 'يَا اللَّه',                               'meaning': 'O Allah'},
    {'name': 'Custom...',               'arabic': '',                                          'meaning': 'Set your own dhikr'},
  ];

  bool get _isCustomSelected => _selectedDhikrIndex == _dhikrList.length - 1;

  String get _currentDhikrName =>
      _isCustomSelected ? (_customDhikrName.isEmpty ? 'Custom' : _customDhikrName) : _dhikrList[_selectedDhikrIndex]['name']!;

  String get _currentArabic =>
      _isCustomSelected ? _customDhikrArabic : _dhikrList[_selectedDhikrIndex]['arabic']!;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _countBounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _countBounceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _countBounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countBounceController.dispose();
    super.dispose();
  }

  void _increment() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    _pulseController.forward().then((_) => _pulseController.reverse());
    _countBounceController.forward().then((_) => _countBounceController.reverse());
    if (_count % _target == 0) {
      HapticFeedback.heavyImpact();
      _showTargetReachedMessage();
    }
  }

  void _resetAndSave() {
    if (_count > 0) {
      StorageService.saveSession(TasbihSession(
        dhikr: _currentDhikrName,
        count: _count,
        target: _target,
        date: DateTime.now(),
      ));
    }
    setState(() => _count = 0);
    HapticFeedback.mediumImpact();
  }

  void _showTargetReachedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Masha Allah! $_count reached!',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSetTargetDialog() {
    int tempTarget = _target;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Your Target', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Common targets:'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [33, 99, 100, 300, 1000].map((t) => ElevatedButton(
                onPressed: () { setState(() => _target = t); Navigator.pop(ctx); },
                child: Text('$t'),
              )).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Or enter a custom number:'),
            const SizedBox(height: 8),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Custom target',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (val) => tempTarget = int.tryParse(val) ?? _target,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (tempTarget > 0) setState(() => _target = tempTarget);
              Navigator.pop(ctx);
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _showCustomDhikrDialog() {
    String tempName = _customDhikrName;
    String tempArabic = _customDhikrArabic;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Dhikr', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Dhikr name (English)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              controller: TextEditingController(text: _customDhikrName),
              onChanged: (val) => tempName = val,
            ),
            const SizedBox(height: 14),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Arabic text (optional)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              controller: TextEditingController(text: _customDhikrArabic),
              textDirection: TextDirection.rtl,
              onChanged: (val) => tempArabic = val,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() { _customDhikrName = tempName; _customDhikrArabic = tempArabic; });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryGreen = theme.colorScheme.primary;
    const goldColor = Color(0xFFFFD700);
    final bgColor = isDark ? const Color(0xFF0A1A0A) : const Color(0xFFF0F7F0);
    final progress = (_count % _target) / _target;
    final completedRounds = _count ~/ _target;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'تسبيح  •  Tasbih',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryGreen),
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle dark mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: primaryGreen),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: 'View history',
            icon: Icon(Icons.history_rounded, color: primaryGreen),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            _buildDhikrSelector(primaryGreen, isDark),

            if (_isCustomSelected)
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 24, right: 24),
                child: GestureDetector(
                  onTap: _showCustomDhikrDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: goldColor, width: 1.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded, size: 16, color: goldColor),
                        const SizedBox(width: 8),
                        Text(
                          _customDhikrName.isEmpty ? 'Tap to enter your dhikr...' : _customDhikrName,
                          style: TextStyle(
                            color: _customDhikrName.isEmpty ? Colors.grey : goldColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            const Spacer(),

            GestureDetector(
              onTap: _increment,
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: _buildCounterRing(
                  progress: progress,
                  completedRounds: completedRounds,
                  primaryGreen: primaryGreen,
                  goldColor: goldColor,
                  isDark: isDark,
                ),
              ),
            ),

            const SizedBox(height: 12),
            Text('Tap the circle to count', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),

            const Spacer(),

            _buildTargetRow(primaryGreen, goldColor),

            const SizedBox(height: 28),

            TextButton.icon(
              onPressed: _resetAndSave,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reset & Save'),
              style: TextButton.styleFrom(
                foregroundColor: primaryGreen,
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDhikrSelector(Color primaryGreen, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: primaryGreen.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedDhikrIndex,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF1A2E1A) : Colors.white,
          items: _dhikrList.asMap().entries.map((entry) {
            final dhikr = entry.value;
            final isCustom = entry.key == _dhikrList.length - 1;
            return DropdownMenuItem<int>(
              value: entry.key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (isCustom) Icon(Icons.add_circle_outline, size: 14, color: primaryGreen),
                      if (isCustom) const SizedBox(width: 6),
                      Text(dhikr['name']!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryGreen)),
                    ],
                  ),
                  Text(dhikr['meaning']!, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              _resetAndSave();
              setState(() => _selectedDhikrIndex = val);
              if (val == _dhikrList.length - 1) {
                Future.delayed(const Duration(milliseconds: 200), _showCustomDhikrDialog);
              }
            }
          },
        ),
      ),
    );
  }

  Widget _buildCounterRing({
    required double progress,
    required int completedRounds,
    required Color primaryGreen,
    required Color goldColor,
    required bool isDark,
  }) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: primaryGreen.withOpacity(0.15), blurRadius: 40, spreadRadius: 10),
              ],
            ),
          ),
          CustomPaint(
            size: const Size(280, 280),
            painter: _RingPainter(progress: progress, primaryColor: primaryGreen, goldColor: goldColor, isDark: isDark),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _countBounceAnimation,
                child: Text(
                  '$_count',
                  style: TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: primaryGreen, height: 1),
                ),
              ),
              if (completedRounds > 0)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  decoration: BoxDecoration(
                    color: goldColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: goldColor, width: 1.2),
                  ),
                  child: Text(
                    '✦ $completedRounds round${completedRounds > 1 ? 's' : ''}',
                    style: TextStyle(color: goldColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 8),
              if (_currentArabic.isNotEmpty)
                Text(_currentArabic, style: const TextStyle(fontSize: 18, color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTargetRow(Color primaryGreen, Color goldColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Target: $_target', style: TextStyle(color: primaryGreen, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _showSetTargetDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: goldColor, width: 1.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('Change', style: TextStyle(color: goldColor, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color goldColor;
  final bool isDark;

  _RingPainter({required this.progress, required this.primaryColor, required this.goldColor, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.08)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = SweepGradient(
        colors: [primaryColor, goldColor, primaryColor],
        stops: const [0.0, 0.5, 1.0],
        startAngle: -pi / 2,
        endAngle: 3 * pi / 2,
      ).createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
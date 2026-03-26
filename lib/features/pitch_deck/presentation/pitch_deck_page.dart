import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/providers/immersive_mode_provider.dart';

/// Pitch Deck — slideshow presentation inside the app content area.
class PitchDeckPage extends ConsumerStatefulWidget {
  const PitchDeckPage({super.key});

  @override
  ConsumerState<PitchDeckPage> createState() => _PitchDeckPageState();
}

class _PitchDeckPageState extends ConsumerState<PitchDeckPage> with TickerProviderStateMixin {
  late final PageController _pageCtrl;
  late final ImmersiveModeNotifier _immersiveNotifier;
  int _current = 0;
  bool _isFullscreen = false;
  int _slideKey = 0; // bumped on every slide change to re-trigger stagger animations
  bool _isAnimating = false;
  bool _isExporting = false;
  int _exportProgress = 0;
  final _captureKey = GlobalKey();

  static const _totalSlides = 18;

  // ── Palette ──
  static const _bg = Color(0xFFFDFAF5);
  static const _surface = Color(0xFFFFFFFF);
  static const _surface2 = Color(0xFFF7F3EC);
  static const _text = Color(0xFF2A2118);
  static const _text2 = Color(0x992A2118);
  static const _text3 = Color(0x802A2118);
  static const _green = Color(0xFF2D6A2D);
  static const _greenLight = Color(0xFF4A9E4A);
  static const _greenBg = Color(0x0F2D6A2D);
  static const _terra = Color(0xFFC44536);
  static const _gold = Color(0xFFB08D3B);
  static const _goldBg = Color(0x0FB08D3B);
  static const _blue = Color(0xFF3B7CB8);
  static const _blueBg = Color(0x0D3B7CB8);

  static List<String> _slideNames(AppLocalizations l) => [
    l.pdSlideCover,
    l.pdSlideConcept,
    l.pdSlideProblem,
    l.pdSlideMarket,
    l.pdSlideRevenue,
    l.pdSlideD2c,
    l.pdSlideTraction,
    l.pdSlideUnitEconomics,
    l.pdSlideCompetition,
    l.pdSlideGrowth,
    l.pdSlidePlatform,
    l.pdSlideScore,
    l.pdSlideAsk,
    l.pdSlideStructure,
    l.pdSlideReturns,
    l.pdSlideRoadmap,
    l.pdSlideWhy,
    l.pdSlideClosing,
  ];

  TextStyle _playfair(double size, {FontWeight weight = FontWeight.w700, Color color = _text, double height = 1.2}) {
    return GoogleFonts.playfairDisplay(fontSize: size, fontWeight: weight, color: color, height: height, letterSpacing: -0.5);
  }

  TextStyle _dm(double size, {FontWeight weight = FontWeight.w400, Color color = _text2, double height = 1.7}) {
    return GoogleFonts.dmSans(fontSize: size, fontWeight: weight, color: color, height: height);
  }

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _immersiveNotifier = ref.read(immersiveModeProvider.notifier);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    // Restore sidebar/header after the widget tree finishes building
    Future(() => _immersiveNotifier.set(false));
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _totalSlides || _isAnimating) return;
    setState(() {
      _isAnimating = true;
      _current = index;
      _slideKey++;
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _isAnimating = false);
    });
  }

  void _prev() => _goTo(_current - 1);
  void _next() => _goTo(_current + 1);

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight || event.logicalKey == LogicalKeyboardKey.space) {
          _next();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _prev();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          if (_isFullscreen) {
            setState(() => _isFullscreen = false);
            return KeyEventResult.handled;
          }
          if (ref.read(immersiveModeProvider)) {
            ref.read(immersiveModeProvider.notifier).set(false);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Builder(builder: (context) {
        final l = AppLocalizations.of(context)!;
        return _isFullscreen ? _fullscreenView(l) : _embeddedView(l);
      }),
    );
  }

  Widget _embeddedView(AppLocalizations l) {
    return Stack(
      children: [
        Column(
          children: [
            // ── Top toolbar ──
            _toolbar(l),
            // ── Slide area ──
            Expanded(child: _slideArea(l: l)),
            // ── Bottom nav ──
            _bottomBar(),
          ],
        ),
        if (_isExporting)
          Container(
            color: _bg.withValues(alpha: 0.95),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: _green),
                  const SizedBox(height: 20),
                  Text(
                    'Esportazione slide $_exportProgress / $_totalSlides',
                    style: _dm(14, weight: FontWeight.w600, color: _text),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _fullscreenView(AppLocalizations l) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _slideArea(fullscreen: true, l: l),
          // Fullscreen controls overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _bottomBar(dark: true),
          ),
          // Exit fullscreen
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.fullscreen_exit, color: Colors.white70, size: 28),
              onPressed: () => setState(() => _isFullscreen = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _text.withValues(alpha: 0.06))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _greenBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _green.withValues(alpha: 0.15)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(l.pdPitchDeck, style: _dm(11, weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.2)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _slideNames(l)[_current],
            style: _dm(14, weight: FontWeight.w600, color: _text, height: 1),
          ),
          const SizedBox(width: 12),
          Text(
            '${_current + 1} / $_totalSlides',
            style: _dm(13, color: _text3, height: 1),
          ),
          const Spacer(),
          // Keyboard hint
          Text(l.pdNavigateHint, style: _dm(11, color: _text3, height: 1)),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, size: 20),
            color: _green,
            tooltip: 'Scarica PDF',
            onPressed: _isExporting ? null : () => _exportPdf(l),
          ),
          IconButton(
            icon: Icon(ref.watch(immersiveModeProvider) ? Icons.close_fullscreen : Icons.open_in_full, size: 20),
            color: _text2,
            tooltip: ref.watch(immersiveModeProvider) ? l.pdCollapse : l.pdExpand,
            onPressed: () => ref.read(immersiveModeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen, size: 22),
            color: _text2,
            tooltip: l.pdFullscreen,
            onPressed: () => setState(() => _isFullscreen = true),
          ),
        ],
      ),
    );
  }

  Widget _slideArea({bool fullscreen = false, required AppLocalizations l}) {
    final immersive = ref.watch(immersiveModeProvider);
    final expanded = immersive || fullscreen;

    final slideInner = _isExporting
        ? _buildSlide(_current, l)
        : AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_slideKey),
              child: _buildSlide(_current, l),
            ),
          );

    final slideContent = RepaintBoundary(
      key: _captureKey,
      child: Container(
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: (fullscreen || expanded || _isExporting) ? null : BorderRadius.circular(12),
          boxShadow: (fullscreen || expanded || _isExporting)
              ? null
              : [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 30, offset: const Offset(0, 8)),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: slideInner,
      ),
    );

    return GestureDetector(
      onTapUp: (details) {
        final w = context.size?.width ?? 800;
        if (details.localPosition.dx > w / 2) {
          _next();
        } else {
          _prev();
        }
      },
      child: Container(
        color: fullscreen ? Colors.black : expanded ? _bg : const Color(0xFFF0EDE6),
        child: expanded
            ? Stack(
                children: [
                  // Centered slide with bigger aspect ratio
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1400),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: slideContent,
                      ),
                    ),
                  ),
                  // Floating button to exit immersive mode
                  if (immersive && !fullscreen)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(24),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => ref.read(immersiveModeProvider.notifier).set(false),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.close_fullscreen, size: 18, color: Colors.white70),
                                const SizedBox(width: 6),
                                Text(
                                  l.pdExit,
                                  style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: slideContent,
                ),
              ),
      ),
    );
  }

  Widget _buildSlide(int index, AppLocalizations l) {
    return switch (index) {
      0 => _slide0Hero(l),
      1 => _slide1Concept(l),
      2 => _slide2Problem(l),
      3 => _slide3Market(l),
      4 => _slide4Revenue(l),
      5 => _slide5QR(l),
      6 => _slide6Traction(l),
      7 => _slide7UnitEconomics(l),
      8 => _slide8Competition(l),
      9 => _slide9Growth(l),
      10 => _slide10Platform(l),
      11 => _slide11Score(l),
      12 => _slide12Ask(l),
      13 => _slide13Structure(l),
      14 => _slide14Returns(l),
      15 => _slide15Roadmap(l),
      16 => _slide16Why(l),
      17 => _slide17Closing(l),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _bottomBar({bool dark = false}) {
    final bgColor = dark ? Colors.black.withValues(alpha: 0.7) : _surface;
    final dotActive = dark ? Colors.white : _green;
    final dotInactive = dark ? Colors.white24 : _text3.withValues(alpha: 0.3);
    final arrowColor = dark ? Colors.white70 : _text2;
    final disabledColor = dark ? Colors.white12 : _text3.withValues(alpha: 0.2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        border: dark ? null : Border(top: BorderSide(color: _text.withValues(alpha: 0.06))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left, color: _current > 0 ? arrowColor : disabledColor),
            onPressed: _current > 0 ? _prev : null,
          ),
          const SizedBox(width: 12),
          // Dots
          for (int i = 0; i < _totalSlides; i++) ...[
            GestureDetector(
              onTap: () => _goTo(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == _current ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _current ? dotActive : dotInactive,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          IconButton(
            icon: Icon(Icons.chevron_right, color: _current < _totalSlides - 1 ? arrowColor : disabledColor),
            onPressed: _current < _totalSlides - 1 ? _next : null,
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE WRAPPER — each slide fills the 16:9 area
  // ════════════════════════════════════════════════════════

  // ════════════════════════════════════════════════════════
  //  PDF EXPORT — capture each slide as image, embed in landscape PDF
  // ════════════════════════════════════════════════════════

  Future<void> _exportPdf(AppLocalizations l) async {
    final originalSlide = _current;

    setState(() {
      _isExporting = true;
      _exportProgress = 0;
    });

    final imageBytes = <Uint8List>[];

    try {
      for (int i = 0; i < _totalSlides; i++) {
        setState(() {
          _current = i;
          _slideKey++;
          _exportProgress = i + 1;
        });

        // Wait for layout & paint to complete
        await Future.delayed(const Duration(milliseconds: 80));
        final completer = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) => completer.complete());
        await completer.future;

        final boundary = _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
        if (boundary == null) continue;

        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          imageBytes.add(byteData.buffer.asUint8List());
        }
        image.dispose();
      }

      // Build PDF
      final pdf = pw.Document();
      for (final bytes in imageBytes) {
        pdf.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: pw.EdgeInsets.zero,
          build: (ctx) {
            final pageW = PdfPageFormat.a4.landscape.width;
            final pageH = PdfPageFormat.a4.landscape.height;
            return pw.SizedBox(
              width: pageW,
              height: pageH,
              child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
            );
          },
        ));
      }

      final pdfBytes = await pdf.save();
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final now = DateTime.now();
      final date = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      html.AnchorElement(href: url)
        ..setAttribute('download', 'PitchDeck_$date.pdf')
        ..click();
      html.Url.revokeObjectUrl(url);
    } finally {
      setState(() {
        _current = originalSlide;
        _slideKey++;
        _isExporting = false;
      });
    }
  }

  Widget _slideWrap({required Color bg, required Widget child, EdgeInsets? padding}) {
    return Container(
      color: bg,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 64, vertical: 40),
      child: child,
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 0 — HERO / COVER
  // ════════════════════════════════════════════════════════

  Widget _slide0Hero(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500; // scale factor
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left side — text content
            Expanded(
              flex: 55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  _stagger(0, Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _greenBg,
                      border: Border.all(color: _green.withValues(alpha: 0.15)),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(l.pdDealPresentation, style: _dm(10 * s.clamp(0.7, 1.2), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1)),
                      ],
                    ),
                  )),
                  SizedBox(height: 20 * s),
                  _stagger(1, Text.rich(
                    TextSpan(children: [
                      TextSpan(text: l.pdHeroTitle, style: _playfair(38 * s.clamp(0.7, 1.3), weight: FontWeight.w900, color: _green, height: 1.1)),
                      TextSpan(text: l.pdHeroTitleAccent, style: _playfair(38 * s.clamp(0.7, 1.3), weight: FontWeight.w900, color: _terra, height: 1.1)),
                    ]),
                  )),
                  SizedBox(height: 14 * s),
                  _stagger(2, ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: bc.maxWidth * 0.45),
                    child: Text(
                      l.pdHeroSubtitle,
                      style: _dm(13 * s.clamp(0.8, 1.1), color: _text2, height: 1.5),
                    ),
                  )),
                  const Spacer(),
                  _stagger(3, Row(
                    children: [
                      _heroStat('5', l.pdHeroStatLanguages, s),
                      SizedBox(width: 40 * s),
                      _heroStat('97', l.pdHeroStatEmployees, s),
                      SizedBox(width: 40 * s),
                      _heroStat('26', l.pdHeroStatEsrs, s),
                      SizedBox(width: 40 * s),
                      _heroStat('61%', l.pdHeroStatMargin, s),
                    ],
                  )),
                  SizedBox(height: 16 * s),
                  _stagger(4, Text.rich(
                    TextSpan(children: [
                      TextSpan(text: l.pdHeroPresentedBy, style: _dm(12 * s.clamp(0.8, 1), color: _text3)),
                      TextSpan(text: l.pdSlideScore.replaceAll(' Score', ''), style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w700, color: _gold)),
                      TextSpan(text: l.pdHeroVenture, style: _dm(12 * s.clamp(0.8, 1), color: _text3)),
                    ]),
                  )),
                ],
              ),
            ),
            SizedBox(width: 32 * s),
            // Right side — product box image
            Expanded(
              flex: 45,
              child: _stagger(2, Center(
                child: Image.asset(
                  'assets/images/box.png',
                  fit: BoxFit.contain,
                ),
              )),
            ),
          ],
        );
      }),
    );
  }

  Widget _heroStat(String num, String label, double s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(num, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w900, color: _green)),
        const SizedBox(height: 2),
        Text(label.toUpperCase(), style: _dm(8 * s.clamp(0.8, 1.1), weight: FontWeight.w500, color: _text3, height: 1).copyWith(letterSpacing: 0.8)),
      ],
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 1 — CONCEPT
  // ════════════════════════════════════════════════════════

  Widget _slide1Concept(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideConcept)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdConceptTitle, style: _playfair(30 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 12 * s),
            _stagger(2, ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bc.maxWidth * 0.65),
              child: Text(
                l.pdConceptDesc,
                style: _dm(13 * s.clamp(0.8, 1.1), color: _text, height: 1.5),
              ),
            )),
            const Spacer(),
            _stagger(3, Row(
              children: [
                _conceptStep('\u{1F331}', l.pdConceptStep1, s),
                _arrowIcon(s),
                _conceptStep('\u{1F9D1}\u{200D}\u{1F33E}', l.pdConceptStep2, s),
                _arrowIcon(s),
                _conceptStep('\u{1F4F1}', l.pdConceptStep3, s),
                _arrowIcon(s),
                _conceptStep('\u{1F3E0}', l.pdConceptStep4, s),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _conceptStep(String emoji, String label, double s) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: const Color(0x142A2118)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 28 * s.clamp(0.7, 1.2))),
            SizedBox(height: 6 * s),
            Text(label.toUpperCase(), style: _dm(9 * s.clamp(0.8, 1.1), weight: FontWeight.w600, color: _text3, height: 1).copyWith(letterSpacing: 0.8)),
          ],
        ),
      ),
    );
  }

  Widget _arrowIcon(double s) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6 * s),
      child: Icon(Icons.arrow_forward, color: _green, size: 18 * s.clamp(0.7, 1.2)),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 2 — PROBLEM
  // ════════════════════════════════════════════════════════

  Widget _slide2Problem(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideProblem)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdProblemTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 20 * s),
            // Big stats row
            _stagger(2, Row(
              children: [
                _problemStat(l.pdProblemStat1Value, l.pdProblemStat1Label, _terra, s),
                SizedBox(width: 16 * s),
                _problemStat(l.pdProblemStat2Value, l.pdProblemStat2Label, _blue, s),
                SizedBox(width: 16 * s),
                _problemStat(l.pdProblemStat3Value, l.pdProblemStat3Label, _green, s),
              ],
            )),
            const Spacer(),
            // Pain points
            _stagger(3, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _painCard('\u{1F464}', l.pdProblemPain1Title, l.pdProblemPain1Desc, _terra, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _painCard('\u{1F3E2}', l.pdProblemPain2Title, l.pdProblemPain2Desc, _blue, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _painCard('\u{1F9D1}\u{200D}\u{1F33E}', l.pdProblemPain3Title, l.pdProblemPain3Desc, _green, s)),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _problemStat(String value, String label, Color accent, double s) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: _playfair(36 * s.clamp(0.6, 1.1), weight: FontWeight.w900, color: accent)),
          SizedBox(height: 4 * s),
          Text(label, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.3), maxLines: 2),
        ],
      ),
    );
  }

  Widget _painCard(String icon, String title, String desc, Color accent, double s) {
    return Container(
      padding: EdgeInsets.all(18 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: const Color(0x142A2118)),
        borderRadius: BorderRadius.circular(14),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: TextStyle(fontSize: 24 * s.clamp(0.7, 1))),
          SizedBox(height: 8 * s),
          Text(title, style: _playfair(15 * s.clamp(0.8, 1.1), weight: FontWeight.w700)),
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 3 — MARKET SIZE
  // ════════════════════════════════════════════════════════

  Widget _slide3Market(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideMarket)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdMarketTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            const Spacer(),
            // TAM / SAM / SOM concentric
            _stagger(2, Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(flex: 5, child: _tamSamSom(l, s)),
                SizedBox(width: 24 * s),
                // Drivers
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.pdMarketDrivers.toUpperCase(), style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.2)),
                      SizedBox(height: 12 * s),
                      _driverRow(Icons.gavel, l.pdMarketDriver1, s),
                      SizedBox(height: 10 * s),
                      _driverRow(Icons.trending_up, l.pdMarketDriver2, s),
                      SizedBox(height: 10 * s),
                      _driverRow(Icons.verified, l.pdMarketDriver3, s),
                    ],
                  ),
                ),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _tamSamSom(AppLocalizations l, double s) {
    return Column(
      children: [
        _marketCircle(l.pdMarketTam, l.pdMarketTamValue, l.pdMarketTamDesc, _green.withValues(alpha: 0.08), _green, 1.0, s),
        SizedBox(height: 10 * s),
        _marketCircle(l.pdMarketSam, l.pdMarketSamValue, l.pdMarketSamDesc, _blue.withValues(alpha: 0.08), _blue, 0.7, s),
        SizedBox(height: 10 * s),
        _marketCircle(l.pdMarketSom, l.pdMarketSomValue, l.pdMarketSomDesc, _gold.withValues(alpha: 0.1), _gold, 0.45, s),
      ],
    );
  }

  Widget _marketCircle(String label, String value, String desc, Color bg, Color accent, double widthFrac, double s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18 * s.clamp(0.6, 1), vertical: 12 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10 * s.clamp(0.7, 1), vertical: 4 * s),
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8)),
            child: Text(label, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w700, color: Colors.white, height: 1)),
          ),
          SizedBox(width: 12 * s),
          Text(value, style: _playfair(22 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: accent)),
          SizedBox(width: 12 * s),
          Expanded(child: Text(desc, style: _dm(10 * s.clamp(0.8, 1), color: _text2, height: 1.3), maxLines: 2)),
        ],
      ),
    );
  }

  Widget _driverRow(IconData icon, String text, double s) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _green, size: 18 * s.clamp(0.7, 1)),
        SizedBox(width: 8 * s),
        Expanded(child: Text(text, style: _dm(11 * s.clamp(0.8, 1), color: _text, height: 1.4))),
      ],
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 4 — THREE REVENUE LINES
  // ════════════════════════════════════════════════════════

  Widget _slide4Revenue(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdRevenueLabel)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdRevenueTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            const Spacer(),
            _stagger(2, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _revenueCard('\u{1F33F}', l.pdExclusiveGarden, '\u20AC147', '/month', _green,
                    l.pdExclusiveDesc, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _revenueCard('\u{1F91D}', l.pdSharedGarden, '\u20AC29', '/month', _terra,
                    l.pdSharedDesc, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _revenueCard('\u{1F3E2}', l.pdB2bCorporate, '\u20AC20', '/emp/mo', _blue,
                    l.pdB2bDesc, s)),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _revenueCard(String icon, String title, String price, String per, Color accent, String desc, double s) {
    return Container(
      padding: EdgeInsets.all(18 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: const Color(0x142A2118)),
        borderRadius: BorderRadius.circular(14),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: TextStyle(fontSize: 24 * s.clamp(0.7, 1))),
          SizedBox(height: 8 * s),
          Text(title, style: _playfair(15 * s.clamp(0.8, 1.1), weight: FontWeight.w700)),
          SizedBox(height: 4 * s),
          Text.rich(TextSpan(children: [
            TextSpan(text: price, style: _playfair(22 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: accent)),
            TextSpan(text: per, style: _dm(11 * s.clamp(0.8, 1), color: _text2)),
          ])),
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 5 — QR ACQUISITION
  // ════════════════════════════════════════════════════════

  Widget _slide5QR(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdQrLabel)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdQrTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 10 * s),
            _stagger(2, ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bc.maxWidth * 0.65),
              child: Text(
                l.pdQrDesc,
                style: _dm(13 * s.clamp(0.8, 1.1), color: _text, height: 1.5),
              ),
            )),
            const Spacer(),
            _stagger(3, Row(
              children: [
                _qrStep('\u{1F9C0}', l.pdQrStep1Title, l.pdQrStep1Desc, s),
                _arrowIcon(s),
                _qrStep('\u{1F4F1}', l.pdQrStep2Title, l.pdQrStep2Desc, s),
                _arrowIcon(s),
                _qrStep('\u{1F331}', l.pdQrStep3Title, l.pdQrStep3Desc, s),
                _arrowIcon(s),
                _qrStep('\u{1F4B0}', l.pdQrStep4Title, l.pdQrStep4Desc, s),
              ],
            )),
            SizedBox(height: 14 * s),
            _stagger(4, Text(
              l.pdQrFooter,
              style: _dm(12 * s.clamp(0.8, 1.1), weight: FontWeight.w600, color: _text),
            )),
            SizedBox(height: 8 * s),
          ],
        );
      }),
    );
  }

  Widget _qrStep(String icon, String title, String desc, double s) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14 * s.clamp(0.6, 1)),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: const Color(0x142A2118)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(icon, style: TextStyle(fontSize: 24 * s.clamp(0.7, 1.1))),
            SizedBox(height: 6 * s),
            Text(title, style: _dm(11 * s.clamp(0.8, 1.1), weight: FontWeight.w600, color: _text, height: 1.2)),
            SizedBox(height: 4 * s),
            Text(desc, style: _dm(9 * s.clamp(0.8, 1), color: _text3, height: 1.3), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 6 — TRACTION
  // ════════════════════════════════════════════════════════

  Widget _slide6Traction(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        final rows = [
          ('Officina Servizi S.p.A.', '28', l.pdStatusCommitted, l.pdTypeCorporateWelfare, _green),
          ('Yolo Group S.p.A.', '69', l.pdStatusCommitted, l.pdTypeCorporateWelfare, _green),
          ('Humangest (SGB)', '20 \u2192 390+', l.pdStatusPipeline, l.pdTypeCorporateWelfare, _gold),
          ('Generali Roma', '50-100', l.pdStatusPipeline, l.pdTypeCorporateWelfare, _gold),
          ('La Pagliara', '\u2014', l.pdStatusCommitted, l.pdTypeQrCoBranding, _green),
          ('Sapori Veri', '\u2014', l.pdStatusPipeline, l.pdTypeQrCoBranding, _gold),
          ('Intent SpA', 'Pilot', l.pdStatusEmailSent, l.pdTypeCorporateWelfare, _blue),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideTraction)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdTractionTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 16 * s),
            Expanded(
              child: _stagger(2, Container(
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x142A2118)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Header
                    Container(
                      color: _surface2,
                      padding: EdgeInsets.symmetric(horizontal: 16 * s.clamp(0.7, 1), vertical: 10 * s.clamp(0.7, 1)),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text(l.pdTractionCompany, style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text3, height: 1).copyWith(letterSpacing: 1))),
                          Expanded(flex: 2, child: Text(l.pdTractionEmployees, style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text3, height: 1).copyWith(letterSpacing: 1))),
                          Expanded(flex: 2, child: Text(l.pdTractionStatus, style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text3, height: 1).copyWith(letterSpacing: 1))),
                          Expanded(flex: 2, child: Text(l.pdTractionType, style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text3, height: 1).copyWith(letterSpacing: 1))),
                        ],
                      ),
                    ),
                    ...rows.map((r) => Container(
                          padding: EdgeInsets.symmetric(horizontal: 16 * s.clamp(0.7, 1), vertical: 8 * s.clamp(0.7, 1)),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: const Color(0x0A2A2118)))),
                          child: Row(
                            children: [
                              Expanded(flex: 3, child: Text(r.$1, style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.3))),
                              Expanded(flex: 2, child: Text(r.$2, style: _dm(12 * s.clamp(0.8, 1), height: 1.3))),
                              Expanded(flex: 2, child: _statusBadge(r.$3, r.$5, s)),
                              Expanded(flex: 2, child: Text(r.$4, style: _dm(11 * s.clamp(0.8, 1), height: 1.3))),
                            ],
                          ),
                        )),
                  ],
                ),
              )),
            ),
          ],
        );
      }),
    );
  }

  Widget _statusBadge(String status, Color fg, double s) {
    final bg = fg.withValues(alpha: 0.06);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8 * s.clamp(0.7, 1), vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Text(status, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: fg, height: 1.3)),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 7 — UNIT ECONOMICS (dark green)
  // ════════════════════════════════════════════════════════

  Widget _slide7UnitEconomics(AppLocalizations l) {
    return Container(
      color: _green,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 40),
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, Text(l.pdSlideUnitEconomics.toUpperCase(), style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w600, color: Colors.white54, height: 1).copyWith(letterSpacing: 1.5))),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdUeTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700, color: Colors.white))),
            SizedBox(height: 20 * s),
            _stagger(2, Row(
              children: [
                _dkpi('61%', l.pdUeGrossMargin, s),
                SizedBox(width: 10 * s),
                _dkpi('17x', l.pdUeLtvExclusive, s),
                SizedBox(width: 10 * s),
                _dkpi('6.5x', l.pdUeLtvB2b, s),
                SizedBox(width: 10 * s),
                _dkpi('\u20AC0', l.pdUeFixedCosts, s),
              ],
            )),
            const Spacer(),
            _stagger(3, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _dcard(l.pdUeCogsTitle, l.pdUeCogsDesc, s)),
                SizedBox(width: 10 * s),
                Expanded(child: _dcard(l.pdUeSupplyTitle, l.pdUeSupplyDesc, s)),
                SizedBox(width: 10 * s),
                Expanded(child: _dcard(l.pdUeBreakevenTitle, l.pdUeBreakevenDesc, s)),
              ],
            )),
            SizedBox(height: 10 * s),
          ],
        );
      }),
    );
  }

  Widget _dkpi(String num, String label, double s) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12 * s.clamp(0.6, 1), horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(num, style: _playfair(22 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: Colors.white)),
            SizedBox(height: 2 * s),
            Text(label.toUpperCase(), style: _dm(8 * s.clamp(0.8, 1), weight: FontWeight.w500, color: Colors.white54, height: 1).copyWith(letterSpacing: 0.8)),
          ],
        ),
      ),
    );
  }

  Widget _dcard(String title, String desc, double s) {
    return Container(
      padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _playfair(14 * s.clamp(0.8, 1.1), weight: FontWeight.w700, color: Colors.white)),
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(11 * s.clamp(0.8, 1), color: Colors.white70, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 8 — COMPETITION
  // ════════════════════════════════════════════════════════

  Widget _slide8Competition(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        final dimensions = [
          l.pdCompAdozione,
          l.pdCompConsegna,
          l.pdCompEsg,
          l.pdCompB2bWelfare,
          l.pdCompQrAcquisition,
          l.pdCompPlatformDeal,
        ];
        // Our company has all 6, competitors have partial
        final competitors = [
          (l.pdCompOrtiUrbani, [true, false, false, false, false, false]),
          (l.pdCompAgritech, [false, false, true, false, false, false]),
          (l.pdCompWelfare, [false, false, false, true, false, false]),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideCompetition)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdCompetitionTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 6 * s),
            _stagger(2, ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bc.maxWidth * 0.7),
              child: Text(l.pdCompetitionSubtitle, style: _dm(13 * s.clamp(0.8, 1.1), color: _text2, height: 1.4)),
            )),
            const Spacer(),
            // Comparison table
            _stagger(3, Container(
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x142A2118)),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16 * s.clamp(0.6, 1), vertical: 10 * s.clamp(0.6, 1)),
                    decoration: BoxDecoration(
                      color: _green,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 130 * s.clamp(0.6, 1), child: Text(l.pdCompDimension, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: Colors.white70, height: 1))),
                        Expanded(child: Center(child: Text(l.pdCompUs, style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w700, color: Colors.white, height: 1)))),
                        for (final c in competitors)
                          Expanded(child: Center(child: Text(c.$1, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w500, color: Colors.white70, height: 1)))),
                      ],
                    ),
                  ),
                  // Rows
                  for (int i = 0; i < dimensions.length; i++)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16 * s.clamp(0.6, 1), vertical: 8 * s.clamp(0.6, 1)),
                      decoration: BoxDecoration(
                        color: i.isEven ? Colors.transparent : const Color(0x06000000),
                        border: Border(bottom: BorderSide(color: const Color(0x0A000000))),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 130 * s.clamp(0.6, 1), child: Text(dimensions[i], style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w500, color: _text, height: 1))),
                          Expanded(child: Center(child: Icon(Icons.check_circle, color: _green, size: 18 * s.clamp(0.7, 1)))),
                          for (final c in competitors)
                            Expanded(child: Center(child: Icon(
                              c.$2[i] ? Icons.check_circle : Icons.cancel_outlined,
                              color: c.$2[i] ? _green.withValues(alpha: 0.5) : _text3.withValues(alpha: 0.25),
                              size: 18 * s.clamp(0.7, 1),
                            ))),
                        ],
                      ),
                    ),
                ],
              ),
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 9 — GROWTH SCENARIOS
  // ════════════════════════════════════════════════════════

  Widget _slide9Growth(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdGrowthLabel)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdGrowthTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 10 * s),
            _stagger(2, Text(
              l.pdGrowthSubtitle,
              style: _dm(13 * s.clamp(0.8, 1.1), color: _text2),
            )),
            const Spacer(),
            _stagger(3, _scenarioRow('\u{1F331}', l.pdGrowthBase, l.pdGrowthBaseDesc, true, s)),
            SizedBox(height: 6 * s),
            _stagger(4, _scenarioRow('\u{1F680}', l.pdGrowthD1, l.pdGrowthD1Desc, false, s)),
            SizedBox(height: 6 * s),
            _stagger(5, _scenarioRow('\u26A1', l.pdGrowthD2, l.pdGrowthD2Desc, false, s)),
            SizedBox(height: 6 * s),
            _stagger(6, _scenarioRow('\u{1F4E6}', l.pdGrowthD3, l.pdGrowthD3Desc, false, s)),
            SizedBox(height: 12 * s),
            _stagger(7, Text(
              l.pdGrowthFooter,
              style: _dm(11 * s.clamp(0.8, 1), color: _text3),
            )),
          ],
        );
      }),
    );
  }

  Widget _scenarioRow(String icon, String title, String desc, bool isBase, double s) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14 * s.clamp(0.7, 1), vertical: 10 * s.clamp(0.7, 1)),
      decoration: BoxDecoration(
        color: isBase ? _greenBg : Colors.transparent,
        border: isBase ? Border.all(color: _green.withValues(alpha: 0.15)) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(icon, style: TextStyle(fontSize: 20 * s.clamp(0.7, 1.1))),
          SizedBox(width: 10 * s),
          Expanded(
            child: Text.rich(TextSpan(children: [
              TextSpan(text: '$title ', style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.4)),
              TextSpan(text: '— $desc', style: _dm(11 * s.clamp(0.8, 1), color: _text3, height: 1.4)),
            ])),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 10 — PLATFORM FEATURES
  // ════════════════════════════════════════════════════════

  Widget _slide10Platform(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdPlatformLabel)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdPlatformTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 10 * s),
            _stagger(2, Text(
              l.pdPlatformSubtitle,
              style: _dm(13 * s.clamp(0.8, 1.1), color: _text, height: 1.5),
            )),
            const Spacer(),
            _stagger(3, Row(
              children: [
                _pfTile('\u{1F4CA}', l.pdPfMonthlyPl, l.pdPfMonthlyPlDesc, s),
                SizedBox(width: 10 * s),
                _pfTile('\u{1F4B0}', l.pdPfCashFlow, l.pdPfCashFlowDesc, s),
                SizedBox(width: 10 * s),
                _pfTile('\u{1F39A}\uFE0F', l.pdPfWhatIf, l.pdPfWhatIfDesc, s),
              ],
            )),
            SizedBox(height: 10 * s),
            _stagger(4, Row(
              children: [
                _pfTile('\u{1F4C8}', l.pdPfGrowthMetrics, l.pdPfGrowthMetricsDesc, s),
                SizedBox(width: 10 * s),
                _pfTile('\u{1F3D7}\uFE0F', l.pdPfBusinessModel, l.pdPfBusinessModelDesc, s),
                SizedBox(width: 10 * s),
                _pfTile('\u{1F33F}', l.pdPfEsg, l.pdPfEsgDesc, s),
              ],
            )),
            SizedBox(height: 10 * s),
          ],
        );
      }),
    );
  }

  Widget _pfTile(String icon, String title, String desc, double s) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14 * s.clamp(0.6, 1)),
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: const Color(0x142A2118)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(icon, style: TextStyle(fontSize: 22 * s.clamp(0.7, 1.1))),
            SizedBox(height: 6 * s),
            Text(title, style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.2)),
            SizedBox(height: 2 * s),
            Text(desc, style: _dm(9 * s.clamp(0.8, 1), color: _text3, height: 1.2), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 11 — MOODCAPITAL SCORE
  // ════════════════════════════════════════════════════════

  Widget _slide11Score(AppLocalizations l) {
    final radarLabels = [l.pdRadarFounder, l.pdRadarMarket, l.pdRadarProduct, l.pdRadarUnitEcon, l.pdRadarMoat, l.pdRadarInvReady];
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Row(
          children: [
            // Left: radar + score
            Expanded(
              flex: 6,
              child: _stagger(0, Container(
                padding: EdgeInsets.all(28 * s.clamp(0.6, 1)),
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: LayoutBuilder(builder: (_, radarBc) {
                        final radarSize = radarBc.biggest.shortestSide.clamp(160.0, 380.0);
                        return Center(
                          child: SizedBox(
                            width: radarSize,
                            height: radarSize,
                            child: CustomPaint(painter: _RadarPainter(labels: radarLabels)),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 14 * s),
                    Text(l.pdScoreBadge, style: _dm(11 * s.clamp(0.8, 1.1), weight: FontWeight.w500, color: Colors.white38, height: 1).copyWith(letterSpacing: 1.5)),
                    SizedBox(height: 6 * s),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '46', style: _playfair(56 * s.clamp(0.6, 1.2), weight: FontWeight.w900, color: Colors.white, height: 1)),
                      TextSpan(text: '/60', style: _playfair(22 * s.clamp(0.7, 1.1), color: Colors.white38)),
                    ])),
                    SizedBox(height: 6 * s),
                    Text(l.pdScoreTop20, style: _dm(13 * s.clamp(0.8, 1.1), color: Colors.white70)),
                  ],
                ),
              ), offset: 40),
            ),
            SizedBox(width: 20 * s),
            // Right: 6 scores
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _stagger(1, _slideLabel(l.pdSlideScore)),
                  SizedBox(height: 6 * s),
                  _stagger(2, Text(l.pdScoreTitle, style: _playfair(22 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
                  const Spacer(),
                  _stagger(3, _scoreRow('\u{1F464}', l.pdScoreFounder, 8, l.pdScoreFounderDesc, s)),
                  _stagger(4, _scoreRow('\u{1F4CA}', l.pdScoreMarket, 9, l.pdScoreMarketDesc, s)),
                  _stagger(5, _scoreRow('\u{1F6E0}\uFE0F', l.pdScoreProduct, 7, l.pdScoreProductDesc, s)),
                  _stagger(6, _scoreRow('\u{1F4B0}', l.pdScoreUnitEcon, 8, l.pdScoreUnitEconDesc, s)),
                  _stagger(7, _scoreRow('\u{1F3F0}', l.pdScoreMoat, 6, l.pdScoreMoatDesc, s)),
                  _stagger(8, _scoreRow('\u2705', l.pdScoreInvReady, 8, l.pdScoreInvReadyDesc, s)),
                  SizedBox(height: 10 * s),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _scoreRow(String icon, String title, int score, String desc, double s) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8 * s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: TextStyle(fontSize: 14 * s.clamp(0.7, 1.1))),
              SizedBox(width: 6 * s),
              Expanded(child: Text(title, style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.2))),
              SizedBox(
                width: 70 * s.clamp(0.7, 1),
                height: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: score / 10.0,
                    backgroundColor: _text3.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(score >= 8 ? _green : score >= 7 ? _greenLight : _gold),
                  ),
                ),
              ),
              SizedBox(width: 6 * s),
              Text('$score', style: _playfair(14 * s.clamp(0.8, 1), weight: FontWeight.w900, color: _green)),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 20 * s.clamp(0.7, 1), top: 2 * s),
            child: Text(desc, style: _dm(9 * s.clamp(0.8, 1), color: _text3, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 12 — THE ASK / USE OF FUNDS
  // ════════════════════════════════════════════════════════

  Widget _slide12Ask(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        final uses = [
          (l.pdAskUse1Label, l.pdAskUse1Pct, l.pdAskUse1Desc, _blue, 0.40),
          (l.pdAskUse2Label, l.pdAskUse2Pct, l.pdAskUse2Desc, _green, 0.30),
          (l.pdAskUse3Label, l.pdAskUse3Pct, l.pdAskUse3Desc, _gold, 0.20),
          (l.pdAskUse4Label, l.pdAskUse4Pct, l.pdAskUse4Desc, _text3, 0.10),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideAsk)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdAskTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 6 * s),
            _stagger(2, Text(l.pdAskSubtitle, style: _dm(13 * s.clamp(0.8, 1.1), color: _text2, height: 1.4))),
            SizedBox(height: 18 * s),
            // Key metrics row
            _stagger(3, Row(
              children: [
                _askMetric(l.pdAskRaising, l.pdAskRaisingValue, _green, s),
                SizedBox(width: 16 * s),
                _askMetric(l.pdAskValuation, l.pdAskValuationValue, _blue, s),
                SizedBox(width: 16 * s),
                _askMetric(l.pdAskRunway, l.pdAskRunwayValue, _gold, s),
                SizedBox(width: 16 * s),
                _askMetric(l.pdAskBreakeven, l.pdAskBreakevenValue, _terra, s),
              ],
            )),
            const Spacer(),
            // Use of funds
            _stagger(4, Text(l.pdAskUseTitle.toUpperCase(), style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.2))),
            SizedBox(height: 10 * s),
            _stagger(5, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < uses.length; i++) ...[
                  if (i > 0) SizedBox(width: 12 * s),
                  Expanded(child: _useCard(uses[i].$1, uses[i].$2, uses[i].$3, uses[i].$4, uses[i].$5, s)),
                ],
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _askMetric(String label, String value, Color accent, double s) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14 * s.clamp(0.6, 1), vertical: 12 * s.clamp(0.6, 1)),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x142A2118)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w500, color: _text3, height: 1).copyWith(letterSpacing: 0.8)),
            SizedBox(height: 6 * s),
            Text(value, style: _playfair(24 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: accent)),
          ],
        ),
      ),
    );
  }

  Widget _useCard(String label, String pct, String desc, Color accent, double frac, double s) {
    return Container(
      padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x142A2118)),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(pct, style: _playfair(20 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: accent)),
              const Spacer(),
            ],
          ),
          SizedBox(height: 4 * s),
          // Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 4,
              child: LinearProgressIndicator(
                value: frac,
                backgroundColor: _text3.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
          ),
          SizedBox(height: 8 * s),
          Text(label, style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.2)),
          SizedBox(height: 4 * s),
          Text(desc, style: _dm(10 * s.clamp(0.8, 1), color: _text2, height: 1.3), maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 13 — INVESTMENT STRUCTURE (TopCo / OpCo)
  // ════════════════════════════════════════════════════════

  Widget _slide13Structure(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideStructure)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdStructureTitle, style: _playfair(26 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 6 * s),
            _stagger(2, Text(l.pdStructureSubtitle, style: _dm(12 * s.clamp(0.8, 1.1), color: _text2, height: 1.4))),
            SizedBox(height: 20 * s),
            // Org diagram — TopCo -> OpCo -> Investors
            _stagger(3, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _structureNode(l.pdStructureTopco, l.pdStructureTopcoDesc, _blue, s)),
                Padding(
                  padding: EdgeInsets.only(top: 24 * s),
                  child: Icon(Icons.arrow_forward, size: 20 * s.clamp(0.8, 1.2), color: _text3),
                ),
                Expanded(child: _structureNode(l.pdStructureOpco, l.pdStructureOpcoDesc, _green, s)),
                Padding(
                  padding: EdgeInsets.only(top: 24 * s),
                  child: Icon(Icons.arrow_forward, size: 20 * s.clamp(0.8, 1.2), color: _text3),
                ),
                Expanded(child: _structureNode(l.pdStructureInvestors, l.pdStructureInvestorsDesc, _gold, s)),
              ],
            )),
            const Spacer(),
            // Key roles row
            _stagger(4, Text('KEY ROLES', style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.2))),
            SizedBox(height: 10 * s),
            _stagger(5, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _roleCard(l.pdStructureMc, l.pdStructureMcRole, l.pdStructureMcDesc, _blue, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _roleCard(l.pdStructureFounder, l.pdStructureFounderRole, l.pdStructureFounderDesc, _green, s)),
                SizedBox(width: 12 * s),
                Expanded(child: _roleCard(l.pdStructureDealMgmt, '', l.pdStructureDealMgmtDesc, _gold, s)),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _structureNode(String title, String desc, Color accent, double s) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4 * s),
      padding: EdgeInsets.all(14 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x142A2118)),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(title, style: _playfair(18 * s.clamp(0.7, 1.1), weight: FontWeight.w700, color: accent), textAlign: TextAlign.center),
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(10 * s.clamp(0.8, 1), color: _text2, height: 1.3), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _roleCard(String name, String role, String desc, Color accent, double s) {
    return Container(
      padding: EdgeInsets.all(14 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x142A2118)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: _dm(13 * s.clamp(0.8, 1), weight: FontWeight.w700, color: _text, height: 1.2)),
          if (role.isNotEmpty) ...[
            SizedBox(height: 2 * s),
            Text(role.toUpperCase(), style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w600, color: accent, height: 1).copyWith(letterSpacing: 0.6)),
          ],
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(10 * s.clamp(0.8, 1), color: _text2, height: 1.3), maxLines: 4, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 14 — INVESTOR RETURNS
  // ════════════════════════════════════════════════════════

  Widget _slide14Returns(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        final scenarios = [
          (l.pdReturnsScenario1, l.pdReturnsScenario1Exit, l.pdReturnsScenario1Multiple, _blue),
          (l.pdReturnsScenario2, l.pdReturnsScenario2Exit, l.pdReturnsScenario2Multiple, _green),
          (l.pdReturnsScenario3, l.pdReturnsScenario3Exit, l.pdReturnsScenario3Multiple, _gold),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideReturns)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdReturnsTitle, style: _playfair(26 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            SizedBox(height: 6 * s),
            _stagger(2, Text(l.pdReturnsSubtitle, style: _dm(12 * s.clamp(0.8, 1.1), color: _text2, height: 1.4))),
            SizedBox(height: 20 * s),
            // Tax credit highlight
            _stagger(3, Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
                    decoration: BoxDecoration(
                      color: _greenBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _green.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56 * s.clamp(0.7, 1.1),
                          height: 56 * s.clamp(0.7, 1.1),
                          decoration: BoxDecoration(
                            color: _green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(l.pdReturnsTaxValue, style: _playfair(22 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: Colors.white)),
                        ),
                        SizedBox(width: 14 * s),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.pdReturnsTaxLabel, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 0.8)),
                            SizedBox(height: 4 * s),
                            Text(l.pdReturnsTaxDesc, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.3)),
                          ],
                        )),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 12 * s),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
                    decoration: BoxDecoration(
                      color: _blueBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _blue.withValues(alpha: 0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.pdReturnsEffective, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _blue, height: 1).copyWith(letterSpacing: 0.8)),
                        SizedBox(height: 4 * s),
                        Text(l.pdReturnsEffectiveDesc, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.3)),
                      ],
                    ),
                  ),
                ),
              ],
            )),
            const Spacer(),
            // Exit scenarios
            _stagger(4, Text(l.pdReturnsScenarioLabel, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.2))),
            SizedBox(height: 10 * s),
            _stagger(5, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < scenarios.length; i++) ...[
                  if (i > 0) SizedBox(width: 12 * s),
                  Expanded(child: _scenarioCard(scenarios[i].$1, scenarios[i].$2, scenarios[i].$3, scenarios[i].$4, s)),
                ],
              ],
            )),
            SizedBox(height: 8 * s),
            _stagger(6, Text(l.pdReturnsNote, style: _dm(9 * s.clamp(0.8, 1), color: _text3, height: 1.3))),
            SizedBox(height: 12 * s),
          ],
        );
      }),
    );
  }

  Widget _scenarioCard(String label, String exitVal, String multiple, Color accent, double s) {
    return Container(
      padding: EdgeInsets.all(16 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x142A2118)),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _dm(11 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text, height: 1.2)),
          SizedBox(height: 8 * s),
          Text(exitVal, style: _playfair(24 * s.clamp(0.7, 1.1), weight: FontWeight.w900, color: accent)),
          SizedBox(height: 4 * s),
          Row(
            children: [
              Icon(Icons.trending_up, size: 14 * s.clamp(0.8, 1), color: _greenLight),
              SizedBox(width: 4 * s),
              Text('${multiple} return', style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w700, color: _greenLight, height: 1)),
            ],
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 15 — ROADMAP
  // ════════════════════════════════════════════════════════

  Widget _slide15Roadmap(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        final phases = [
          (l.pdRoadmapPhase1, l.pdRoadmapPhase1Title, l.pdRoadmapPhase1Desc, _blue),
          (l.pdRoadmapPhase2, l.pdRoadmapPhase2Title, l.pdRoadmapPhase2Desc, _green),
          (l.pdRoadmapPhase3, l.pdRoadmapPhase3Title, l.pdRoadmapPhase3Desc, _gold),
          (l.pdRoadmapPhase4, l.pdRoadmapPhase4Title, l.pdRoadmapPhase4Desc, _terra),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideRoadmap)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdRoadmapTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            const Spacer(),
            // Timeline
            _stagger(2, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < phases.length; i++) ...[
                  if (i > 0) ...[
                    // Connector line
                    Padding(
                      padding: EdgeInsets.only(top: 18 * s.clamp(0.6, 1)),
                      child: SizedBox(
                        width: 24 * s.clamp(0.6, 1),
                        child: Center(child: Container(height: 2, color: _text3.withValues(alpha: 0.2))),
                      ),
                    ),
                  ],
                  Expanded(child: _roadmapPhase(phases[i].$1, phases[i].$2, phases[i].$3, phases[i].$4, s)),
                ],
              ],
            )),
            SizedBox(height: 20 * s),
            // Milestones
            _stagger(3, Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _milestoneBadge(l.pdRoadmapMilestone1, _green, s),
                SizedBox(width: 20 * s),
                _milestoneBadge(l.pdRoadmapMilestone2, _terra, s),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _roadmapPhase(String quarter, String title, String desc, Color accent, double s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dot
        Container(
          width: 36 * s.clamp(0.6, 1),
          height: 36 * s.clamp(0.6, 1),
          decoration: BoxDecoration(
            color: accent,
            shape: BoxShape.circle,
          ),
          child: Center(child: Icon(Icons.flag_rounded, color: Colors.white, size: 18 * s.clamp(0.7, 1))),
        ),
        SizedBox(height: 10 * s),
        Text(quarter, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: accent, height: 1).copyWith(letterSpacing: 0.8)),
        SizedBox(height: 4 * s),
        Text(title, style: _playfair(15 * s.clamp(0.8, 1.1), weight: FontWeight.w700)),
        SizedBox(height: 6 * s),
        Text(desc, style: _dm(10 * s.clamp(0.8, 1), color: _text2, height: 1.3), maxLines: 4, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _milestoneBadge(String text, Color accent, double s) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16 * s.clamp(0.6, 1), vertical: 8 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: accent, size: 16 * s.clamp(0.7, 1)),
          SizedBox(width: 6 * s),
          Text(text, style: _dm(12 * s.clamp(0.8, 1), weight: FontWeight.w600, color: accent, height: 1)),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 16 — WHY OYSTER BAY
  // ════════════════════════════════════════════════════════

  Widget _slide16Why(AppLocalizations l) {
    return _slideWrap(
      bg: _bg,
      child: LayoutBuilder(builder: (ctx, bc) {
        final s = bc.maxHeight / 500;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stagger(0, _slideLabel(l.pdSlideWhy)),
            SizedBox(height: 8 * s),
            _stagger(1, Text(l.pdWhyTitle, style: _playfair(28 * s.clamp(0.7, 1.2), weight: FontWeight.w700))),
            const Spacer(),
            _stagger(2, Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _whyCard('\u{1F1EE}\u{1F1F9}', l.pdWhyDopTitle, _green,
                      l.pdWhyDopDesc, s),
                ),
                SizedBox(width: 12 * s),
                Expanded(
                  child: _whyCard('\u{1F4CB}', l.pdWhyCsrdTitle, _blue,
                      l.pdWhyCsrdDesc, s),
                ),
                SizedBox(width: 12 * s),
                Expanded(
                  child: _whyCard('\u{1F517}', l.pdWhyTechTitle, _gold,
                      l.pdWhyTechDesc, s),
                ),
              ],
            )),
            SizedBox(height: 16 * s),
          ],
        );
      }),
    );
  }

  Widget _whyCard(String icon, String title, Color accent, String desc, double s) {
    return Container(
      padding: EdgeInsets.all(18 * s.clamp(0.6, 1)),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: const Color(0x142A2118)),
        borderRadius: BorderRadius.circular(14),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: accent, width: 3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: TextStyle(fontSize: 24 * s.clamp(0.7, 1))),
          SizedBox(height: 8 * s),
          Text(title, style: _playfair(14 * s.clamp(0.8, 1.1), weight: FontWeight.w700)),
          SizedBox(height: 6 * s),
          Text(desc, style: _dm(11 * s.clamp(0.8, 1), color: _text2, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  //  SLIDE 17 — CLOSING
  // ════════════════════════════════════════════════════════

  Widget _slide17Closing(AppLocalizations l) {
    return _slideWrap(
      bg: _surface2,
      child: Center(
        child: LayoutBuilder(builder: (ctx, bc) {
          final s = bc.maxHeight / 500;
          return Container(
            width: bc.maxWidth * 0.8,
            padding: EdgeInsets.all(32 * s.clamp(0.6, 1)),
            decoration: BoxDecoration(
              color: _surface,
              border: Border.all(color: _green, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _stagger(0, Text(l.pdClosingBadge, style: _dm(10 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _gold, height: 1).copyWith(letterSpacing: 1.5))),
                SizedBox(height: 12 * s),
                _stagger(1, Text(l.pdClosingTitle, style: _playfair(26 * s.clamp(0.7, 1.2), weight: FontWeight.w700, color: _green))),
                SizedBox(height: 12 * s),
                _stagger(2, Text(
                  l.pdClosingSubtitle,
                  style: _dm(13 * s.clamp(0.8, 1), color: _text2),
                  textAlign: TextAlign.center,
                )),
                SizedBox(height: 24 * s),
                _stagger(3, Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _contactItem(l.pdContactLabel, 'contact@company.com', s),
                    SizedBox(width: 40 * s),
                    _contactItem(l.pdPlatformContactLabel, 'company.com', s),
                    SizedBox(width: 40 * s),
                    _contactItem(l.pdVentureLabel, 'investorfund.com', s),
                  ],
                )),
                SizedBox(height: 16 * s),
                _stagger(4, Text(
                  '\u{1F345} ${l.pdClosingFooter}',
                  style: _dm(10 * s.clamp(0.8, 1), color: _text3),
                )),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _contactItem(String label, String value, double s) {
    return Column(
      children: [
        Text(label.toUpperCase(), style: _dm(9 * s.clamp(0.8, 1), weight: FontWeight.w500, color: _text3, height: 1).copyWith(letterSpacing: 1)),
        SizedBox(height: 4 * s),
        Text(value, style: _dm(13 * s.clamp(0.8, 1), weight: FontWeight.w600, color: _text)),
      ],
    );
  }

  // ════════════════════════════════════════════════════════
  //  SHARED
  // ════════════════════════════════════════════════════════

  /// Wraps [child] in a staggered fade+slide animation.
  /// [index] controls the delay (0 = first, 1 = second, etc.).
  Widget _stagger(int index, Widget child, {double offset = 30}) {
    if (_isExporting) return child;
    return _StaggerIn(
      key: ValueKey('stg_${_slideKey}_$index'),
      delay: Duration(milliseconds: 80 * index),
      offset: offset,
      child: child,
    );
  }

  Widget _slideLabel(String text) {
    return Text(text.toUpperCase(), style: _dm(11, weight: FontWeight.w600, color: _green, height: 1).copyWith(letterSpacing: 1.5));
  }
}

// ══════════════════════════════════════════════════════════
//  RADAR CHART PAINTER
// ══════════════════════════════════════════════════════════

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.labels});
  final List<String> labels;
  static const _scores = [8.0, 9.0, 7.0, 8.0, 6.0, 8.0];
  static const _maxScore = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;
    final n = _scores.length;

    Offset pt(int i, double r) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      return Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
    }

    final gridPaint = Paint()..color = Colors.white.withValues(alpha: 0.12)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (final frac in [0.2, 0.4, 0.6, 0.8, 1.0]) {
      final path = Path();
      for (int i = 0; i < n; i++) {
        final p = pt(i, radius * frac);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (int i = 0; i < n; i++) {
      canvas.drawLine(center, pt(i, radius), gridPaint);
    }

    // Threshold 35/60
    final threshPaint = Paint()..color = const Color(0x40FFC832)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final threshPath = Path();
    for (int i = 0; i < n; i++) {
      final p = pt(i, radius * 0.583);
      i == 0 ? threshPath.moveTo(p.dx, p.dy) : threshPath.lineTo(p.dx, p.dy);
    }
    threshPath.close();
    canvas.drawPath(threshPath, threshPaint);

    // Data
    final dataFill = Paint()..color = const Color(0x404A9E4A)..style = PaintingStyle.fill;
    final dataStroke = Paint()..color = const Color(0xFF4A9E4A)..style = PaintingStyle.stroke..strokeWidth = 2.5;
    final dataPath = Path();
    for (int i = 0; i < n; i++) {
      final p = pt(i, radius * _scores[i] / _maxScore);
      i == 0 ? dataPath.moveTo(p.dx, p.dy) : dataPath.lineTo(p.dx, p.dy);
    }
    dataPath.close();
    canvas.drawPath(dataPath, dataFill);
    canvas.drawPath(dataPath, dataStroke);

    final dotPaint = Paint()..color = const Color(0xFF4A9E4A);
    final dotBorder = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2;
    for (int i = 0; i < n; i++) {
      final p = pt(i, radius * _scores[i] / _maxScore);
      canvas.drawCircle(p, 4, dotPaint);
      canvas.drawCircle(p, 4, dotBorder);
    }

    for (int i = 0; i < n; i++) {
      final lp = pt(i, radius + 26);
      final tp = TextPainter(
        text: TextSpan(
          text: '${labels[i]}\n${_scores[i].toInt()}/10',
          style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600, height: 1.4),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lp.dx - tp.width / 2, lp.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => oldDelegate.labels != labels;
}

// ══════════════════════════════════════════════════════════
//  STAGGERED ENTRY ANIMATION
//  Wraps a child and animates it in with fade + slide-up
//  after a configurable delay.
// ══════════════════════════════════════════════════════════

class _StaggerIn extends StatefulWidget {
  const _StaggerIn({
    super.key,
    required this.child,
    required this.delay,
    this.duration = const Duration(milliseconds: 450),
    this.offset = 30.0,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  State<_StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<_StaggerIn> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: AnimatedBuilder(
        animation: _slide,
        builder: (_, child) => Transform.translate(offset: _slide.value, child: child),
        child: widget.child,
      ),
    );
  }
}

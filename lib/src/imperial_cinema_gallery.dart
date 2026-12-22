import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Original Royal Village Imperial footage; encoded for offline mobile playback.
const imperialCinemaClips = <String>[
  'assets/videos/imperial/71736.mp4',
  'assets/videos/imperial/71737.mp4',
  'assets/videos/imperial/71738.mp4',
  'assets/videos/imperial/71740.mp4',
  'assets/videos/imperial/71741.mp4',
  'assets/videos/imperial/71742.mp4',
  'assets/videos/imperial/71743.mp4',
  'assets/videos/imperial/71744.mp4',
  'assets/videos/imperial/71745.mp4',
];

class ImperialCinemaGalleryPage extends StatefulWidget {
  const ImperialCinemaGalleryPage({super.key});

  @override
  State<ImperialCinemaGalleryPage> createState() =>
      _ImperialCinemaGalleryPageState();
}

class _ImperialCinemaGalleryPageState
    extends State<ImperialCinemaGalleryPage> with WidgetsBindingObserver {
  static const gold = Color(0xFFE7C77D);
  VideoPlayerController? _controller;
  int _index = 0;
  int _generation = 0;
  bool _loading = true;
  bool _failed = false;
  bool _muted = false;
  bool _advanceScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open(0);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _controller?.pause();
    }
  }

  Future<void> _open(int index) async {
    final generation = ++_generation;
    final old = _controller;
    old?.removeListener(_tick);
    setState(() {
      _index = index;
      _controller = null;
      _loading = true;
      _failed = false;
      _advanceScheduled = false;
    });
    if (old != null) {
      await old.dispose();
    }
    if (!mounted || generation != _generation) return;
    final next = VideoPlayerController.asset(imperialCinemaClips[index]);
    try {
      await next.initialize();
      if (!mounted || generation != _generation) {
        await next.dispose();
        return;
      }
      await next.setLooping(false);
      await next.setVolume(_muted ? 0 : 1);
      if (!mounted || generation != _generation) {
        await next.dispose();
        return;
      }
      next.addListener(_tick);
      setState(() {
        _controller = next;
        _loading = false;
      });
      if (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await next.play();
      }
    } catch (_) {
      next.removeListener(_tick);
      if (mounted && generation == _generation) {
        setState(() {
          _controller = null;
          _loading = false;
          _failed = true;
        });
      }
      await next.dispose();
    }
  }

  void _tick() {
    if (!mounted) return;
    final v = _controller?.value;
    if (v == null) return;
    if (v.hasError) {
      if (!_failed) setState(() => _failed = true);
      return;
    }
    setState(() {});
    if (!_advanceScheduled && v.isInitialized && !v.isPlaying &&
        v.duration > Duration.zero && v.position >= v.duration &&
        _index < imperialCinemaClips.length - 1) {
      _advanceScheduled = true;
      final generation = _generation;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _generation == generation) _open(_index + 1);
      });
    }
  }

  Future<void> _playPause() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      if (c.value.position >= c.value.duration) {
        await c.seekTo(Duration.zero);
      }
      await c.play();
    }
  }

  Future<void> _toggleMute() async {
    setState(() => _muted = !_muted);
    await _controller?.setVolume(_muted ? 0 : 1);
  }

  String _clock(Duration duration) {
    final m = duration.inMinutes.toString();
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++_generation;
    final c = _controller;
    _controller = null;
    c?.removeListener(_tick);
    c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final v = c?.value;
    final ready = v?.isInitialized == true && !_failed;
    final duration = ready ? v!.duration : Duration.zero;
    final position = ready ? v!.position : Duration.zero;
    final max = duration.inMilliseconds.clamp(1, 86400000).toDouble();
    final progress = position.inMilliseconds.clamp(0, max).toDouble();
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(fit: StackFit.expand, children: [
          if (_loading)
            const Center(child: CircularProgressIndicator(color: gold))
          else if (_failed || !ready || c == null)
            Center(child: OutlinedButton.icon(
              onPressed: () => _open(_index),
              icon: const Icon(Icons.refresh, color: gold),
              label: const Text('تلاش مجدد', style: TextStyle(color: gold)),
            ))
          else
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _playPause,
              onHorizontalDragEnd: (details) {
                final speed = details.primaryVelocity ?? 0;
                if (speed < -100 && _index < imperialCinemaClips.length - 1) {
                  _open(_index + 1);
                } else if (speed > 100 && _index > 0) {
                  _open(_index - 1);
                }
              },
              child: Center(child: TweenAnimationBuilder<double>(
                key: ValueKey(_index),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 320),
                builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
                child: AspectRatio(
                  aspectRatio: v!.aspectRatio,
                  child: VideoPlayer(c),
                ),
              )),
            ),
          Positioned(top: 0, left: 0, right: 0, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: const BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xF2000000), Color(0x00000000)],
            )),
            child: Row(children: [
              IconButton(
                tooltip: 'بازگشت',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: gold),
              ),
              const Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('RV IMPERIAL CLASSIQUE', textAlign: TextAlign.center,
                  style: TextStyle(color: gold, fontFamily: 'serif',
                    fontSize: 17, fontWeight: FontWeight.w600)),
                Text('CINEMA  •  VVVIP', style: TextStyle(
                  color: gold, fontSize: 10, letterSpacing: 2)),
              ])),
              Padding(padding: const EdgeInsets.all(8), child: Text(
                '${_index + 1} / ${imperialCinemaClips.length}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: gold, fontSize: 14),
              )),
            ]),
          )),
          Positioned(bottom: 0, left: 0, right: 0, child: Container(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
            decoration: const BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xF5000000)],
            )),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Directionality(textDirection: TextDirection.ltr, child: Row(children: [
                Text(_clock(position), style: const TextStyle(color: Colors.white70)),
                Expanded(child: Slider(
                  min: 0, max: max, value: progress,
                  activeColor: gold, inactiveColor: const Color(0xFF504838),
                  onChanged: ready ? (value) => c?.seekTo(
                    Duration(milliseconds: value.round())) : null,
                )),
                Text(_clock(duration), style: const TextStyle(color: Colors.white70)),
              ])),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(
                  tooltip: 'ویدیوی قبلی',
                  onPressed: _index > 0 ? () => _open(_index - 1) : null,
                  icon: const Icon(Icons.skip_previous, size: 30),
                  color: gold,
                ),
                IconButton(
                  tooltip: v?.isPlaying == true ? 'توقف' : 'پخش',
                  onPressed: ready ? _playPause : null,
                  icon: Icon(v?.isPlaying == true ? Icons.pause_circle_filled :
                    Icons.play_circle_filled, size: 43),
                  color: gold,
                ),
                IconButton(
                  tooltip: 'ویدیوی بعدی',
                  onPressed: _index < imperialCinemaClips.length - 1
                      ? () => _open(_index + 1) : null,
                  icon: const Icon(Icons.skip_next, size: 30),
                  color: gold,
                ),
                IconButton(
                  tooltip: _muted ? 'فعال کردن صدا' : 'قطع صدا',
                  onPressed: _toggleMute,
                  icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
                  color: gold,
                ),
              ]),
              Wrap(alignment: WrapAlignment.center, spacing: 4, children: [
                for (var index = 0; index < imperialCinemaClips.length; index++)
                  GestureDetector(
                    onTap: index == _index ? null : () => _open(index),
                    child: Semantics(button: true, selected: index == _index,
                      label: 'ویدیوی ${index + 1}',
                      child: Container(
                        width: 30, height: 30, alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: gold),
                          color: index == _index ? gold : const Color(0x77031C15),
                        ),
                        child: Text('${index + 1}', style: TextStyle(
                          color: index == _index ? Colors.black : gold,
                          fontWeight: FontWeight.bold)),
                      )),
                  ),
              ]),
            ]),
          )),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../services/background_music.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Session videos and comic pages. The screen is opened from the Learn tab's
/// Examples section.
class LessonMediaScreen extends StatefulWidget {
  final int sessionId;
  const LessonMediaScreen({super.key, required this.sessionId});

  @override
  State<LessonMediaScreen> createState() => _LessonMediaScreenState();
}

class _LessonMediaScreenState extends State<LessonMediaScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  String? get _videoAsset => switch (widget.sessionId) {
        1 => 'assets/media/session_1_video.mp4',
        2 => 'assets/media/session_2_video.mp4',
        3 => 'assets/media/session_3_video.mp4',
        4 => 'assets/media/session_4_video.mp4',
        6 => 'assets/media/session_6_video.mp4',
        _ => null,
      };

  List<String> get _comicAssets => switch (widget.sessionId) {
        1 => const [
            'assets/media/session_1_comic_page_1.png',
            'assets/media/session_1_comic_page_2.png',
          ],
        2 => const [
            'assets/media/session_2_comic_page_1.png',
            'assets/media/session_2_comic_page_2.png',
            'assets/media/session_2_comic_page_3.png',
            'assets/media/session_2_comic_page_4.png',
          ],
        3 => const [
            'assets/media/session_3_comic_page_1.png',
            'assets/media/session_3_comic_page_2.png',
            'assets/media/session_3_comic_page_3.png',
            'assets/media/session_3_comic_page_4.png',
            'assets/media/session_3_comic_page_5.png',
          ],
        5 => const [
            'assets/media/session_5_comic_page_1.png',
            'assets/media/session_5_comic_page_2.png',
            'assets/media/session_5_comic_page_3.png',
            'assets/media/session_5_comic_page_4.png',
          ],
        6 => const [
            'assets/media/session_6_comic_page_1.png',
            'assets/media/session_6_comic_page_2.png',
            'assets/media/session_6_comic_page_3.png',
          ],
        7 => const [
            'assets/media/session_7_comic_page_1.png',
            'assets/media/session_7_comic_page_2.png',
            'assets/media/session_7_comic_page_3.png',
            'assets/media/session_7_comic_page_4.png',
          ],
        _ => const [],
      };

  late final TabController _tabs;
  late final PageController _comicPages;

  VideoPlayerController? _video;
  String? _videoError;
  bool _loadingVideo = true;
  bool _videoWasPlaying = false;
  bool _fullscreen = false;
  int _comicPage = 0;

  bool get _hasMedia => _videoAsset != null;
  bool get _hasComics => _comicAssets.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabs = TabController(length: _hasComics && _hasMedia ? 2 : 1, vsync: this);
    _tabs.addListener(_onTabChanged);
    _comicPages = PageController();
    if (_hasMedia) _loadVideo();
  }

  Future<void> _loadVideo() async {
    final controller = VideoPlayerController.asset(_videoAsset!);
    _video = controller;
    try {
      await controller.initialize();
      await controller.setLooping(false);
      controller.addListener(_syncMusicWithVideo);
      if (!mounted) {
        controller.removeListener(_syncMusicWithVideo);
        await controller.dispose();
        return;
      }
      setState(() => _loadingVideo = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingVideo = false;
        _videoError = '$error';
      });
    }
  }

  void _syncMusicWithVideo() {
    final playing = _video?.value.isPlaying ?? false;
    if (playing == _videoWasPlaying) return;
    _videoWasPlaying = playing;
    if (playing) {
      BackgroundMusic.instance.pauseForMedia();
    } else {
      BackgroundMusic.instance.resumeAfterMedia();
    }
  }

  void _onTabChanged() {
    if (_tabs.index != 0 && (_video?.value.isPlaying ?? false)) {
      _video?.pause();
      BackgroundMusic.instance.resumeAfterMedia();
    }
  }

  void _togglePlayback(VideoPlayerController video) {
    final value = video.value;
    if (value.isPlaying) {
      video.pause();
      BackgroundMusic.instance.resumeAfterMedia();
    } else {
      BackgroundMusic.instance.pauseForMedia();
      if (value.position >= value.duration) {
        video.seekTo(Duration.zero);
      }
      video.play();
    }
  }

  Future<void> _enterFullscreen() async {
    if (_fullscreen) return;
    setState(() => _fullscreen = true);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _exitFullscreen() async {
    if (!_fullscreen) return;
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (!mounted) return;
    setState(() => _fullscreen = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _video?.pause();
  }

  @override
  void dispose() {
    if (_fullscreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    WidgetsBinding.instance.removeObserver(this);
    _tabs.removeListener(_onTabChanged);
    BackgroundMusic.instance.resumeAfterMedia();
    _video?.removeListener(_syncMusicWithVideo);
    _video?.dispose();
    _tabs.dispose();
    _comicPages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasComics = _hasComics;
    final hasTabs = hasComics && _hasMedia;
    return PopScope(
      canPop: !_fullscreen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _fullscreen) _exitFullscreen();
      },
      child: _fullscreen
          ? _fullscreenScaffold()
          : Scaffold(
              appBar: AppBar(
                title: Text(
                  l10n(
                    context,
                    hasComics
                        ? (_hasMedia ? 'Videos & Comics' : 'Comics')
                        : 'Video',
                    hasComics
                        ? (_hasMedia ? 'Mga Video at Komiks' : 'Komiks')
                        : 'Video',
                  ),
                ),
                bottom: hasTabs
                    ? TabBar(
                        controller: _tabs,
                        indicatorColor: C.orange,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white70,
                        tabs: [
                          Tab(
                            icon: const Icon(Icons.play_circle_fill_rounded),
                            text: l10n(context, 'Video', 'Video'),
                          ),
                          Tab(
                            icon: const Icon(Icons.menu_book_rounded),
                            text: l10n(context, 'Comics', 'Komiks'),
                          ),
                        ],
                      )
                    : null,
              ),
              body: hasTabs
                  ? TabBarView(
                      controller: _tabs,
                      children: [_videoTab(), _comicsTab()],
                    )
                  : hasComics
                      ? _comicsTab()
                      : _videoTab(),
            ),
    );
  }

  Widget _fullscreenScaffold() {
    final video = _video;
    if (video == null || !video.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }
    final aspectRatio =
        video.value.aspectRatio > 0 ? video.value.aspectRatio : 16 / 9;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: video,
        builder: (context, value, child) => Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: VideoPlayer(video),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(8, topInset + 6, 8, 22),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.transparent],
                  ),
                ),
                child: Row(children: [
                  IconButton(
                    onPressed: _exitFullscreen,
                    tooltip: l10n(
                        context, 'Exit fullscreen', 'Lumabas sa fullscreen'),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black45,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.fullscreen_exit_rounded),
                  ),
                  const Spacer(),
                  Text(
                    l10n(
                      context,
                      'Session ${widget.sessionId} video',
                      'Video ng Sesyon ${widget.sessionId}',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                ]),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(10, 30, 10, bottomInset + 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VideoProgressIndicator(
                      video,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: C.orange,
                        bufferedColor: Colors.white54,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    Row(children: [
                      IconButton(
                        iconSize: 38,
                        color: Colors.white,
                        tooltip: value.isPlaying
                            ? l10n(context, 'Pause', 'I-pause')
                            : l10n(context, 'Play', 'I-play'),
                        onPressed: () => _togglePlayback(video),
                        icon: Icon(value.isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _videoTab() {
    if (!_hasMedia) {
      return _message(
        icon: Icons.videocam_off_rounded,
        title: l10n(context, 'No video yet', 'Wala pang video'),
        body: l10n(
          context,
          'A video for this session will be added soon.',
          'Magdadagdag ng video para sa sesyong ito sa lalong madaling panahon.',
        ),
      );
    }
    if (_videoError != null) {
      return _message(
        icon: Icons.error_outline_rounded,
        title: l10n(context, 'Video could not load', 'Hindi ma-load ang video'),
        body: l10n(
          context,
          'Please try opening the video again.',
          'Subukang buksan muli ang video.',
        ),
      );
    }
    final video = _video;
    if (_loadingVideo || video == null || !video.value.isInitialized) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(l10n(context, 'Loading video…', 'Naglo-load ng video…')),
        ]),
      );
    }

    final aspectRatio =
        video.value.aspectRatio > 0 ? video.value.aspectRatio : 16 / 9;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        AppCard(
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: VideoPlayer(video),
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: video,
              builder: (context, value, child) => Column(children: [
                VideoProgressIndicator(
                  video,
                  allowScrubbing: true,
                  colors: const VideoProgressColors(
                    playedColor: C.orange,
                    bufferedColor: Color(0xFFB9D9EF),
                    backgroundColor: Color(0xFFE3EEF6),
                  ),
                ),
                Row(children: [
                  IconButton(
                    iconSize: 46,
                    color: C.orange,
                    tooltip: value.isPlaying
                        ? l10n(context, 'Pause', 'I-pause')
                        : l10n(context, 'Play', 'I-play'),
                    onPressed: () => _togglePlayback(video),
                    icon: Icon(value.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded),
                  ),
                  Expanded(
                    child: Text(
                      value.isPlaying
                          ? l10n(context, 'Playing', 'Tumutugtog')
                          : l10n(context, 'Tap play to watch',
                              'Pindutin ang play para manood'),
                      style: TextStyle(color: subText(context), fontSize: 12),
                    ),
                  ),
                  Text(
                    '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                    style: TextStyle(color: subText(context), fontSize: 12),
                  ),
                  IconButton(
                    color: C.orange,
                    tooltip: l10n(context, 'Fullscreen landscape',
                        'Fullscreen na pahiga'),
                    onPressed: _enterFullscreen,
                    icon: const Icon(Icons.fullscreen_rounded),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Text(
          l10n(
            context,
            'Session ${widget.sessionId} video',
            'Video ng Sesyon ${widget.sessionId}',
          ),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 4),
        Text(
          l10n(
            context,
            _hasComics
                ? 'Watch the short lesson video, then open the Comics tab for the illustrated story.'
                : 'Watch the short lesson video for this session.',
            _hasComics
                ? 'Panoorin ang maikling video, pagkatapos buksan ang tab na Komiks para sa kuwentong may larawan.'
                : 'Panoorin ang maikling video para sa sesyong ito.',
          ),
          style: TextStyle(color: subText(context), height: 1.35),
        ),
      ],
    );
  }

  Widget _comicsTab() {
    final comics = _comicAssets;
    if (comics.isEmpty) {
      return _message(
        icon: Icons.menu_book_rounded,
        title: l10n(context, 'No comics yet', 'Wala pang komiks'),
        body: l10n(
          context,
          'Comic pages for this session will be added soon.',
          'Magdadagdag ng komiks para sa sesyong ito sa lalong madaling panahon.',
        ),
      );
    }
    return Column(children: [
      Expanded(
        child: PageView.builder(
          controller: _comicPages,
          itemCount: comics.length,
          onPageChanged: (page) => setState(() => _comicPage = page),
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.all(18),
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    comics[index],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(
              onPressed: _comicPage > 0
                  ? () => _comicPages.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      )
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              l10n(
                context,
                'Page ${_comicPage + 1} of ${comics.length}',
                'Pahina ${_comicPage + 1} ng ${comics.length}',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _comicPage < comics.length - 1
                  ? () => _comicPages.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      )
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ]),
          Text(
            l10n(context, 'Pinch to zoom', 'I-pinch para lumaki'),
            style: TextStyle(color: subText(context), fontSize: 11),
          ),
        ]),
      ),
    ]);
  }

  Widget _message({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 52, color: C.orange),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(body,
              textAlign: TextAlign.center,
              style: TextStyle(color: subText(context), height: 1.35)),
        ]),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

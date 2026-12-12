import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/arcade_sfx_service.dart';
import '../data/guess_who_api.dart';
import '../data/guess_who_bot_pool.dart';
import '../domain/guess_who_models.dart';

const Object _keep = Object();

class GuessWhoState {
  const GuessWhoState({
    this.phase = GwPhase.lobby,
    this.vsBot = false,
    this.nickname = '',
    this.code,
    this.rivalName,
    this.board = const [],
    this.mySecretId,
    this.rivalSecretId,
    this.myTurn = false,
    this.crossed = const {},
    this.asked = const {},
    this.elimDelays = const {},
    this.toast,
    this.turns = 0,
    this.iWon,
    this.guessMode = false,
    this.busy = false,
    this.error,
  });

  final GwPhase phase;
  final bool vsBot;
  final String nickname;
  final String? code;
  final String? rivalName;
  final List<GwCharacter> board;
  final int? mySecretId;
  final int? rivalSecretId;
  final bool myTurn;
  final Set<int> crossed;
  final Set<String> asked;

  /// Stagger delay in ms per newly eliminated card id.
  final Map<int, int> elimDelays;
  final String? toast;
  final int turns;
  final bool? iWon;
  final bool guessMode;
  final bool busy;
  final String? error;

  int get remaining => board.length - crossed.length;

  GwCharacter? byId(int? id) {
    for (final c in board) {
      if (c.id == id) return c;
    }
    return null;
  }

  GuessWhoState copyWith({
    GwPhase? phase,
    bool? vsBot,
    String? nickname,
    Object? code = _keep,
    Object? rivalName = _keep,
    List<GwCharacter>? board,
    Object? mySecretId = _keep,
    Object? rivalSecretId = _keep,
    bool? myTurn,
    Set<int>? crossed,
    Set<String>? asked,
    Map<int, int>? elimDelays,
    Object? toast = _keep,
    int? turns,
    Object? iWon = _keep,
    bool? guessMode,
    bool? busy,
    Object? error = _keep,
  }) => GuessWhoState(
    phase: phase ?? this.phase,
    vsBot: vsBot ?? this.vsBot,
    nickname: nickname ?? this.nickname,
    code: identical(code, _keep) ? this.code : code as String?,
    rivalName: identical(rivalName, _keep)
        ? this.rivalName
        : rivalName as String?,
    board: board ?? this.board,
    mySecretId: identical(mySecretId, _keep)
        ? this.mySecretId
        : mySecretId as int?,
    rivalSecretId: identical(rivalSecretId, _keep)
        ? this.rivalSecretId
        : rivalSecretId as int?,
    myTurn: myTurn ?? this.myTurn,
    crossed: crossed ?? this.crossed,
    asked: asked ?? this.asked,
    elimDelays: elimDelays ?? this.elimDelays,
    toast: identical(toast, _keep) ? this.toast : toast as String?,
    turns: turns ?? this.turns,
    iWon: identical(iWon, _keep) ? this.iWon : iWon as bool?,
    guessMode: guessMode ?? this.guessMode,
    busy: busy ?? this.busy,
    error: identical(error, _keep) ? this.error : error as String?,
  );
}

final guessWhoControllerProvider =
    NotifierProvider.autoDispose<GuessWhoController, GuessWhoState>(
      GuessWhoController.new,
    );

class GuessWhoController extends AutoDisposeNotifier<GuessWhoState> {
  static const Duration pollEvery = Duration(milliseconds: 1500);
  static const Duration _botThink = Duration(milliseconds: 1300);

  final Random _rng = Random();
  Timer? _poll;
  Timer? _botTimer;
  bool _alive = true;
  bool _inFlight = false;
  int _processed = 0;

  int _botSecret = 0;
  List<int> _botCands = [];
  final Set<String> _botAsked = {};

  @override
  GuessWhoState build() {
    _alive = true;
    ref.onDispose(() {
      _alive = false;
      _stopTimers();
    });
    return const GuessWhoState(nickname: 'Player');
  }

  GuessWhoApi get _api => ref.read(guessWhoApiProvider);

  void _stopTimers() {
    _poll?.cancel();
    _poll = null;
    _botTimer?.cancel();
    _botTimer = null;
  }

  void _sfx(ArcadeSound s) => ref.read(arcadeSfxServiceProvider).play(s);

  String get _name {
    final n = state.nickname.trim();
    return n.isEmpty ? 'Player' : (n.length > 24 ? n.substring(0, 24) : n);
  }

  void setNickname(String v) => state = state.copyWith(nickname: v);

  void clearError() => state = state.copyWith(error: null);

  void leave() {
    _stopTimers();
    _processed = 0;
    state = GuessWhoState(nickname: state.nickname);
  }

  void rematch() {
    if (state.vsBot) {
      playBot();
    } else {
      leave();
      createRoom();
    }
  }

  // ---- Bot mode -----------------------------------------------------------

  void playBot() {
    _stopTimers();
    final pool = [...guessWhoBotPool]..shuffle(_rng);
    final board = pool.take(16).toList();
    _botSecret = board[_rng.nextInt(board.length)].id;
    _botCands = [for (final c in board) c.id];
    _botAsked.clear();
    state = GuessWhoState(
      phase: GwPhase.pick,
      vsBot: true,
      nickname: state.nickname,
      rivalName: 'Rival Bot',
      board: board,
    );
  }

  void _botAsk(GwTrait t) {
    final secret = state.byId(_botSecret)!;
    final answer = secret.traits.contains(t.key);
    _applyAnswer(t, answer);
    state = state.copyWith(turns: state.turns + 1, myTurn: false);
    _botTimer = Timer(_botThink, _botTurn);
  }

  void _botTurn() {
    if (!_alive || state.phase != GwPhase.playing || state.myTurn) return;
    final mine = state.byId(state.mySecretId);
    if (mine == null) return;
    final n = _botCands.length;
    final options = <GwTrait>[];
    var bestScore = 1 << 20;
    for (final t in GwTrait.values) {
      if (_botAsked.contains(t.key)) continue;
      final yes = _botCands
          .where((id) => state.byId(id)!.traits.contains(t.key))
          .length;
      if (yes == 0 || yes == n) continue;
      final score = (2 * yes - n).abs();
      if (score < bestScore) {
        bestScore = score;
        options
          ..clear()
          ..add(t);
      } else if (score == bestScore) {
        options.add(t);
      }
    }
    final shouldGuess =
        n <= 1 || options.isEmpty || (n <= 3 && _rng.nextInt(100) < 35);
    if (shouldGuess) {
      final id = _botCands[_rng.nextInt(n)];
      final c = state.byId(id)!;
      if (id == mine.id) {
        state = state.copyWith(
          toast: 'Rival guessed ${c.name}. Correct!',
          rivalSecretId: _botSecret,
        );
        _finish(false);
      } else {
        state = state.copyWith(
          toast: 'Rival guessed ${c.name}. Wrong!',
          rivalSecretId: _botSecret,
        );
        _finish(true);
      }
      return;
    }
    final t = options[_rng.nextInt(options.length)];
    _botAsked.add(t.key);
    final answer = mine.traits.contains(t.key);
    _botCands = _botCands
        .where((id) => state.byId(id)!.traits.contains(t.key) == answer)
        .toList();
    state = state.copyWith(
      myTurn: true,
      toast: 'Rival asked: ${t.question} -> ${answer ? 'YES' : 'NO'}',
    );
  }

  // ---- Online rooms -------------------------------------------------------

  Future<void> createRoom() => _online(() => _api.create(_name));

  Future<void> joinRoom(String code) {
    final c = code.trim().toUpperCase();
    if (c.length != 6) {
      state = state.copyWith(error: 'Room codes are 6 characters.');
      return Future.value();
    }
    return _online(() => _api.join(c, _name));
  }

  Future<void> _online(Future<GwRoom> Function() call) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, error: null);
    try {
      final room = await call();
      if (!_alive) return;
      _processed = 0;
      state = GuessWhoState(
        nickname: state.nickname,
        code: room.code,
        board: const [],
      );
      _applyRoom(room);
      _startPolling();
    } on GuessWhoApiException catch (e) {
      if (_alive) state = state.copyWith(busy: false, error: e.message);
    }
  }

  void _startPolling() {
    _poll ??= Timer.periodic(pollEvery, (_) => _tick());
  }

  Future<void> _tick() async {
    final code = state.code;
    if (!_alive || _inFlight || state.busy || code == null || state.vsBot) {
      return;
    }
    final needsPoll = switch (state.phase) {
      GwPhase.waitingJoin || GwPhase.waitingRival => true,
      GwPhase.playing => !state.myTurn,
      _ => false,
    };
    if (state.phase == GwPhase.finished) {
      _stopTimers();
      return;
    }
    if (!needsPoll) return;
    _inFlight = true;
    try {
      final room = await _api.fetch(code);
      if (_alive) _applyRoom(room);
    } on GuessWhoApiException {
      // Transient network failures: keep polling.
    } finally {
      _inFlight = false;
    }
  }

  Future<void> _act(Future<GwRoom> Function(String code) call) async {
    final code = state.code;
    if (code == null || state.busy) return;
    state = state.copyWith(busy: true, error: null, guessMode: false);
    try {
      final room = await call(code);
      if (_alive) _applyRoom(room);
    } on GuessWhoApiException catch (e) {
      if (_alive) state = state.copyWith(busy: false, error: e.message);
    }
  }

  void _applyRoom(GwRoom r) {
    final board = r.board.isEmpty ? state.board : r.board;
    final GwPhase phase;
    if (r.finished) {
      phase = GwPhase.finished;
    } else if (!r.hasRival) {
      phase = GwPhase.waitingJoin;
    } else if (r.yourSecretId == null) {
      phase = GwPhase.pick;
    } else if (!(r.p1Picked && r.p2Picked)) {
      phase = GwPhase.waitingRival;
    } else {
      phase = GwPhase.playing;
    }

    final crossed = {...state.crossed};
    final asked = {...state.asked};
    final delays = <int, int>{};
    String? toast = state.toast;
    var newlyCrossed = 0;
    for (var i = _processed; i < r.history.length; i++) {
      final e = r.history[i];
      final trait = GwTrait.fromKey(e.traitKey);
      if (e.actor == r.you) {
        if (e.isAsk && trait != null) {
          asked.add(trait.key);
          final answer = e.answer;
          if (answer != null) {
            var count = 0;
            for (final c in board) {
              // Unknown characters (no local trait data) stay in play.
              if (c.traits.isEmpty || crossed.contains(c.id)) continue;
              if (c.traits.contains(trait.key) != answer) {
                crossed.add(c.id);
                delays[c.id] = count * 70;
                count++;
              }
            }
            newlyCrossed += count;
            toast =
                '${trait.question} -> ${answer ? 'YES' : 'NO'}! '
                '$count eliminated';
          }
        }
      } else if (e.isAsk && trait != null) {
        toast =
            'Rival asked: ${trait.question} -> '
            '${e.answer == true ? 'YES' : 'NO'}';
      }
    }
    _processed = r.history.length;
    if (newlyCrossed > 0) _eliminationFeedback();

    final iWon = r.finished ? r.winner == r.you : null;
    final justFinished = r.finished && state.phase != GwPhase.finished;
    state = state.copyWith(
      phase: phase,
      code: r.code,
      rivalName: r.rivalName,
      board: board,
      mySecretId: r.yourSecretId,
      rivalSecretId: r.finished ? r.rivalSecretId : null,
      myTurn: phase == GwPhase.playing && r.isYourTurn,
      crossed: crossed,
      asked: asked,
      elimDelays: delays,
      toast: toast,
      turns: r.history
          .where((e) => e.actor == r.you && e.type != 'pick')
          .length,
      iWon: iWon,
      busy: false,
    );
    if (justFinished) {
      _stopTimers();
      _sfx(iWon == true ? ArcadeSound.win : ArcadeSound.lose);
    }
  }

  // ---- Shared actions -----------------------------------------------------

  void pickCharacter(int id) {
    if (state.busy || state.mySecretId != null) return;
    if (state.vsBot) {
      _sfx(ArcadeSound.tap);
      state = state.copyWith(
        mySecretId: id,
        phase: GwPhase.playing,
        myTurn: true,
        toast: 'Secret locked in. Ask away!',
      );
    } else {
      _act((code) => _api.pick(code, id));
    }
  }

  void ask(GwTrait t) {
    if (!state.myTurn || state.busy || state.asked.contains(t.key)) return;
    if (state.vsBot) {
      _botAsk(t);
    } else {
      _act((code) => _api.ask(code, t.key));
    }
  }

  void guess(int id) {
    if (!state.myTurn || state.busy) return;
    if (state.vsBot) {
      final correct = id == _botSecret;
      final name = state.byId(id)?.name ?? 'that character';
      state = state.copyWith(
        turns: state.turns + 1,
        rivalSecretId: _botSecret,
        toast: correct ? 'You nailed $name!' : 'Not $name. Wrong guess!',
      );
      _finish(correct);
    } else {
      _act((code) => _api.guess(code, id));
    }
  }

  void toggleCross(int id) {
    if (state.phase != GwPhase.playing) return;
    final next = {...state.crossed};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(crossed: next, elimDelays: const {});
  }

  void setGuessMode(bool on) => state = state.copyWith(guessMode: on);

  void _applyAnswer(GwTrait t, bool answer) {
    final crossed = {...state.crossed};
    final delays = <int, int>{};
    var count = 0;
    for (final c in state.board) {
      if (crossed.contains(c.id)) continue;
      if (c.traits.contains(t.key) != answer) {
        crossed.add(c.id);
        delays[c.id] = count * 70;
        count++;
      }
    }
    if (count > 0) _eliminationFeedback();
    state = state.copyWith(
      crossed: crossed,
      elimDelays: delays,
      asked: {...state.asked, t.key},
      toast: '${t.question} -> ${answer ? 'YES' : 'NO'}! $count eliminated',
    );
  }

  void _eliminationFeedback() {
    _sfx(ArcadeSound.tap);
    HapticFeedback.mediumImpact();
  }

  void _finish(bool won) {
    _stopTimers();
    state = state.copyWith(
      phase: GwPhase.finished,
      iWon: won,
      myTurn: false,
      guessMode: false,
    );
    _sfx(won ? ArcadeSound.win : ArcadeSound.lose);
  }
}

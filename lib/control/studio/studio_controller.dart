import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import '../settings/notification_service.dart';
import '../settings/settings_controller.dart';

class StudioState {
  final String currentMode;
  final bool isRunning;
  final int sessionCounter;
  final int remainingSeconds;
  final int maxSeconds;

  StudioState({
    required this.currentMode,
    required this.isRunning,
    required this.sessionCounter,
    required this.remainingSeconds,
    required this.maxSeconds,
  });

  // Creiamo una copia ESATTA dello stato (da utilizzare per il RiverPod)
  StudioState copyWith({
    String? currentMode,
    bool? isRunning,
    int? sessionCounter,
    int? remainingSeconds,
    int? maxSeconds,
  }) {
    return StudioState(
      currentMode: currentMode ?? this.currentMode,
      isRunning: isRunning ?? this.isRunning,
      sessionCounter: sessionCounter ?? this.sessionCounter,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      maxSeconds: maxSeconds ?? this.maxSeconds,
    );
  }
}

class StudioNotifier extends Notifier<StudioState> {
  late StopWatchTimer _packageTimer;

  @override
  StudioState build() {
    _packageTimer = StopWatchTimer(
      mode: StopWatchMode.countDown,
      presetMillisecond: 1500 * 1000,
    );

    _packageTimer.rawTime.listen((value) {
      final actualSeconds = (value / 1000).ceil();
      if (actualSeconds != state.remainingSeconds && state.isRunning) {
        state = state.copyWith(remainingSeconds: actualSeconds);
      }
    });

    _packageTimer.fetchEnded.listen((_) {
      if (state.isRunning) {
        handleTimerComplete();
      }
    });

    ref.onDispose(() => _packageTimer.dispose());

    return StudioState(
      currentMode: "Focus",
      isRunning: false,
      sessionCounter: 1,
      remainingSeconds: 1500,
      maxSeconds: 1500,
    );
  }


  // Metodo per poter mettere in Avvio e Pausa il timer
  void toggleTimer() {
    if (state.isRunning) {
      _packageTimer.onStopTimer();
      state = state.copyWith(isRunning: false);
    } else {
      _packageTimer.onStartTimer();
      state = state.copyWith(isRunning: true);
    }
  }

  // Metodo per annullare la sessione di studio
  void stopSession() {
    _packageTimer.onStopTimer();
    _packageTimer.onResetTimer();

    int resetSeconds = state.currentMode == "Focus" ? 1500 : (state.currentMode == "Corta" ? 300 : 900);

    // N.B.: Per evitare di accumulare i minuti tra una sessione all'altra impostiamo "add: false"
    _packageTimer.clearPresetTime();
    _packageTimer.setPresetSecondTime(resetSeconds, add: false);

    state = state.copyWith(isRunning: false, remainingSeconds: resetSeconds);
  }

  // Metodo che rileva la fine del timer e passa alla sessione/pausa automaticamente
  void updateMode(String mode) {
    if (state.isRunning) return;

    int seconds = mode == "Focus" ? 1500 : (mode == "Corta" ? 300 : 900);

    //Anche qui impostiamo add: false per evitare di accumulare i minuti di studio
    _packageTimer.clearPresetTime();
    _packageTimer.setPresetSecondTime(seconds, add: false);
    _packageTimer.onResetTimer();

    state = state.copyWith(currentMode: mode, remainingSeconds: seconds);
  }

  // Metodo per poter saltare la sessione di studio e passare direttamente alla pausa (corta o lunga, in base al numero di sessioni di studio effettuate)
  void handleTimerComplete() {
    _packageTimer.onStopTimer();
    _packageTimer.onResetTimer();

    // definiamo il testo della notifica in base a cosa è appena terminato
    String titoloNotifica = state.currentMode == "Focus" ? "Sessione completata!" : "Pausa terminata!";
    String corpoNotifica = state.currentMode == "Focus"
        ? "Ottimo lavoro! Ora goditi un po' di riposo."
        : "È ora di rimettersi sui libri, concentrazione!";


    // invochiamo il provider per mostrare la notifica
    final notificheAttive = ref.read(notificationsEnabledProvider);
    if (notificheAttive) {
      ref.read(notificationProvider).mostraNotificaIstantanea(
        id: 1,
        titolo: titoloNotifica,
        corpo: corpoNotifica,
      );
    }

    String nextMode = state.currentMode;
    int nextCounter = state.sessionCounter;

    if (state.currentMode == "Focus") {
      if (state.sessionCounter % 4 == 0) {
        nextMode = "Lunga";
      } else {
        nextMode = "Corta";
      }
      nextCounter++;
    } else {
      nextMode = "Focus";
    }

    int nextSeconds = nextMode == "Focus" ? 1500 : (nextMode == "Corta" ? 300 : 900);

    _packageTimer.clearPresetTime();
    _packageTimer.setPresetSecondTime(nextSeconds, add: false);

    state = StudioState(
      currentMode: nextMode,
      isRunning: false,
      sessionCounter: nextCounter,
      remainingSeconds: nextSeconds,
      maxSeconds: nextSeconds,
    );
  }

  void setCustomTime(int minutes) {
    if (state.isRunning) return;

    int totalSeconds = minutes * 60;

    _packageTimer.clearPresetTime();
    _packageTimer.setPresetSecondTime(totalSeconds, add: false);
    _packageTimer.onResetTimer();

    state = state.copyWith(
      remainingSeconds: totalSeconds,
      maxSeconds: totalSeconds,
    );
  }
}

final studioProvider = NotifierProvider<StudioNotifier, StudioState>(() {
  return StudioNotifier();
});
import 'dart:async';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../services/firestore_service.dart';

enum PomodoroMode { focus, shortBreak, longBreak }

class PomodoroScreen extends StatefulWidget {
  final String uid;
  const PomodoroScreen({super.key, required this.uid});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const Map<PomodoroMode, int> _durations = {
    PomodoroMode.focus: 25 * 60,
    PomodoroMode.shortBreak: 5 * 60,
    PomodoroMode.longBreak: 15 * 60,
  };

  static const Map<PomodoroMode, String> _labels = {
    PomodoroMode.focus: 'Foco',
    PomodoroMode.shortBreak: 'Pausa curta',
    PomodoroMode.longBreak: 'Pausa longa',
  };

  PomodoroMode _mode = PomodoroMode.focus;
  late int _secondsLeft = _durations[_mode]!;
  Timer? _timer;
  bool _isRunning = false;
  int _cyclesCompleted = 0;
  late final FirestoreService _service = FirestoreService(widget.uid);

  void _start() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        _onSessionComplete();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsLeft = _durations[_mode]!;
    });
  }

  void _onSessionComplete() {
    _timer?.cancel();
    final completedMode = _mode;
    final completedMinutes = _durations[completedMode]! ~/ 60;

    if (completedMode == PomodoroMode.focus) {
      _service.logFocusMinutes(completedMinutes);
    } else {
      _service.logBreakMinutes(completedMinutes);
    }

    setState(() {
      _isRunning = false;
      if (_mode == PomodoroMode.focus) {
        _cyclesCompleted++;
        _mode = (_cyclesCompleted % 4 == 0) ? PomodoroMode.longBreak : PomodoroMode.shortBreak;
      } else {
        _mode = PomodoroMode.focus;
      }
      _secondsLeft = _durations[_mode]!;
    });
    _showCompleteDialog();
  }

  void _showCompleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sessão concluída'),
        content: Text('Próxima etapa: ${_labels[_mode]}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _selectMode(PomodoroMode mode) {
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _isRunning = false;
      _secondsLeft = _durations[mode]!;
    });
  }

  String get _formattedTime {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _progress => 1 - (_secondsLeft / _durations[_mode]!);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: PomodoroMode.values.map((mode) {
                final selected = mode == _mode;
                return ChoiceChip(
                  label: Text(_labels[mode]!),
                  selected: selected,
                  onSelected: (_) => _selectMode(mode),
                );
              }).toList(),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(
                      value: _progress,
                      strokeWidth: 4,
                      backgroundColor: AppColors.divider,
                      valueColor: const AlwaysStoppedAnimation(AppColors.black),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_formattedTime, style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w300)),
                      const SizedBox(height: 8),
                      Text(_labels[_mode]!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(onPressed: _reset, child: const Icon(Icons.refresh)),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isRunning ? _pause : _start,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Ciclos completos hoje: $_cyclesCompleted', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

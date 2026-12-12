import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/imposter_room_controller.dart';
import '../domain/imposter_models.dart';
import 'imposter_room_screen.dart';
import 'widgets/imposter_online_tab.dart';
import 'widgets/imposter_phone_play.dart';
import 'widgets/imposter_waiting_room.dart';
import 'widgets/imposter_widgets.dart';

/// Route `/arcade/imposter`: mode tabs, and the online room once joined.
class ImposterLobbyScreen extends ConsumerStatefulWidget {
  const ImposterLobbyScreen({super.key});

  @override
  ConsumerState<ImposterLobbyScreen> createState() =>
      _ImposterLobbyScreenState();
}

class _ImposterLobbyScreenState extends ConsumerState<ImposterLobbyScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final room = ref.watch(imposterRoomControllerProvider.select((s) => s.room));
    final inRoom = room != null;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && inRoom) {
          ref.read(imposterRoomControllerProvider.notifier).leave();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ArcadeScreenHeader(
                title: 'Anime Imposter',
                eyebrow: inRoom ? 'ROOM ${room.code}' : '3–8 PLAYERS',
                accent: imposterAccent(context),
              ),
              if (!inRoom)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: t.gutter),
                  child: ImposterTabs(
                    labels: const ['Online Room', 'Pass the Phone'],
                    index: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
              Expanded(child: _body(room)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(ImposterRoom? room) {
    if (room != null) {
      return room.phase == ImposterPhase.lobby
          ? ImposterWaitingRoom(room: room)
          : ImposterRoomScreen(room: room);
    }
    return _tab == 0 ? const ImposterOnlineTab() : const ImposterPhoneTab();
  }
}

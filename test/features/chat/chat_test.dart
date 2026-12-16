import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/ids/id_generator.dart';
import 'package:rescate_montania/features/chat/domain/entities/chat_message.dart';
import 'package:rescate_montania/features/chat/domain/repositories/chat_repository.dart';
import 'package:rescate_montania/features/chat/domain/usecases/send_chat_message.dart';
import 'package:rescate_montania/features/chat/domain/usecases/watch_chat.dart';
import 'package:rescate_montania/features/chat/presentation/bloc/chat_bloc.dart';

import '../../support/fake_clock.dart';

class _FakeChat implements ChatRepository {
  final messages = StreamController<List<ChatMessage>>();
  final sent = <ChatMessage>[];

  @override
  Stream<List<ChatMessage>> watchMessages(String climberId) => messages.stream;

  @override
  Future<void> send(ChatMessage message) async => sent.add(message);

  @override
  Future<void> retryPending() async {}
}

class _Ids implements IdGenerator {
  @override
  String newId() => 'm1';
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  final clock = FakeClock(DateTime.utc(2026));

  test('enviar recorta el texto, lo deja pendiente y rechaza vacíos', () async {
    final repo = _FakeChat();
    final send = SendChatMessage(repo, _Ids(), clock, climberId: 'climber-1');

    expect(await send(body: '   ', sender: SenderRole.climber), isFalse);
    expect(await send(body: '  Hola  ', sender: SenderRole.rescuer), isTrue);
    expect(repo.sent.single.body, 'Hola');
    expect(repo.sent.single.senderRole, SenderRole.rescuer);
    expect(repo.sent.single.status, DeliveryStatus.pending);
  });

  test('el chat muestra los mensajes en tiempo real o el error', () async {
    final repo = _FakeChat();
    final bloc = ChatBloc(
      watchChat: WatchChat(repo, climberId: 'climber-1'),
      sendMessage: SendChatMessage(repo, _Ids(), clock, climberId: 'climber-1'),
      myRole: SenderRole.climber,
    )..add(const ChatOpened());
    await _settle();

    repo.messages.add([
      ChatMessage(
        id: 'a',
        climberId: 'climber-1',
        senderRole: SenderRole.system,
        body: 'El andinista indicó que está bien.',
        sentAt: DateTime.utc(2026),
        status: DeliveryStatus.sent,
      ),
    ]);
    await _settle();
    expect((bloc.state as ChatLoaded).messages.single.id, 'a');
    await bloc.close();

    final failing = _FakeChat();
    final bloc2 = ChatBloc(
      watchChat: WatchChat(failing, climberId: 'climber-1'),
      sendMessage: SendChatMessage(
        failing,
        _Ids(),
        clock,
        climberId: 'climber-1',
      ),
      myRole: SenderRole.rescuer,
    )..add(const ChatOpened());
    await _settle();
    failing.messages.addError(Exception());
    await _settle();
    expect(bloc2.state, isA<ChatFailure>());
    await bloc2.close();
  });
}

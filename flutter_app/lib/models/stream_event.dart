const streamEventTypes = {
  'stage_start',
  'stage_end',
  'thinking',
  'observation',
  'content',
  'tool_call',
  'tool_result',
  'progress',
  'sources',
  'result',
  'error',
  'session',
  'session_meta',
  'wait_for_input',
  'done',
};

sealed class TurnServerEvent {
  const TurnServerEvent();

  static TurnServerEvent parse(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';
    if (streamEventTypes.contains(type)) {
      return StreamEvent.fromJson(json);
    }
    switch (type) {
      case 'protocol_error':
        return ProtocolErrorEvent.fromJson(json);
      case 'pong':
        return const PongEvent();
      case 'command_ack':
        return CommandAckEvent.fromJson(json);
      case 'active_turn_info':
        return ActiveTurnInfoEvent.fromJson(json);
      default:
        return UnknownServerEvent(type: type, raw: json);
    }
  }
}

class StreamEvent extends TurnServerEvent {
  const StreamEvent({
    required this.type,
    required this.content,
    required this.seq,
    this.source = '',
    this.stage = '',
    this.sessionId = '',
    this.turnId = '',
    this.timestamp = 0,
    this.metadata = const {},
  });

  final String type;
  final String source;
  final String stage;
  final String content;
  final String sessionId;
  final String turnId;
  final int seq;
  final double timestamp;
  final Map<String, dynamic> metadata;

  factory StreamEvent.fromJson(Map<String, dynamic> json) {
    final metadata = json['metadata'];
    return StreamEvent(
      type: json['type'] as String? ?? '',
      source: json['source'] as String? ?? '',
      stage: json['stage'] as String? ?? '',
      content: json['content'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      turnId: json['turn_id'] as String? ?? '',
      seq: (json['seq'] as num?)?.toInt() ?? 0,
      timestamp: (json['timestamp'] as num?)?.toDouble() ?? 0,
      metadata: metadata is Map
          ? Map<String, dynamic>.from(metadata)
          : const <String, dynamic>{},
    );
  }
}

class ProtocolErrorEvent extends TurnServerEvent {
  const ProtocolErrorEvent({
    required this.errorCode,
    required this.message,
    this.retryable = false,
    this.sessionId = '',
    this.turnId = '',
  });

  final String errorCode;
  final String message;
  final bool retryable;
  final String sessionId;
  final String turnId;

  factory ProtocolErrorEvent.fromJson(Map<String, dynamic> json) {
    return ProtocolErrorEvent(
      errorCode: json['error_code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      retryable: json['retryable'] as bool? ?? false,
      sessionId: json['session_id'] as String? ?? '',
      turnId: json['turn_id'] as String? ?? '',
    );
  }
}

class PongEvent extends TurnServerEvent {
  const PongEvent();
}

class CommandAckEvent extends TurnServerEvent {
  const CommandAckEvent({
    required this.commandId,
    required this.commandType,
    required this.accepted,
    this.turnId = '',
    this.errorCode = '',
    this.message = '',
  });

  final String commandId;
  final String commandType;
  final bool accepted;
  final String turnId;
  final String errorCode;
  final String message;

  factory CommandAckEvent.fromJson(Map<String, dynamic> json) {
    return CommandAckEvent(
      commandId: json['command_id'] as String? ?? '',
      commandType: json['command_type'] as String? ?? '',
      accepted: json['accepted'] as bool? ?? false,
      turnId: json['turn_id'] as String? ?? '',
      errorCode: json['error_code'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

class ActiveTurnInfoEvent extends TurnServerEvent {
  const ActiveTurnInfoEvent({
    this.turnId = '',
    this.status = 'none',
    this.ownerId = '',
  });

  final String turnId;
  final String status;
  final String ownerId;

  factory ActiveTurnInfoEvent.fromJson(Map<String, dynamic> json) {
    return ActiveTurnInfoEvent(
      turnId: json['turn_id'] as String? ?? '',
      status: json['status'] as String? ?? 'none',
      ownerId: json['owner_id'] as String? ?? '',
    );
  }
}

class UnknownServerEvent extends TurnServerEvent {
  const UnknownServerEvent({required this.type, required this.raw});

  final String type;
  final Map<String, dynamic> raw;
}

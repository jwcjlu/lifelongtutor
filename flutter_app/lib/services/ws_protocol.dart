const protocolVersion = '2.0';

Map<String, dynamic> buildStartTurn({
  required String content,
  String capability = 'k12_lesson',
  String? sessionId,
  String? masteryPathId,
  String? persona,
  String language = 'zh',
  List<Map<String, dynamic>> attachments = const [],
  Map<String, String>? masteryAnswer,
  List<String> skills = const [],
}) {
  return {
    'type': 'start_turn',
    'protocol_version': protocolVersion,
    'content': content,
    'capability': capability,
    'language': language,
    'session_id': ?sessionId,
    'mastery_path_id': ?masteryPathId,
    'persona': ?persona,
    'mastery_answer': ?masteryAnswer,
    // An empty list inherits the workspace's skills; a non-empty selection
    // narrows this turn to the picked teaching-method skills.
    if (skills.isNotEmpty) 'skills': skills,
    // An omitted list inherits the web chat's knowledge bases; lessons only
    // use the sources their mastery path already names.
    'knowledge_bases': const <String>[],
    if (attachments.isNotEmpty) 'attachments': attachments,
  };
}

Map<String, dynamic> buildResumeFrom({
  required String turnId,
  required int seq,
}) {
  return {
    'type': 'resume_from',
    'turn_id': turnId,
    'seq': seq,
    'protocol_version': protocolVersion,
  };
}

Map<String, dynamic> buildPing() {
  return {
    'type': 'ping',
    'protocol_version': protocolVersion,
  };
}

Map<String, dynamic> buildSubmitUserReply({
  required String turnId,
  required String commandId,
  String? text,
  List<Map<String, String>>? answers,
}) {
  return {
    'type': 'submit_user_reply',
    'turn_id': turnId,
    'command_id': commandId,
    'protocol_version': protocolVersion,
    'text': ?text,
    'answers': ?answers,
  };
}

Map<String, dynamic> buildUserInput({
  required String turnId,
  required String content,
  required String commandId,
}) {
  return {
    'type': 'user_input',
    'turn_id': turnId,
    'content': content,
    'command_id': commandId,
    'protocol_version': protocolVersion,
  };
}

Map<String, dynamic> buildCancelTurn({
  required String turnId,
  required String commandId,
}) {
  return {
    'type': 'cancel_turn',
    'turn_id': turnId,
    'command_id': commandId,
    'protocol_version': protocolVersion,
  };
}

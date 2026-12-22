import 'dart:convert';

import 'package:flutter/material.dart';

import 'models/teacher_persona.dart';
import 'models/teaching_skill.dart';
import 'models/textbook.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/parent_consent_screen.dart';
import 'screens/course_browser/course_tree_screen.dart'
    hide ProfileLoader, TextbookDetailLoader;
import 'screens/course_browser/textbook_detail_screen.dart';
import 'screens/errors/error_book_screen.dart';
import 'screens/errors/error_lecture_screen.dart';
import 'screens/errors/practice_plan_screen.dart';
import 'screens/errors/question_bank_screen.dart';
import 'screens/exam/exam_diagnose_screen.dart';
import 'screens/home/learning_home_screen.dart'
    hide ProfileLoader, TextbookLoader, GamificationLoader, PetLoader;
import 'screens/language/word_book_screen.dart';
import 'screens/lesson_player/live_lesson_page.dart';
import 'screens/pets/pet_home_screen.dart';
import 'screens/profile/archive_screen.dart';
import 'screens/profile/settings_screen.dart'
    hide ProfileLoader, TextbookLoader;
import 'screens/teacher_creator/teacher_picker_screen.dart';
import 'screens/textbook_selector/textbook_list_screen.dart';
import 'screens/textbook_selector/textbook_selector_screen.dart';
import 'services/api_client.dart';
import 'services/audio_service.dart';
import 'services/recorder_service.dart';

void main() {
  runApp(const K12StudentApp(skipLogin: true));
}

class K12StudentApp extends StatefulWidget {
  const K12StudentApp({
    super.key,
    this.loadProfile,
    this.loadTextbooks,
    this.loadTextbookDetail,
    this.enrollTextbook,
    this.loadTeacherPresets,
    this.loadGamification,
    this.loadPets,
    this.checkIn,
    this.apiClient,
    this.skipLogin = false,
    this.useRemoteAuth = false,
  });

  final ProfileLoader? loadProfile;
  final TextbookLoader? loadTextbooks;
  final TextbookDetailLoader? loadTextbookDetail;
  final TextbookEnroller? enrollTextbook;
  final TeacherPresetLoader? loadTeacherPresets;
  final GamificationLoader? loadGamification;
  final PetLoader? loadPets;
  final CheckInHandler? checkIn;
  final K12ApiClient? apiClient;
  final bool skipLogin;
  final bool useRemoteAuth;

  @override
  State<K12StudentApp> createState() => _K12StudentAppState();
}

class _K12StudentAppState extends State<K12StudentApp> {
  TeacherPersona? _teacher;
  /// Teaching-method skill (DeepTutor `teaching` skill) for the lesson.
  TeachingSkill? _teachingSkill;
  Textbook? _activeTextbook;
  String _loginAccount = '';
  late bool _loggedIn;
  late bool _consented;

  @override
  void initState() {
    super.initState();
    _loggedIn = widget.skipLogin;
    _consented = widget.skipLogin;
  }

  @override
  Widget build(BuildContext context) {
    final client =
        widget.apiClient ?? K12ApiClient(baseUrl: K12ApiClient.defaultBaseUrl);
    final detailLoader = widget.loadTextbookDetail ?? client.getTextbook;
    final enroller = widget.enrollTextbook ?? client.enrollTextbook;
    final presetLoader =
        widget.loadTeacherPresets ?? () => client.listTeacherPresets();
    final profileLoader = widget.loadProfile ?? client.getProfile;
    final textbookLoader = widget.loadTextbooks ?? () => client.listTextbooks();
    final gameLoader = widget.loadGamification ?? client.getGamification;
    final petLoader = widget.loadPets ?? client.listPets;
    return MaterialApp(
      title: '知学小伴',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F7DF6)),
        useMaterial3: true,
      ),
      home: !_loggedIn
          ? LoginScreen(
              onLoggedIn: (account) => setState(() {
                _loginAccount = account;
                _loggedIn = true;
              }),
              sendCode: widget.useRemoteAuth
                  ? (account, channel) => client.sendLoginCode(
                        account: account,
                        channel: channel,
                      )
                  : null,
              verifyLogin: widget.useRemoteAuth
                  ? (account, code) async {
                      await client.login(account: account, code: code);
                    }
                  : null,
            )
          : !_consented
              ? ParentConsentScreen(
                  maskedPhone: _loginAccount.isEmpty
                      ? '138 **** 6621'
                      : _loginAccount,
                  onConsented: () => setState(() => _consented = true),
                  onLater: () => setState(() => _loggedIn = false),
                  sendCode: widget.useRemoteAuth
                      ? () => client.sendLoginCode(
                            account: _loginAccount,
                            channel: _loginAccount.contains('@')
                                ? 'email'
                                : 'phone',
                          )
                      : null,
                  verifyConsent: widget.useRemoteAuth
                      ? (code) async {
                          await client.login(
                            account: _loginAccount,
                            code: code,
                          );
                        }
                      : null,
                )
              : widget.skipLogin
                  ? Builder(
                      builder: (context) {
                        return TextbookListScreen(
                          loadProfile: profileLoader,
                          loadTextbooks: textbookLoader,
                          loadGamification: gameLoader,
                          checkIn: widget.checkIn ?? client.checkIn,
                          teacherName: _teacher?.name,
                          onOpenExam: () => _openExam(context, client),
                          onOpenErrorBook: () => _openErrorBook(context, client),
                          onOpenArchive: () => _openArchive(context, client),
                          onOpenWordBook: () => _openWordBook(context, client),
                          onOpenPets: () => _openPets(context, client),
                          onPickTeacher: () =>
                              _openTeacherPicker(context, presetLoader),
                          onOpenTextbook: (textbook) {
                            _openTextbookDetail(
                              context,
                              textbook: textbook,
                              detailLoader: detailLoader,
                              enroller: enroller,
                            );
                          },
                        );
                      },
                    )
                  : _activeTextbook == null
                      ? Builder(
                          builder: (context) {
                            return TextbookSelectorScreen(
                              loadTextbooks: textbookLoader,
                              onOpenTextbook: (textbook) {
                                _openTextbookDetail(
                                  context,
                                  textbook: textbook,
                                  detailLoader: detailLoader,
                                  enroller: enroller,
                                  goHomeOnEnroll: true,
                                );
                              },
                            );
                          },
                        )
                      : Builder(
                          builder: (context) {
                            return LearningHomeScreen(
                              loadProfile: profileLoader,
                              loadTextbooks: textbookLoader,
                              loadGamification: gameLoader,
                              loadPets: petLoader,
                              teacherName: _teacher?.name,
                              onPickTeacher: () =>
                                  _openTeacherPicker(context, presetLoader),
                              onContinueLearning: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => LiveLessonPage(
                                      textbookId: _activeTextbook!.id,
                                      lessonTitle: _activeTextbook!.name,
                                      teacherName: _teacher?.name ?? '老师',
                                      personaId: _teacher?.id,
                                      skills: _lessonSkills(),
                                      apiClient: client,
                                    ),
                                  ),
                                );
                              },
                              onOpenPets: () => _openPets(context, client),
                              onOpenExam: () => _openExam(context, client),
                              onOpenErrorBook: () =>
                                  _openErrorBook(context, client),
                              onOpenWordBook: () =>
                                  _openWordBook(context, client),
                              onOpenArchive: () =>
                                  _openArchive(context, client),
                              onOpenCourse: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (courseContext) => CourseTreeScreen(
                                      textbookId: _activeTextbook!.id,
                                      loadDetail: detailLoader,
                                      loadProfile: profileLoader,
                                      onOpenHome: () =>
                                          Navigator.of(courseContext).pop(),
                                      onOpenLesson: () {
                                        Navigator.of(courseContext).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => LiveLessonPage(
                                              textbookId: _activeTextbook!.id,
                                              lessonTitle: _activeTextbook!.name,
                                              teacherName:
                                                  _teacher?.name ?? '老师',
                                              personaId: _teacher?.id,
                                              skills: _lessonSkills(),
                                              apiClient: client,
                                            ),
                                          ),
                                        );
                                      },
                                      onOpenExam: () =>
                                          _openExam(courseContext, client),
                                      onOpenArchive: () =>
                                          _openArchive(courseContext, client),
                                      onOpenMine: () => _openSettings(
                                        courseContext,
                                        client,
                                      ),
                                      onSwitchTextbook: () {
                                        Navigator.of(courseContext).pop();
                                        setState(() => _activeTextbook = null);
                                      },
                                    ),
                                  ),
                                );
                              },
                              onOpenMine: () => _openSettings(context, client),
                              onSwitchTextbook: () {
                                setState(() => _activeTextbook = null);
                              },
                            );
                          },
                        ),
    );
  }

  void _openTextbookDetail(
    BuildContext context, {
    required Textbook textbook,
    required TextbookDetailLoader detailLoader,
    required TextbookEnroller enroller,
    bool goHomeOnEnroll = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (detailContext) => TextbookDetailScreen(
          textbookId: textbook.id,
          loadDetail: detailLoader,
          enrollTextbook: enroller,
          onEnrolled: goHomeOnEnroll
              ? () {
                  Navigator.of(detailContext).popUntil((route) => route.isFirst);
                  setState(() => _activeTextbook = textbook);
                }
              : null,
          onEnterLesson: () {
            Navigator.of(detailContext).push(
              MaterialPageRoute<void>(
                builder: (_) => LiveLessonPage(
                  textbookId: textbook.id,
                  lessonTitle: textbook.name,
                  teacherName: _teacher?.name ?? '老师',
                  personaId: _teacher?.id,
                  skills: _lessonSkills(),
                  apiClient: widget.apiClient ??
                      K12ApiClient(baseUrl: K12ApiClient.defaultBaseUrl),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openExam(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExamDiagnoseScreen(
          diagnose: client.diagnoseSampleExam,
          textbookName: _activeTextbook?.name ?? '人教版数学三年级上册',
        ),
      ),
    );
  }

  void _openErrorBook(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (bookContext) => ErrorBookScreen(
          loadErrors: client.listErrors,
          advanceError: client.advanceError,
          onOpenHome: () => Navigator.of(bookContext).pop(),
          onOpenExam: () => _openExam(bookContext, client),
          onOpenArchive: () => _openArchive(bookContext, client),
          onOpenMine: () => _openSettings(bookContext, client),
          onAddToPlan: (ids) async {
            await client.createPlan(
              title: '错题巩固计划',
              questionIds: ids,
            );
          },
          onEditTags: (ids) async {
            for (final id in ids) {
              await client.updateErrorTags(id, ['计算错误', '待复习']);
            }
          },
          onExportPdf: (ids) async {
            await client.exportErrorsPdf(questionIds: ids);
          },
          onOpenBank: () {
            Navigator.of(bookContext).push(
              MaterialPageRoute<void>(
                builder: (bankContext) => QuestionBankScreen(
                  onOpenErrorBook: () => Navigator.of(bankContext).pop(),
                  onOpenPlan: () => _openPracticePlan(
                    bankContext,
                    client,
                    fromBank: true,
                  ),
                  onOpenHome: () => Navigator.of(bankContext).pop(),
                  onOpenExam: () => _openExam(bankContext, client),
                  onOpenArchive: () => _openArchive(bankContext, client),
                  onOpenMine: () => _openSettings(bankContext, client),
                  loadQuestions: client.listQuestions,
                  saveQuestion: ({
                    required String questionText,
                    required String correctAnswer,
                  }) async {
                    await client.addQuestion(
                      questionText: questionText,
                      correctAnswer: correctAnswer,
                    );
                  },
                  importQuestions: () async {
                    await client.importQuestions(
                      text: K12ApiClient.sampleExamText,
                    );
                  },
                ),
              ),
            );
          },
          onOpenPlan: () => _openPracticePlan(bookContext, client),
          onOpenLecture: (questionId) {
            Navigator.of(bookContext).push(
              MaterialPageRoute<void>(
                builder: (_) => ErrorLectureScreen(
                  loadLecture: () => client.lectureError(questionId),
                  submitVariant: (answer) =>
                      client.submitErrorVariant(questionId, answer),
                  speakLecture: (text) async {
                    final spoken = await client.synthesizeSpeechResult(
                      text: text,
                      personaId: _teacher?.id ?? 'teacher-li',
                    );
                    await AudioService().playBytes(
                      spoken.bytes,
                      contentType: spoken.contentType,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openPracticePlan(
    BuildContext context,
    K12ApiClient client, {
    bool fromBank = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (planContext) => PracticePlanScreen(
          onOpenErrorBook: () {
            Navigator.of(planContext).pop();
            if (fromBank) {
              Navigator.of(context).pop();
            }
          },
          onOpenBank: fromBank
              ? () => Navigator.of(planContext).pop()
              : () {
                  Navigator.of(planContext).push(
                    MaterialPageRoute<void>(
                      builder: (bankContext) => QuestionBankScreen(
                        onOpenErrorBook: () {
                          Navigator.of(bankContext).pop();
                          Navigator.of(planContext).pop();
                        },
                        onOpenPlan: () => Navigator.of(bankContext).pop(),
                        onOpenHome: () => Navigator.of(bankContext).pop(),
                        onOpenExam: () => _openExam(bankContext, client),
                        onOpenArchive: () => _openArchive(bankContext, client),
                        onOpenMine: () => _openSettings(bankContext, client),
                      ),
                    ),
                  );
                },
          onOpenHome: () => Navigator.of(planContext).pop(),
          onOpenExam: () => _openExam(planContext, client),
          onOpenArchive: () => _openArchive(planContext, client),
          onOpenMine: () => _openSettings(planContext, client),
          onCreatePlan: () async {
            await client.createPlan(title: '每日巩固计划');
          },
        ),
      ),
    );
  }

  void _openArchive(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (archiveContext) => ArchiveScreen(
          loadArchive: client.getArchive,
          onOpenHome: () => Navigator.of(archiveContext).pop(),
          onOpenCourse: _activeTextbook == null
              ? null
              : () {
                  Navigator.of(archiveContext).push(
                    MaterialPageRoute<void>(
                      builder: (courseContext) => CourseTreeScreen(
                        textbookId: _activeTextbook!.id,
                        loadDetail:
                            widget.loadTextbookDetail ?? client.getTextbook,
                        loadProfile: widget.loadProfile ?? client.getProfile,
                        onOpenHome: () => Navigator.of(courseContext).pop(),
                        onOpenLesson: () {
                          Navigator.of(courseContext).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LiveLessonPage(
                                textbookId: _activeTextbook!.id,
                                lessonTitle: _activeTextbook!.name,
                                teacherName: _teacher?.name ?? '老师',
                                personaId: _teacher?.id,
                                skills: _lessonSkills(),
                                apiClient: client,
                              ),
                            ),
                          );
                        },
                        onOpenExam: () => _openExam(courseContext, client),
                        onOpenArchive: () =>
                            Navigator.of(courseContext).pop(),
                        onOpenMine: () => _openSettings(courseContext, client),
                      ),
                    ),
                  );
                },
          onOpenExam: () => _openExam(archiveContext, client),
          onOpenMine: () => _openSettings(archiveContext, client),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (settingsContext) => SettingsScreen(
          loadProfile: widget.loadProfile ?? client.getProfile,
          loadTextbooks: widget.loadTextbooks ?? () => client.listTextbooks(),
          teacherName: _teacher?.name ?? '李老师',
          onOpenTeacher: () => _openTeacherPicker(
            settingsContext,
            widget.loadTeacherPresets ?? () => client.listTeacherPresets(),
          ),
          onSwitchTextbook: () {
            Navigator.of(settingsContext).popUntil((route) => route.isFirst);
            setState(() => _activeTextbook = null);
          },
          onOpenConsent: () {
            Navigator.of(settingsContext).push(
              MaterialPageRoute<void>(
                builder: (consentContext) => ParentConsentScreen(
                  onConsented: () => Navigator.of(consentContext).pop(),
                  onLater: () => Navigator.of(consentContext).pop(),
                ),
              ),
            );
          },
          onOpenHome: () => Navigator.of(settingsContext).pop(),
          onOpenExam: () => _openExam(settingsContext, client),
          onOpenArchive: () => _openArchive(settingsContext, client),
          onOpenCourse: _activeTextbook == null
              ? null
              : () {
                  Navigator.of(settingsContext).push(
                    MaterialPageRoute<void>(
                      builder: (courseContext) => CourseTreeScreen(
                        textbookId: _activeTextbook!.id,
                        loadDetail:
                            widget.loadTextbookDetail ?? client.getTextbook,
                        loadProfile: widget.loadProfile ?? client.getProfile,
                        onOpenHome: () => Navigator.of(courseContext).pop(),
                        onOpenExam: () => _openExam(courseContext, client),
                        onOpenArchive: () =>
                            _openArchive(courseContext, client),
                        onOpenMine: () => Navigator.of(courseContext).pop(),
                      ),
                    ),
                  );
                },
        ),
      ),
    );
  }

  void _openWordBook(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (wordContext) => WordBookScreen(
          loadWords: client.listWords,
          practiceWord: client.practiceWord,
          onOpenHome: () => Navigator.of(wordContext).pop(),
          onOpenExam: () => _openExam(wordContext, client),
          onOpenArchive: () => _openArchive(wordContext, client),
          onOpenMine: () => _openSettings(wordContext, client),
          onOpenPets: () => _openPets(wordContext, client),
          onSpeak: (text) async {
            final spoken = await client.synthesizeSpeechResult(
              text: text,
              personaId: _teacher?.id ?? 'teacher-li',
            );
            await AudioService().playBytes(
              spoken.bytes,
              contentType: spoken.contentType,
            );
          },
          onListen: () async {
            final bytes = await RecorderService().record();
            return client.transcribeSpeech(
              audioBase64: base64Encode(bytes),
              mimeType: 'audio/wav',
            );
          },
        ),
      ),
    );
  }

  void _openPets(BuildContext context, K12ApiClient client) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PetHomeScreen(
          loadPets: client.listPets,
          feedPet: client.feedPet,
          adoptPet: client.adoptPet,
        ),
      ),
    );
  }

  void _openTeacherPicker(
    BuildContext context,
    TeacherPresetLoader presetLoader,
  ) {
    final client =
        widget.apiClient ?? K12ApiClient(baseUrl: K12ApiClient.defaultBaseUrl);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pickerContext) => TeacherPickerScreen(
          loadPresets: presetLoader,
          loadTeachingSkills: client.listTeachingSkills,
          onSkillPicked: (skill) =>
              setState(() => _teachingSkill = skill),
          onPicked: (persona) {
            setState(() => _teacher = persona);
            Navigator.of(pickerContext).pop();
          },
        ),
      ),
    );
  }

  /// The picked teaching-method skill (DeepTutor `teaching` skill) as the
  /// turn's skills list; empty inherits the workspace skills.
  List<String> _lessonSkills() {
    final skill = _teachingSkill;
    return skill == null ? const [] : [skill.id];
  }
}

// ignore_for_file: lines_longer_than_80_chars, require_trailing_commas

part of '_pages.dart';

class QuizDownloadPage extends StatefulWidget {
  const QuizDownloadPage({super.key});

  @override
  State<QuizDownloadPage> createState() => _QuizDownloadPageState();
}

class _QuizDownloadPageState extends State<QuizDownloadPage> {
  String selectedWeek = '';
  bool isRunningWeekSelected = false;
  bool isNextWeekSelected = false;

  @override
  void initState() {
    super.initState();
    context.read<QuizRegistrationCubit>().fetchParticipantWeeklyQuiz();
    checkRunningWeeklyQuiz();
    checkNextWeeklyQuiz();
  }

  // void selectWeek(String week) {
  //   setState(() {
  //     selectedWeek = week;
  //   });
  // }
  //
  Future<void> checkRunningWeeklyQuiz() async {
    final check =
        await QuizService().checkParticipantWeeklyQuiz('running_weekly_quiz');
    if (!mounted) return;
    setState(() {
      isRunningWeekSelected = check;
    });
  }

  Future<void> checkNextWeeklyQuiz() async {
    final check =
        await QuizService().checkParticipantWeeklyQuiz('next_weekly_quiz');
    if (!mounted) return;
    setState(() {
      isNextWeekSelected = check;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BebrasScaffold(
      fullWidth: true,
      body: SizedBox(
        height: double.infinity,
        child: Stack(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF1BB8E1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(60),
                  bottomRight: Radius.circular(60),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 12, left: 8, right: 16),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/main'),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Latihan Mingguan',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 84,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(42),
                    topRight: Radius.circular(42),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: BlocConsumer<QuizRegistrationCubit,
                          QuizRegistrationState>(
                        listener: (context, state) {},
                        builder: (context, state) {
                          if (state is QuizRegistrationLoading) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 48),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          if (state is QuizRegistrationFailed) {
                            return buildQuizRegistrationHeader(
                                Text(state.error));
                          }
                          if (state is QuizRegistrationSuccess) {
                            return buildQuizRegistrationHeader(
                              state.weeklyQuizzes.isEmpty
                                  ? buildQuizRegistrationEmpty()
                                  : buildQuizRegistrationList(state),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildQuizRegistrationHeader(Widget widget) {
    return Column(
      children: [
        const SizedBox(
          height: 40,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Ayo kerjakan!',
            style: FontTheme.blackSubtitleBold(),
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        widget
      ],
    );
  }

  Widget buildQuizRegistrationList(QuizRegistrationSuccess state) {
    return Column(
      children: state.weeklyQuizzes
          .map((quiz) => QuizCard(
                quiz,
                quiz.attempts.isNotEmpty
                    ? DateTime.parse(quiz
                        .attempts[quiz.attempts.length - 1].startAt
                        .toString())
                    : null,
                quiz.attempts.isNotEmpty
                    ? quiz.attempts[quiz.attempts.length - 1].score.toString()
                    : '??',
                quiz.challenge_group,
                quiz.quiz_max_attempts,
                quiz.attempts.length,
                DateTime.parse(quiz.quiz_start_at),
                DateTime.parse(quiz.quiz_end_at),
              ))
          .toList(),
    );
  }

  Container buildQuizRegistrationEmpty() {
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 12, top: 12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Text(
          'Silahkan klik Tombol `Daftar Latihan Bebras` dibawah untuk memulai',
        ),
      ),
    );
  }
}

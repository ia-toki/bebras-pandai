part of '_pages.dart';

class LoginPageV2 extends StatelessWidget {
  const LoginPageV2({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => get<SignInBloc>(),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BebrasBrandHeader(),
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          'Selamat datang di Bebras Pandai',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Masuk untuk latihan mingguan, atau coba arsip soal '
                          'dan materi dalam Mode Tamu.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        BlocConsumer<SignInBloc, SignInState>(
                          listener: (context, state) {
                            if (state is UserUnregistered) {
                              context.go('/register');
                            } else if (state is UserRegistered) {
                              context.go('/main');
                            } else if (state is SignInFailureState ||
                                state is UserError) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Gagal masuk. Silakan coba lagi.'),
                                ),
                              );
                            }
                          },
                          builder: (context, state) {
                            final busy = state is SignInLoadingState ||
                                state is SignInSuccessState;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => context
                                          .read<SignInBloc>()
                                          .add(TriggerSignInEvent()),
                                  icon:
                                      Image.asset(Assets.iconGoogle, width: 20),
                                  label: Text(
                                    busy
                                        ? 'Sedang masuk…'
                                        : 'Masuk dengan Google',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF007795),
                                    minimumSize: const Size(64, 48),
                                  ),
                                  onPressed: busy
                                      ? null
                                      : () => context.go('/main?guest=true'),
                                  child: const Text(
                                    'Mode Tamu',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

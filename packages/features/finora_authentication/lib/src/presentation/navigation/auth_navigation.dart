/// Routes between the unauthenticated screens. Once a session starts the
/// app's router redirects on its own, so there is no "go home" here.
abstract interface class AuthNavigation {
  void openSignIn();

  void openRegister();
}

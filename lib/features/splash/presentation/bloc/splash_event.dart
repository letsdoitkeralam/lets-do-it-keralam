abstract class SplashEvent {}

class InitSplash extends SplashEvent {}

class IncrementProgress extends SplashEvent {
  final double progress;
  IncrementProgress(this.progress);
}

enum SessionStatus {
  loading,
  loggedOut,
  loggedIn,
  loggedInWithoutSubscription,
}

extension SessionStatusX on SessionStatus {
  bool get isLoggedIn =>
      this == SessionStatus.loggedIn ||
      this == SessionStatus.loggedInWithoutSubscription;
}
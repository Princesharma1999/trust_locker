class OnboardingStep {
  final String title;
  final String description;
  final OnboardingArt art;

  const OnboardingStep({
    required this.title,
    required this.description,
    required this.art,
  });
}

enum OnboardingArt { lock, key, shield }


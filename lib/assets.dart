class Assets {
  // Same avatar cropped to the head, for the workspace tile.
  static const String avatarCutout =
      'assets/images/swapnaneel-avatar-cutout.png';

  // Resume — bundled with the site (web/Swapnaneel_Sarkar_Resume.pdf is
  // copied to the site root at build time). Resolved against the current
  // origin at click time because url_launcher rejects relative URLs.
  static String get resumeUrl =>
      Uri.base.resolve('/Swapnaneel_Sarkar_Resume.pdf').toString();

  // Certificate URLs - replace with your actual certificate URLs
  static const Map<String, String> certificateUrls = {
    'Problem Solving':
        'https://drive.google.com/uc?export=download&id=1ga4fOjHFVVt7oGrQYE2LumNkMjh4HkzB',
    'Software Engineer':
        'https://drive.google.com/uc?export=download&id=1i09Kxe0W9uX2_w2uiY9ejzDHschdQZqr',
    'Flutter & Dart':
        'https://drive.google.com/uc?export=download&id=1gNgvgcpOWu77oVJamjHXiM1FZ3Tt7OXw',
    // 'Flutter Essentials' has no hosted certificate yet — omitting the key
    // renders its card without a (dead) link.
  };
}

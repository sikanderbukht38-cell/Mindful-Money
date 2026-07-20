class AppSuggestion {
  final String name;
  final String category;
  final String domain;

  const AppSuggestion({
    required this.name,
    required this.category,
    required this.domain,
  });
}

const List<AppSuggestion> allApps = [
  // Entertainment
  AppSuggestion(name: 'Netflix', category: 'Entertainment', domain: 'netflix.com'),
  AppSuggestion(name: 'Disney+', category: 'Entertainment', domain: 'disneyplus.com'),
  AppSuggestion(name: 'HBO Max', category: 'Entertainment', domain: 'hbomax.com'),
  AppSuggestion(name: 'Hulu', category: 'Entertainment', domain: 'hulu.com'),
  AppSuggestion(name: 'Amazon Prime', category: 'Entertainment', domain: 'amazon.com'),
  AppSuggestion(name: 'Apple TV+', category: 'Entertainment', domain: 'apple.com'),
  AppSuggestion(name: 'Paramount+', category: 'Entertainment', domain: 'paramountplus.com'),
  AppSuggestion(name: 'Peacock', category: 'Entertainment', domain: 'peacocktv.com'),
  AppSuggestion(name: 'Crunchyroll', category: 'Entertainment', domain: 'crunchyroll.com'),
  AppSuggestion(name: 'Twitch', category: 'Entertainment', domain: 'twitch.tv'),
  AppSuggestion(name: 'YouTube Premium', category: 'Entertainment', domain: 'youtube.com'),
  AppSuggestion(name: 'Mubi', category: 'Entertainment', domain: 'mubi.com'),
  // Music
  AppSuggestion(name: 'Spotify', category: 'Music', domain: 'spotify.com'),
  AppSuggestion(name: 'Apple Music', category: 'Music', domain: 'apple.com'),
  AppSuggestion(name: 'Tidal', category: 'Music', domain: 'tidal.com'),
  AppSuggestion(name: 'Deezer', category: 'Music', domain: 'deezer.com'),
  AppSuggestion(name: 'SoundCloud Go', category: 'Music', domain: 'soundcloud.com'),
  AppSuggestion(name: 'YouTube Music', category: 'Music', domain: 'music.youtube.com'),
  AppSuggestion(name: 'Amazon Music', category: 'Music', domain: 'music.amazon.com'),
  // AI Tools
  AppSuggestion(name: 'ChatGPT Plus', category: 'AI Tools', domain: 'openai.com'),
  AppSuggestion(name: 'Claude Pro', category: 'AI Tools', domain: 'anthropic.com'),
  AppSuggestion(name: 'Gemini Advanced', category: 'AI Tools', domain: 'gemini.google.com'),
  AppSuggestion(name: 'Midjourney', category: 'AI Tools', domain: 'midjourney.com'),
  AppSuggestion(name: 'Perplexity Pro', category: 'AI Tools', domain: 'perplexity.ai'),
  AppSuggestion(name: 'Copilot Pro', category: 'AI Tools', domain: 'microsoft.com'),
  AppSuggestion(name: 'Jasper', category: 'AI Tools', domain: 'jasper.ai'),
  AppSuggestion(name: 'Runway', category: 'AI Tools', domain: 'runwayml.com'),
  // Design
  AppSuggestion(name: 'Canva Pro', category: 'Design', domain: 'canva.com'),
  AppSuggestion(name: 'Adobe Creative Cloud', category: 'Design', domain: 'adobe.com'),
  AppSuggestion(name: 'Figma', category: 'Design', domain: 'figma.com'),
  AppSuggestion(name: 'Sketch', category: 'Design', domain: 'sketch.com'),
  AppSuggestion(name: 'Procreate', category: 'Design', domain: 'procreate.com'),
  AppSuggestion(name: 'Framer', category: 'Design', domain: 'framer.com'),
  // Productivity
  AppSuggestion(name: 'Microsoft 365', category: 'Productivity', domain: 'microsoft.com'),
  AppSuggestion(name: 'Notion', category: 'Productivity', domain: 'notion.so'),
  AppSuggestion(name: 'Evernote', category: 'Productivity', domain: 'evernote.com'),
  AppSuggestion(name: 'Grammarly', category: 'Productivity', domain: 'grammarly.com'),
  AppSuggestion(name: 'Todoist', category: 'Productivity', domain: 'todoist.com'),
  AppSuggestion(name: 'Asana', category: 'Productivity', domain: 'asana.com'),
  AppSuggestion(name: 'Trello', category: 'Productivity', domain: 'trello.com'),
  AppSuggestion(name: 'Monday.com', category: 'Productivity', domain: 'monday.com'),
  AppSuggestion(name: 'ClickUp', category: 'Productivity', domain: 'clickup.com'),
  AppSuggestion(name: 'Slack', category: 'Productivity', domain: 'slack.com'),
  AppSuggestion(name: 'Zoom', category: 'Productivity', domain: 'zoom.us'),
  // Storage
  AppSuggestion(name: 'Google One', category: 'Storage', domain: 'google.com'),
  AppSuggestion(name: 'iCloud+', category: 'Storage', domain: 'icloud.com'),
  AppSuggestion(name: 'Dropbox', category: 'Storage', domain: 'dropbox.com'),
  AppSuggestion(name: 'OneDrive', category: 'Storage', domain: 'microsoft.com'),
  AppSuggestion(name: 'Box', category: 'Storage', domain: 'box.com'),
  AppSuggestion(name: 'pCloud', category: 'Storage', domain: 'pcloud.com'),
  // Gaming
  AppSuggestion(name: 'Xbox Game Pass', category: 'Gaming', domain: 'xbox.com'),
  AppSuggestion(name: 'EA Play', category: 'Gaming', domain: 'ea.com'),
  AppSuggestion(name: 'PlayStation Plus', category: 'Gaming', domain: 'playstation.com'),
  AppSuggestion(name: 'Nintendo Switch Online', category: 'Gaming', domain: 'nintendo.com'),
  AppSuggestion(name: 'Apple Arcade', category: 'Gaming', domain: 'apple.com'),
  AppSuggestion(name: 'Google Play Pass', category: 'Gaming', domain: 'play.google.com'),
  // Social
  AppSuggestion(name: 'Snapchat+', category: 'Social', domain: 'snapchat.com'),
  AppSuggestion(name: 'Discord Nitro', category: 'Social', domain: 'discord.com'),
  AppSuggestion(name: 'Twitter/X Premium', category: 'Social', domain: 'x.com'),
  AppSuggestion(name: 'Reddit Premium', category: 'Social', domain: 'reddit.com'),
  AppSuggestion(name: 'Telegram Premium', category: 'Social', domain: 'telegram.org'),
  AppSuggestion(name: 'LinkedIn Premium', category: 'Social', domain: 'linkedin.com'),
  AppSuggestion(name: 'Tinder Gold', category: 'Social', domain: 'tinder.com'),
  AppSuggestion(name: 'Bumble Premium', category: 'Social', domain: 'bumble.com'),
  // Education
  AppSuggestion(name: 'Duolingo Plus', category: 'Education', domain: 'duolingo.com'),
  AppSuggestion(name: 'Coursera Plus', category: 'Education', domain: 'coursera.org'),
  AppSuggestion(name: 'Udemy', category: 'Education', domain: 'udemy.com'),
  AppSuggestion(name: 'Skillshare', category: 'Education', domain: 'skillshare.com'),
  AppSuggestion(name: 'MasterClass', category: 'Education', domain: 'masterclass.com'),
  AppSuggestion(name: 'Khan Academy', category: 'Education', domain: 'khanacademy.org'),
  AppSuggestion(name: 'Brilliant', category: 'Education', domain: 'brilliant.org'),
  AppSuggestion(name: 'Chegg', category: 'Education', domain: 'chegg.com'),
  // Security
  AppSuggestion(name: 'NordVPN', category: 'Security', domain: 'nordvpn.com'),
  AppSuggestion(name: 'ExpressVPN', category: 'Security', domain: 'expressvpn.com'),
  AppSuggestion(name: 'Surfshark', category: 'Security', domain: 'surfshark.com'),
  AppSuggestion(name: 'LastPass', category: 'Security', domain: 'lastpass.com'),
  AppSuggestion(name: '1Password', category: 'Security', domain: '1password.com'),
  AppSuggestion(name: 'Dashlane', category: 'Security', domain: 'dashlane.com'),
  AppSuggestion(name: 'Bitdefender', category: 'Security', domain: 'bitdefender.com'),
  AppSuggestion(name: 'Norton 360', category: 'Security', domain: 'norton.com'),
  // Health & Fitness
  AppSuggestion(name: 'Headspace', category: 'Health', domain: 'headspace.com'),
  AppSuggestion(name: 'Calm', category: 'Health', domain: 'calm.com'),
  AppSuggestion(name: 'Strava', category: 'Fitness', domain: 'strava.com'),
  AppSuggestion(name: 'MyFitnessPal', category: 'Fitness', domain: 'myfitnesspal.com'),
  AppSuggestion(name: 'Noom', category: 'Health', domain: 'noom.com'),
  AppSuggestion(name: 'Peloton', category: 'Fitness', domain: 'onepeloton.com'),
  AppSuggestion(name: 'Fitbit Premium', category: 'Fitness', domain: 'fitbit.com'),
  // Reading
  AppSuggestion(name: 'Kindle Unlimited', category: 'Reading', domain: 'amazon.com'),
  AppSuggestion(name: 'Audible', category: 'Reading', domain: 'audible.com'),
  AppSuggestion(name: 'Medium', category: 'Reading', domain: 'medium.com'),
  AppSuggestion(name: 'Scribd', category: 'Reading', domain: 'scribd.com'),
  AppSuggestion(name: 'Blinkist', category: 'Reading', domain: 'blinkist.com'),
  // Development
  AppSuggestion(name: 'GitHub Pro', category: 'Development', domain: 'github.com'),
  AppSuggestion(name: 'GitLab', category: 'Development', domain: 'gitlab.com'),
  AppSuggestion(name: 'Vercel Pro', category: 'Development', domain: 'vercel.com'),
  AppSuggestion(name: 'Heroku', category: 'Development', domain: 'heroku.com'),
  AppSuggestion(name: 'AWS', category: 'Development', domain: 'aws.amazon.com'),
  AppSuggestion(name: 'DigitalOcean', category: 'Development', domain: 'digitalocean.com'),
];

String getLogoUrl(String domain) {
  return 'https://www.google.com/s2/favicons?domain=$domain&sz=128';
}

String? getLogoUrlByName(String appName) {
  try {
    final app = allApps.firstWhere(
          (a) => a.name.toLowerCase() == appName.toLowerCase().trim(),
    );
    return getLogoUrl(app.domain);
  } catch (_) {
    return null;
  }
}

List<AppSuggestion> searchApps(String query) {
  if (query.isEmpty) return [];
  final q = query.toLowerCase().trim();
  return allApps
      .where((a) => a.name.toLowerCase().contains(q))
      .take(6)
      .toList();
}
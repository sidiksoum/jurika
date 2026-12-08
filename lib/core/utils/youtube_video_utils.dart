String? extractYoutubeVideoId(String rawUrl) {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != 'https' && uri.scheme != 'http')) {
    return null;
  }

  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  String? videoId;

  if (host == 'youtu.be') {
    videoId = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  } else if (host == 'youtube.com' ||
      host == 'm.youtube.com' ||
      host == 'music.youtube.com') {
    if (uri.path == '/watch') {
      videoId = uri.queryParameters['v'];
    } else if (uri.pathSegments.length >= 2 &&
        const {'embed', 'shorts', 'live'}.contains(uri.pathSegments.first)) {
      videoId = uri.pathSegments[1];
    }
  }

  if (videoId == null || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(videoId)) {
    return null;
  }
  return videoId;
}

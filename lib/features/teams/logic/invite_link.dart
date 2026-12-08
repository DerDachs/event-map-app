/// Where invitation links point; the website renders a personal invite page.
const inviteHost = 'marketmate.cellarworks.dev';

/// Invitation link with the inviter's first name, team and market, so the
/// page and the iMessage preview can greet the friend personally:
/// https://marketmate.cellarworks.dev/t/K7Q2XM?from=Lena&team=Glühwein-Crew&m=…
Uri inviteUri({required String code, String? from, String? team, String? market}) => Uri.https(
      inviteHost,
      '/t/${code.toUpperCase()}',
      {
        if (from != null && from.trim().isNotEmpty) 'from': from.trim(),
        if (team != null && team.trim().isNotEmpty) 'team': team.trim(),
        if (market != null && market.trim().isNotEmpty) 'm': market.trim(),
      },
    );

/// The team code from an invitation: the web link above or the app link
/// marketmate://join?code=K7Q2XM. Null for anything else.
String? inviteCodeFrom(Uri uri) {
  String? code;
  if (uri.scheme == 'marketmate' && uri.host == 'join') {
    code = uri.queryParameters['code'];
  } else if ((uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host == inviteHost &&
      uri.pathSegments.length == 2 &&
      uri.pathSegments.first == 't') {
    code = uri.pathSegments[1];
  }
  code = code?.trim().toUpperCase();
  if (code == null || !RegExp(r'^[A-Z0-9]{4,10}$').hasMatch(code)) return null;
  return code;
}

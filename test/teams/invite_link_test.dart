import 'package:flutter_test/flutter_test.dart';
import 'package:market_mates/features/teams/logic/invite_link.dart';

void main() {
  test('builds a personal web link', () {
    final uri = inviteUri(code: 'k7q2xm', from: 'Lena', team: 'Glühwein-Crew', market: 'Lichterdorf');
    expect(uri.host, 'marketmate.cellarworks.dev');
    expect(uri.path, '/t/K7Q2XM');
    expect(uri.queryParameters, {'from': 'Lena', 'team': 'Glühwein-Crew', 'm': 'Lichterdorf'});
    expect(inviteUri(code: 'AB12CD', from: ' ').queryParameters, isEmpty);
  });

  test('reads the code from web and app links', () {
    expect(inviteCodeFrom(Uri.parse('https://marketmate.cellarworks.dev/t/k7q2xm?from=Lena')), 'K7Q2XM');
    expect(inviteCodeFrom(Uri.parse('marketmate://join?code=AB12CD')), 'AB12CD');
  });

  test('ignores other links and broken codes', () {
    expect(inviteCodeFrom(Uri.parse('https://example.com/t/AB12CD')), isNull);
    expect(inviteCodeFrom(Uri.parse('https://marketmate.cellarworks.dev/veranstalter')), isNull);
    expect(inviteCodeFrom(Uri.parse('marketmate://join?code=<script>')), isNull);
    expect(inviteCodeFrom(Uri.parse('marketmate://other?code=AB12CD')), isNull);
  });
}

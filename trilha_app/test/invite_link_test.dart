import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/services/install_referrer_service.dart';
import 'package:trilha_app/services/invite_deep_link_service.dart';

void main() {
  group('extractInviteLinkCode', () {
    test('reads the app link and both site links', () {
      expect(
        InviteDeepLinkService.extractInviteLinkCode('stway://i/abcdefg'),
        'ABCDEFG',
      );
      expect(
        InviteDeepLinkService.extractInviteLinkCode(
          'https://stway.com.br/i/ABCDEFG',
        ),
        'ABCDEFG',
      );
      expect(
        InviteDeepLinkService.extractInviteLinkCode(
          'https://stway-app.web.app/abrir/i?c=ABCDEFG',
        ),
        'ABCDEFG',
      );
    });

    test('ignores other links and bad codes', () {
      expect(
        InviteDeepLinkService.extractInviteLinkCode('stway://passe/ABCDEFGH'),
        isNull,
      );
      expect(
        InviteDeepLinkService.extractInviteLinkCode('stway://i/ABCDEF0'),
        isNull,
      );
      expect(
        InviteDeepLinkService.extractInviteLinkCode(
          'https://stway.com.br/sobre',
        ),
        isNull,
      );
    });

    test('a passe link is still a passe, not an invite', () {
      expect(
        InviteDeepLinkService.extractTrailGiftCode('stway://i/ABCDEFG'),
        isNull,
      );
    });
  });

  group('InstallReferrerService.parse', () {
    test('reads stway_i and stway_passe, ignores Play params', () {
      final both = InstallReferrerService.parse(
        'utm_source=google-play&stway_i=ABCDEFG&stway_passe=ABCDEFGH',
      );
      expect(both.invite, 'ABCDEFG');
      expect(both.passe, 'ABCDEFGH');
      final organic = InstallReferrerService.parse(
        'utm_source=google-play&utm_medium=organic',
      );
      expect(organic.invite, isNull);
      expect(organic.passe, isNull);
      expect(InstallReferrerService.parse(null).invite, isNull);
    });

    test('reads stway_c (Companhia) and rejects junk', () {
      final c = InstallReferrerService.parse(
        'utm_source=google-play&stway_c=ab12cd',
      );
      expect(c.companion, 'AB12CD');
      expect(c.invite, isNull);
      expect(
        InstallReferrerService.parse('stway_c=%3Cscript%3E').companion,
        isNull,
      );
      expect(organicCompanion(), isNull);
    });
  });

  group('Companion https link', () {
    test('builds and parses stway.com.br/c/CODE', () {
      final url = InviteDeepLinkService.companionHttpsUrl('ab12cd');
      expect(url, 'https://stway.com.br/c/AB12CD');
      expect(InviteDeepLinkService.extractCompanionCode(url), 'AB12CD');
      expect(
        InviteDeepLinkService.extractCompanionCode('stway://companhia/XY34ZW'),
        'XY34ZW',
      );
    });
  });
}

String? organicCompanion() =>
    InstallReferrerService.parse('utm_medium=organic').companion;

import 'dart:io';
import 'package:test/test.dart';
import 'package:df_safe_url/df_safe_url.dart';

void main() {
  group('DfSafeUrlGuard - Scheme, Userinfo, Port', () {
    const guard = DfSafeUrlGuard();

    test('rejects non-https scheme (http, ftp, etc.)', () async {
      expect(
        await guard.check(Uri.parse('http://example.com/unsub')),
        DfUrlGuardResult.unsafeScheme,
      );
      expect(await guard.isSafe(Uri.parse('http://example.com/unsub')), isFalse);

      expect(
        await guard.check(Uri.parse('ftp://example.com/unsub')),
        DfUrlGuardResult.unsafeScheme,
      );
    });

    test('rejects URLs with userinfo', () async {
      expect(
        await guard.check(Uri.parse('https://user:pass@example.com/unsub')),
        DfUrlGuardResult.hasUserInfo,
      );
      expect(
        await guard.isSafe(Uri.parse('https://admin@example.com/unsub')),
        isFalse,
      );
    });

    test('rejects non-443 ports', () async {
      expect(
        await guard.check(Uri.parse('https://example.com:8080/unsub')),
        DfUrlGuardResult.unsafePort,
      );
      expect(
        await guard.check(Uri.parse('https://example.com:80/unsub')),
        DfUrlGuardResult.unsafePort,
      );
      expect(
        await guard.check(Uri.parse('https://example.com:8443/unsub')),
        DfUrlGuardResult.unsafePort,
      );
    });

    test('accepts default port 443 or omitted port', () async {
      final mockGuard = DfSafeUrlGuard(
        dnsLookup: (host) async => [InternetAddress('93.184.216.34')],
      );
      expect(
        await mockGuard.check(Uri.parse('https://example.com/unsub')),
        DfUrlGuardResult.safe,
      );
      expect(
        await mockGuard.check(Uri.parse('https://example.com:443/unsub')),
        DfUrlGuardResult.safe,
      );
    });
  });

  group('DfSafeUrlGuard - Hostnames and IP Literals', () {
    final mockGuard = DfSafeUrlGuard(
      dnsLookup: (host) async => [InternetAddress('93.184.216.34')],
    );

    test('rejects localhost, .local, and .internal hostnames', () async {
      expect(
        await mockGuard.check(Uri.parse('https://localhost/unsub')),
        DfUrlGuardResult.blockedHost,
      );
      expect(
        await mockGuard.check(Uri.parse('https://foo.localhost/unsub')),
        DfUrlGuardResult.blockedHost,
      );
      expect(
        await mockGuard.check(Uri.parse('https://service.local/unsub')),
        DfUrlGuardResult.blockedHost,
      );
      expect(
        await mockGuard.check(Uri.parse('https://api.internal/unsub')),
        DfUrlGuardResult.blockedHost,
      );
    });

    test('rejects IP literals in loopback (127.0.0.0/8, ::1)', () async {
      expect(
        await mockGuard.check(Uri.parse('https://127.0.0.1/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://127.1.2.3/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://[::1]/unsub')),
        DfUrlGuardResult.privateIp,
      );
    });

    test('rejects IP literals in private ranges (RFC 1918)', () async {
      // 10.0.0.0/8
      expect(
        await mockGuard.check(Uri.parse('https://10.0.0.1/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://10.255.255.254/unsub')),
        DfUrlGuardResult.privateIp,
      );

      // 172.16.0.0/12
      expect(
        await mockGuard.check(Uri.parse('https://172.16.0.1/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://172.31.255.254/unsub')),
        DfUrlGuardResult.privateIp,
      );

      // 192.168.0.0/16
      expect(
        await mockGuard.check(Uri.parse('https://192.168.1.1/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://192.168.254.254/unsub')),
        DfUrlGuardResult.privateIp,
      );
    });

    test('rejects link-local (169.254.0.0/16, fe80::/10)', () async {
      expect(
        await mockGuard.check(Uri.parse('https://169.254.169.254/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://[fe80::1]/unsub')),
        DfUrlGuardResult.privateIp,
      );
    });

    test('rejects CGNAT (100.64.0.0/10) and ULA (fc00::/7)', () async {
      expect(
        await mockGuard.check(Uri.parse('https://100.64.0.1/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://100.127.255.254/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://[fc00::1]/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(
        await mockGuard.check(Uri.parse('https://[fd12:3456:789a::1]/unsub')),
        DfUrlGuardResult.privateIp,
      );
    });

    test('accepts public IP literal', () async {
      expect(
        await mockGuard.check(Uri.parse('https://93.184.216.34/unsub')),
        DfUrlGuardResult.safe,
      );
    });
  });

  group('DfSafeUrlGuard - DNS Resolution', () {
    test('rejects when DNS resolves to private IP', () async {
      final guard = DfSafeUrlGuard(
        dnsLookup: (host) async => [InternetAddress('10.0.0.5')],
      );
      expect(
        await guard.check(Uri.parse('https://evil-unsub.com/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(await guard.isSafe(Uri.parse('https://evil-unsub.com/unsub')), isFalse);
    });

    test('rejects when any of multiple resolved IPs is private/restricted', () async {
      final guard = DfSafeUrlGuard(
        dnsLookup: (host) async => [
          InternetAddress('93.184.216.34'),
          InternetAddress('127.0.0.1'),
        ],
      );
      expect(
        await guard.check(Uri.parse('https://mixed-unsub.com/unsub')),
        DfUrlGuardResult.privateIp,
      );
      expect(await guard.isSafe(Uri.parse('https://mixed-unsub.com/unsub')), isFalse);
    });

    test('rejects when DNS resolution fails or returns empty', () async {
      final failingGuard = DfSafeUrlGuard(
        dnsLookup: (host) async => throw const SocketException('NXDOMAIN'),
      );
      expect(
        await failingGuard.check(Uri.parse('https://nonexistent-domain.xyz/unsub')),
        DfUrlGuardResult.dnsFailed,
      );

      final emptyGuard = DfSafeUrlGuard(
        dnsLookup: (host) async => [],
      );
      expect(
        await emptyGuard.check(Uri.parse('https://empty-domain.xyz/unsub')),
        DfUrlGuardResult.dnsFailed,
      );
    });

    test('passes when all resolved IPs are public', () async {
      final guard = DfSafeUrlGuard(
        dnsLookup: (host) async => [
          InternetAddress('93.184.216.34'),
          InternetAddress('2606:2800:220:1:248:1893:25c8:1946'),
        ],
      );
      expect(
        await guard.check(Uri.parse('https://valid-sender.com/unsub')),
        DfUrlGuardResult.safe,
      );
      expect(await guard.isSafe(Uri.parse('https://valid-sender.com/unsub')), isTrue);
    });
  });
}

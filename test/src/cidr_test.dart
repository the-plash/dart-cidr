import 'package:cidr/cidr.dart';
import 'package:test/test.dart';

class TestCase {
  TestCase(this.cidr, this.contained, this.notContained);

  String cidr;
  List<String> contained;
  List<String> notContained;
}

List<String> unparsable = [
  '192.168.1.645/24',
  '192.168.4.4/33',
  '192.168.16.0',
  '192.168.16.0/24/12',
  '192.168/24',
  '2001:db8::/129',
  '2001:db8:::1/64',
  '2001:db8::1',
  'gggg::/64',
  '2001:db8::/64/1',
];

List<TestCase> ipv4TestCases = [
  TestCase(
    '192.168.1.0/24',
    ['192.168.1.1', '192.168.1.254', '192.168.1.255', '192.168.1.60'],
    ['192.168.2.0', '10.0.0.1', '192.168.0.1'],
  ),
  TestCase(
    '192.168.1.0/16',
    [
      '192.168.1.1',
      '192.168.1.254',
      '192.168.1.255',
      '192.168.1.60',
      '192.168.2.0',
      '192.168.0.1',
    ],
    ['10.0.0.1', '192.167.255.255', '192.169.0.0'],
  ),
  TestCase(
    '10.0.1.0/24',
    ['10.0.1.0', '10.0.1.1', '10.0.1.255'],
    ['192.168.1.1', '10.0.0.255', '10.0.2.0'],
  ),
  TestCase('8.8.8.8/32', ['8.8.8.8'], ['192.168.1.1', '8.8.8.9', '8.8.8.7']),
  TestCase(
    '192.168.224.0/20',
    ['192.168.239.255', '192.168.224.0'],
    ['192.168.240.0', '192.168.223.255'],
  ),
];

List<TestCase> ipv6TestCases = [
  TestCase(
    '2001:db8::/32',
    ['2001:db8::1', '2001:db8:0:1::1', '2001:db8:ffff:ffff::'],
    ['2001:db9::1', '2001:db7:ffff::', '::1'],
  ),
  TestCase(
    '2001:db8:1234::/48',
    ['2001:db8:1234::1', '2001:db8:1234:0:abcd::1'],
    ['2001:db8:1235::1', '2001:db8:1233:ffff::1'],
  ),
  TestCase(
    '2001:db8:abcd:0012::/64',
    ['2001:db8:abcd:12::1', '2001:db8:abcd:12:0:0:0:ffff'],
    ['2001:db8:abcd:13::', '2001:db8:abce:12::'],
  ),
  TestCase(
    'fd00::/8',
    ['fd00::1', 'fd12:3456:789a::1', 'fdff:ffff:ffff:ffff::'],
    ['fe00::1', 'fcff:ffff::', '2001:db8::1'],
  ),
  TestCase('::1/128', ['::1'], ['::', '::2', '2001:db8::1']),
  TestCase(
    'fe80::/10',
    ['fe80::1', 'febf:ffff:ffff:ffff::1'],
    ['fec0::1', 'fd00::1', '2001:db8::1'],
  ),
];

List<TestCase> ipv4BoundaryCases = [
  TestCase('0.0.0.0/0', ['0.0.0.0', '10.0.0.1', '255.255.255.255'], []),
  TestCase('255.255.255.255/32', ['255.255.255.255'], ['255.255.255.254', '0.0.0.0']),
  TestCase('203.0.113.7/32', ['203.0.113.7'], ['203.0.113.6', '203.0.113.8']),
];

List<TestCase> ipv6BoundaryCases = [
  TestCase('::/0', ['::', '::1', 'ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff'], []),
  TestCase(
    'ffff::/16',
    ['ffff::', 'ffff:0:0:0:0:0:0:1', 'ffff:ffff::'],
    ['fffe::1', 'fd00::1', '2001:db8::1'],
  ),
  TestCase('::1/128', ['::1'], ['::', '::2']),
];

List<TestCase> nonOctetMaskCases = [
  TestCase('10.0.0.0/9', ['10.0.0.1', '10.127.255.255'], ['10.128.0.0', '11.0.0.1']),
  TestCase(
    '172.16.0.0/17',
    ['172.16.0.1', '172.16.127.255'],
    ['172.16.128.0', '172.17.0.1'],
  ),
  TestCase(
    '2001:db8::/73',
    ['2001:db8::1', '2001:db8::ff'],
    ['2001:db8:0:0:80::1', '2001:db9::1'],
  ),
];

void main() {
  test('parses correctly', () {
    for (final c in ipv4TestCases) {
      expect(() => CIDR(c.cidr), returnsNormally);
    }
  });

  test('throws FormatException on parsing', () {
    for (final c in unparsable) {
      expect(() => CIDR(c), throwsFormatException);
    }
  });

  test('ipv4 containment', () {
    for (final c in ipv4TestCases) {
      for (final addr in c.contained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isTrue,
          reason: '${c.cidr} is expected to contain $addr',
        );
      }
      for (final addr in c.notContained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isFalse,
          reason: '${c.cidr} is expected to not contain $addr',
        );
      }
    }
  });

  test('ipv6 containment', () {
    for (final c in ipv6TestCases) {
      for (final addr in c.contained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isTrue,
          reason: '${c.cidr} is expected to contain $addr',
        );
      }
      for (final addr in c.notContained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isFalse,
          reason: '${c.cidr} is expected to not contain $addr',
        );
      }
    }
  });

  test('ipv4 boundary masks', () {
    for (final c in ipv4BoundaryCases) {
      for (final addr in c.contained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isTrue,
          reason: '${c.cidr} is expected to contain $addr',
        );
      }
      for (final addr in c.notContained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isFalse,
          reason: '${c.cidr} is expected to not contain $addr',
        );
      }
    }
  });

  test('ipv6 boundary masks', () {
    for (final c in ipv6BoundaryCases) {
      for (final addr in c.contained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isTrue,
          reason: '${c.cidr} is expected to contain $addr',
        );
      }
      for (final addr in c.notContained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isFalse,
          reason: '${c.cidr} is expected to not contain $addr',
        );
      }
    }
  });

  test('non-octet masks', () {
    for (final c in nonOctetMaskCases) {
      for (final addr in c.contained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isTrue,
          reason: '${c.cidr} is expected to contain $addr',
        );
      }
      for (final addr in c.notContained) {
        expect(
          CIDR(c.cidr).contains(addr),
          isFalse,
          reason: '${c.cidr} is expected to not contain $addr',
        );
      }
    }
  });

  test('mixed-family containment throws', () {
    expect(() => CIDR('10.0.0.0/8').contains('2001:db8::1'), throwsFormatException);
    expect(() => CIDR('2001:db8::/32').contains('10.0.0.1'), throwsFormatException);
  });

  test('contains throws on invalid address input', () {
    expect(() => CIDR('10.0.0.0/8').contains('10.0.0.999'), throwsFormatException);
    expect(() => CIDR('2001:db8::/32').contains('gggg::1'), throwsFormatException);
  });

  test('toString returns original cidr', () {
    const cidr = '192.168.1.0/24';
    expect(CIDR(cidr).toString(), cidr);
  });

  test('parses compressed ipv6 address', () {
    final range = CIDR('2001:db8::/32');
    expect(range.contains('2001:0db8:0000:0000:0000:0000:0000:0001'), isTrue);
  });
}

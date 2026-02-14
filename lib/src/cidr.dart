import 'dart:core';
import 'dart:math';
import 'dart:typed_data';

/// Parses and represents a CIDR range for IPv4 or IPv6 addresses.
///
/// ```dart
/// final range = CIDR('10.0.0.0/8');
/// final ok = range.contains('10.0.0.1');
/// ```
///
/// ```dart
/// final v6 = CIDR('2001:db8::/32');
/// final ok = v6.contains('2001:db8::1');
/// ```
///
/// Use [contains] to test whether an address is inside the CIDR range.
class CIDR {
  CIDR(String cidr) : _cidr = cidr {
    final splits = cidr.split('/');

    if (splits.length != 2) {
      throw const FormatException('invalid CIDR notation');
    }

    var mi = int.parse(splits[1]);

    try {
      _address = Uint8List.fromList(Uri.parseIPv6Address(splits[0]));
    } on FormatException {
      try {
        _address = Uint8List.fromList(Uri.parseIPv4Address(splits[0]));
      } on FormatException {
        throw const FormatException('invalid address format');
      }
    }

    if (mi < 0 || mi > _address.length * 8) {
      throw const FormatException('invalid mask');
    }

    _mask = Uint8List(_address.length);

    for (var i = 0; i < _address.length; i++) {
      if (mi >= 8) {
        _mask[i] = 0xFF;
      } else {
        _mask[i] = ~(pow(2, 8 - mi) - 1).toInt();
        break;
      }

      mi -= 8;
    }
  }

  final String _cidr;
  late final Uint8List _address;
  late final Uint8List _mask;

  /// Returns true when [addr] is contained within this CIDR range.
  ///
  /// Throws a [FormatException] if [addr] is not a valid IPv4 or IPv6 address,
  /// or if its address family does not match this CIDR's family.
  bool contains(String addr) {
    late Uint8List lAddr;
    switch (_address.length) {
      case 4:
        lAddr = Uint8List.fromList(Uri.parseIPv4Address(addr));
      case 16:
        lAddr = Uint8List.fromList(Uri.parseIPv6Address(addr));
    }

    for (var i = 0; i < lAddr.length; i++) {
      if (lAddr[i] & _mask[i] != _address[i] & _mask[i]) {
        return false;
      }
    }

    return true;
  }

  @override
  String toString() {
    return _cidr;
  }
}

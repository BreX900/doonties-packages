import 'dart:math' as math_lib;

import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
// ignore: depend_on_referenced_packages
import 'package:rational/rational.dart';

extension on num {
  Fixed toFixed() {
    final value = this;
    assert(value.isFinite, 'Value ($this) is not finite number.');
    return value is int ? Fixed.fromInt(value) : Fixed.parse('$this');
  }
}

extension on Rational {
  Decimal toFixedDecimal() => toDecimal(scaleOnInfinitePrecision: Fixed.defaultPrecision);
}

@immutable
class const Fixed(final Decimal _decimal) implements Comparable<Fixed> {
  static int defaultPrecision = 12;

  static final Fixed zero = Fixed(Decimal.zero);
  static final Fixed one = Fixed(Decimal.one);
  static final Fixed ten = Fixed.fromInt(10);
  static final Fixed hundred = Fixed.fromInt(100);

  factory Fixed.fromInt(int value) => Fixed(Decimal.fromInt(value));
  static Fixed parse(String value) => Fixed(Decimal.parse(value));
  static Fixed? tryParse(String value) {
    final decimal = Decimal.tryParse(value);
    return decimal != null ? Fixed(decimal) : null;
  }

  factory Fixed.fromDouble(double value) => value.toFixed();
  factory Fixed.fromJson(String value) => Fixed.parse(value);

  static T max<T extends Decimal>(T a, T b) => a > b ? a : b;

  static T min<T extends Decimal>(T a, T b) => a > b ? b : a;

  Fixed log(int exponent) =>
      math_lib.pow(toDouble(), (Fixed.one / Fixed.fromInt(exponent)).toDouble()).toFixed();

  Fixed operator -() => Fixed(-_decimal);

  Fixed operator +(Fixed other) => Fixed(_decimal + other._decimal);

  Fixed operator -(Fixed other) => Fixed(_decimal - other._decimal);

  Fixed operator *(Fixed other) => Fixed(_decimal * other._decimal);

  Fixed operator /(Fixed other) => Fixed((_decimal / other._decimal).toFixedDecimal());

  bool operator >(Fixed other) => _decimal > other._decimal;

  bool operator >=(Fixed other) => _decimal >= other._decimal;

  bool operator <(Fixed other) => _decimal < other._decimal;

  bool operator <=(Fixed other) => _decimal <= other._decimal;

  Fixed abs() => Fixed(_decimal.abs());

  double toDouble() => _decimal.toDouble();

  Decimal toDecimal() => _decimal;

  BigInt toBigInt() => _decimal.toBigInt();

  String toJson() => _decimal.toJson();

  @override
  int compareTo(Fixed other) => _decimal.compareTo(other._decimal);

  @override
  bool operator ==(Object other) => other is Fixed && _decimal == other._decimal;

  @override
  int get hashCode => _decimal.hashCode;
}

extension ToFixedIntExtension on int {
  Fixed toFixed() => Fixed.fromInt(this);
}

extension IterableFixedExtensions on Iterable<Fixed> {
  Fixed get sum => fold(Fixed.zero, (sum, e) => sum + e);
  Fixed get average => fold(Fixed.zero, (sum, e) => sum + e) / Fixed.fromInt(length);
}

// extension IterableExtensions on Iterable<Rational> {
//   Rational get sum => fold(Rational.zero, (sum, e) => sum + e);
//
//   Rational get average {
//     var result = Rational.zero;
//     var count = Rational.zero;
//     for (final value in this) {
//       count += Rational.one;
//       result += (value - result) / count;
//     }
//     return result;
//   }
// }

// extension type Fixed(Decimal _decimal) implements Decimal {
//   static int defaultPrecision = 12;
//
//   static final Fixed zero = Fixed(Decimal.zero);
//   static final Fixed one = Fixed(Decimal.one);
//   static final Fixed ten = Fixed.fromInt(10);
//   static final Fixed hundred = Fixed.fromInt(100);
//
//   factory Fixed.fromInt(int value) => Fixed(Decimal.fromInt(value));
//   static Fixed parse(String value) => Fixed(Decimal.parse(value));
//   factory Fixed.fromDouble(double value) => Fixed(value.toFixed());
//   factory Fixed.fromJson(String value) => Fixed.parse(value);
//
//   static T max<T extends Decimal>(T a, T b) => a > b ? a : b;
//
//   static T min<T extends Decimal>(T a, T b) => a > b ? b : a;
//
//   Fixed log(int exponent) =>
//       math_lib.pow(toDouble(), (Fixed.one / Fixed.fromInt(exponent)).toDouble()).toFixed();
//
//   @redeclare
//   Fixed operator -() => Fixed(-_decimal);
//
//   @redeclare
//   Fixed operator +(Fixed other) => Fixed(_decimal + other._decimal);
//
//   @redeclare
//   Fixed operator -(Fixed other) => Fixed(_decimal - other._decimal);
//
//   @redeclare
//   Fixed operator *(Fixed other) => Fixed(_decimal * other._decimal);
//
//   @redeclare
//   Fixed operator /(Fixed other) => Fixed((_decimal / other._decimal).toFixedDecimal());
//
//   @redeclare
//   Fixed abs() => Fixed(_decimal.abs());
//
//   Decimal toDecimal() => _decimal;
// }

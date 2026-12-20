/// Helpers for mobile numbers with a country selector.
///
/// A number is stored in canonical form: dial code + national number, digits
/// only (for example `8801712345678` for Bangladesh or `971501234567` for the
/// UAE). Bangladesh numbers keep the old `8801XXXXXXXXX` form so existing
/// accounts and records still match.
class PhoneCountry {
  /// ISO 3166-1 alpha-2 code, for example `BD`.
  final String code;
  final String name;

  /// Dial code without the plus sign, for example `880`.
  final String dialCode;
  final String flag;

  /// Valid lengths of the national number, with no trunk `0` and no dial code.
  final List<int> nationalLengths;

  const PhoneCountry({
    required this.code,
    required this.name,
    required this.dialCode,
    required this.flag,
    required this.nationalLengths,
  });
}

class Phone {
  Phone._();

  static const PhoneCountry bangladesh = PhoneCountry(
    code: 'BD',
    name: 'Bangladesh',
    dialCode: '880',
    flag: '🇧🇩',
    nationalLengths: [10],
  );

  /// Countries shown in the picker. Bangladesh is first and is the default.
  static const List<PhoneCountry> countries = [
    bangladesh,
    PhoneCountry(
      code: 'IN',
      name: 'India',
      dialCode: '91',
      flag: '🇮🇳',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'PK',
      name: 'Pakistan',
      dialCode: '92',
      flag: '🇵🇰',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'SA',
      name: 'Saudi Arabia',
      dialCode: '966',
      flag: '🇸🇦',
      nationalLengths: [9],
    ),
    PhoneCountry(
      code: 'AE',
      name: 'United Arab Emirates',
      dialCode: '971',
      flag: '🇦🇪',
      nationalLengths: [9],
    ),
    PhoneCountry(
      code: 'QA',
      name: 'Qatar',
      dialCode: '974',
      flag: '🇶🇦',
      nationalLengths: [8],
    ),
    PhoneCountry(
      code: 'KW',
      name: 'Kuwait',
      dialCode: '965',
      flag: '🇰🇼',
      nationalLengths: [8],
    ),
    PhoneCountry(
      code: 'OM',
      name: 'Oman',
      dialCode: '968',
      flag: '🇴🇲',
      nationalLengths: [8],
    ),
    PhoneCountry(
      code: 'BH',
      name: 'Bahrain',
      dialCode: '973',
      flag: '🇧🇭',
      nationalLengths: [8],
    ),
    PhoneCountry(
      code: 'MY',
      name: 'Malaysia',
      dialCode: '60',
      flag: '🇲🇾',
      nationalLengths: [9, 10],
    ),
    PhoneCountry(
      code: 'SG',
      name: 'Singapore',
      dialCode: '65',
      flag: '🇸🇬',
      nationalLengths: [8],
    ),
    PhoneCountry(
      code: 'GB',
      name: 'United Kingdom',
      dialCode: '44',
      flag: '🇬🇧',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'US',
      name: 'United States',
      dialCode: '1',
      flag: '🇺🇸',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'CA',
      name: 'Canada',
      dialCode: '1',
      flag: '🇨🇦',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'IT',
      name: 'Italy',
      dialCode: '39',
      flag: '🇮🇹',
      nationalLengths: [9, 10],
    ),
    PhoneCountry(
      code: 'JP',
      name: 'Japan',
      dialCode: '81',
      flag: '🇯🇵',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'AU',
      name: 'Australia',
      dialCode: '61',
      flag: '🇦🇺',
      nationalLengths: [9],
    ),
    PhoneCountry(
      code: 'NP',
      name: 'Nepal',
      dialCode: '977',
      flag: '🇳🇵',
      nationalLengths: [10],
    ),
    PhoneCountry(
      code: 'LK',
      name: 'Sri Lanka',
      dialCode: '94',
      flag: '🇱🇰',
      nationalLengths: [9],
    ),
    PhoneCountry(
      code: 'MV',
      name: 'Maldives',
      dialCode: '960',
      flag: '🇲🇻',
      nationalLengths: [7],
    ),
    PhoneCountry(
      code: 'TR',
      name: 'Turkey',
      dialCode: '90',
      flag: '🇹🇷',
      nationalLengths: [10],
    ),
  ];

  /// Countries sorted by dial code length, longest first. Used to match a
  /// stored number back to its country.
  static final List<PhoneCountry> _byDialLength = [...countries]
    ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));

  static final RegExp _bdCanonical = RegExp(r'^8801[3-9]\d{8}$');
  static final RegExp _bdNational = RegExp(r'^1[3-9]\d{8}$');

  static String _digitsOf(String value) => value.replaceAll(RegExp(r'\D'), '');

  static bool _validNational(PhoneCountry country, String national) {
    if (country.code == 'BD') return _bdNational.hasMatch(national);
    return country.nationalLengths.contains(national.length);
  }

  /// Returns the canonical form (dial code + national digits) for [input]
  /// typed with [country] selected, or null if the number is not valid.
  ///
  /// Accepts a trunk `0` in front (for example `01712345678`), spaces and
  /// dashes, and a pasted number that already starts with `+` or the dial code.
  static String? normalizeNational(PhoneCountry country, String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    var digits = _digitsOf(trimmed);
    if (trimmed.startsWith('+') && digits.startsWith(country.dialCode)) {
      digits = digits.substring(country.dialCode.length);
    }

    var national = digits.replaceFirst(RegExp(r'^0+'), '');
    if (_validNational(country, national)) {
      return '${country.dialCode}$national';
    }

    // The number may include the dial code but no plus sign.
    if (digits.startsWith(country.dialCode)) {
      national = digits
          .substring(country.dialCode.length)
          .replaceFirst(RegExp(r'^0+'), '');
      if (_validNational(country, national)) {
        return '${country.dialCode}$national';
      }
    }
    return null;
  }

  /// Form-field validator for the national number part.
  static String? validateNational(PhoneCountry country, String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Enter your mobile number';
    }
    if (normalizeNational(country, input) == null) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  /// Hint text for the national number box.
  static String hintFor(PhoneCountry country) =>
      country.code == 'BD' ? '01XXXXXXXXX' : 'Mobile number';

  /// Old Bangladesh-only helpers, kept so existing callers still work.
  static String? normalize(String input) =>
      normalizeNational(bangladesh, input);

  static String? validate(String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Enter your mobile number';
    }
    if (normalize(input) == null) {
      return 'Enter a valid mobile number (01XXXXXXXXX)';
    }
    return null;
  }

  /// `8801712345678` → `01712345678`
  static String toLocal(String canonical) =>
      canonical.startsWith('88') ? canonical.substring(2) : canonical;

  /// `8801712345678` → `+880 1712-345678`; other countries → `+971 501234567`.
  static String pretty(String canonical) {
    final digits = _digitsOf(canonical);
    if (digits.isEmpty) return canonical;
    if (_bdCanonical.hasMatch(digits)) {
      return '+880 ${digits.substring(3, 7)}-${digits.substring(7)}';
    }
    for (final country in _byDialLength) {
      if (!digits.startsWith(country.dialCode)) continue;
      final national = digits.substring(country.dialCode.length);
      if (_validNational(country, national)) {
        return '+${country.dialCode} $national';
      }
    }
    return canonical.startsWith('+') ? canonical : '+$digits';
  }

  /// Text to save in a profile record: local form for Bangladesh
  /// (`01712345678`), `+<dial> <number>` for other countries.
  static String storageString(PhoneCountry country, String input) {
    final canonical = normalizeNational(country, input);
    if (canonical == null) return input.trim();
    if (country.code == 'BD' && _bdCanonical.hasMatch(canonical)) {
      return '0${canonical.substring(3)}';
    }
    return '+${country.dialCode} ${canonical.substring(country.dialCode.length)}';
  }

  /// Splits a saved number back into its country and national digits, so the
  /// form can be filled again. Falls back to Bangladesh.
  static (PhoneCountry, String) parse(String raw) {
    final trimmed = raw.trim();
    final digits = _digitsOf(trimmed);
    if (trimmed.startsWith('+')) {
      for (final country in _byDialLength) {
        if (!digits.startsWith(country.dialCode)) continue;
        final national = digits.substring(country.dialCode.length);
        if (_validNational(country, national)) return (country, national);
      }
    }
    final bd = normalizeNational(bangladesh, trimmed);
    if (bd != null) return (bangladesh, bd.substring(3));
    return (bangladesh, digits.replaceFirst(RegExp(r'^0+'), ''));
  }
}

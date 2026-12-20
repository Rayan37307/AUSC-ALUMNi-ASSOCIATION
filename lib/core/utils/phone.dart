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
  /// One value means an exact length. Two values mean a min-to-max range.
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

  /// All countries and territories with a dial code. Bangladesh is first
  static const List<PhoneCountry> countries = [
    PhoneCountry(
      code: 'BD',
      name: 'Bangladesh',
      dialCode: '880',
      flag: '🇧🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AF',
      name: 'Afghanistan',
      dialCode: '93',
      flag: '🇦🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AX',
      name: 'Åland Islands',
      dialCode: '358',
      flag: '🇦🇽',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AL',
      name: 'Albania',
      dialCode: '355',
      flag: '🇦🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DZ',
      name: 'Algeria',
      dialCode: '213',
      flag: '🇩🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AS',
      name: 'American Samoa',
      dialCode: '1684',
      flag: '🇦🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AD',
      name: 'Andorra',
      dialCode: '376',
      flag: '🇦🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AO',
      name: 'Angola',
      dialCode: '244',
      flag: '🇦🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AI',
      name: 'Anguilla',
      dialCode: '1264',
      flag: '🇦🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AQ',
      name: 'Antarctica',
      dialCode: '672',
      flag: '🇦🇶',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AG',
      name: 'Antigua & Barbuda',
      dialCode: '1268',
      flag: '🇦🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AR',
      name: 'Argentina',
      dialCode: '54',
      flag: '🇦🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AM',
      name: 'Armenia',
      dialCode: '374',
      flag: '🇦🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AW',
      name: 'Aruba',
      dialCode: '297',
      flag: '🇦🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AU',
      name: 'Australia',
      dialCode: '61',
      flag: '🇦🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AT',
      name: 'Austria',
      dialCode: '43',
      flag: '🇦🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AZ',
      name: 'Azerbaijan',
      dialCode: '994',
      flag: '🇦🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BS',
      name: 'Bahamas',
      dialCode: '1242',
      flag: '🇧🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BH',
      name: 'Bahrain',
      dialCode: '973',
      flag: '🇧🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BB',
      name: 'Barbados',
      dialCode: '1246',
      flag: '🇧🇧',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BY',
      name: 'Belarus',
      dialCode: '375',
      flag: '🇧🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BE',
      name: 'Belgium',
      dialCode: '32',
      flag: '🇧🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BZ',
      name: 'Belize',
      dialCode: '501',
      flag: '🇧🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BJ',
      name: 'Benin',
      dialCode: '229',
      flag: '🇧🇯',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BM',
      name: 'Bermuda',
      dialCode: '1441',
      flag: '🇧🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BT',
      name: 'Bhutan',
      dialCode: '975',
      flag: '🇧🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BO',
      name: 'Bolivia',
      dialCode: '591',
      flag: '🇧🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BA',
      name: 'Bosnia',
      dialCode: '387',
      flag: '🇧🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BW',
      name: 'Botswana',
      dialCode: '267',
      flag: '🇧🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BV',
      name: 'Bouvet Island',
      dialCode: '47',
      flag: '🇧🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BR',
      name: 'Brazil',
      dialCode: '55',
      flag: '🇧🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IO',
      name: 'British Indian Ocean Territory',
      dialCode: '246',
      flag: '🇮🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VG',
      name: 'British Virgin Islands',
      dialCode: '1284',
      flag: '🇻🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BN',
      name: 'Brunei',
      dialCode: '673',
      flag: '🇧🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BG',
      name: 'Bulgaria',
      dialCode: '359',
      flag: '🇧🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BF',
      name: 'Burkina Faso',
      dialCode: '226',
      flag: '🇧🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BI',
      name: 'Burundi',
      dialCode: '257',
      flag: '🇧🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KH',
      name: 'Cambodia',
      dialCode: '855',
      flag: '🇰🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CM',
      name: 'Cameroon',
      dialCode: '237',
      flag: '🇨🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CA',
      name: 'Canada',
      dialCode: '1',
      flag: '🇨🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CV',
      name: 'Cape Verde',
      dialCode: '238',
      flag: '🇨🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BQ',
      name: 'Caribbean Netherlands',
      dialCode: '599',
      flag: '🇧🇶',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KY',
      name: 'Cayman Islands',
      dialCode: '1345',
      flag: '🇰🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CF',
      name: 'Central African Republic',
      dialCode: '236',
      flag: '🇨🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TD',
      name: 'Chad',
      dialCode: '235',
      flag: '🇹🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CL',
      name: 'Chile',
      dialCode: '56',
      flag: '🇨🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CN',
      name: 'China',
      dialCode: '86',
      flag: '🇨🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CX',
      name: 'Christmas Island',
      dialCode: '61',
      flag: '🇨🇽',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CC',
      name: 'Cocos Islands',
      dialCode: '61',
      flag: '🇨🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CO',
      name: 'Colombia',
      dialCode: '57',
      flag: '🇨🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KM',
      name: 'Comoros',
      dialCode: '269',
      flag: '🇰🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CG',
      name: 'Congo',
      dialCode: '242',
      flag: '🇨🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CK',
      name: 'Cook Islands',
      dialCode: '682',
      flag: '🇨🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CR',
      name: 'Costa Rica',
      dialCode: '506',
      flag: '🇨🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CI',
      name: "Côte d'Ivoire",
      dialCode: '225',
      flag: '🇨🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HR',
      name: 'Croatia',
      dialCode: '385',
      flag: '🇭🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CU',
      name: 'Cuba',
      dialCode: '53',
      flag: '🇨🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CW',
      name: 'Curaçao',
      dialCode: '599',
      flag: '🇨🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CY',
      name: 'Cyprus',
      dialCode: '357',
      flag: '🇨🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CZ',
      name: 'Czechia',
      dialCode: '420',
      flag: '🇨🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DK',
      name: 'Denmark',
      dialCode: '45',
      flag: '🇩🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DJ',
      name: 'Djibouti',
      dialCode: '253',
      flag: '🇩🇯',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DM',
      name: 'Dominica',
      dialCode: '1767',
      flag: '🇩🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DO',
      name: 'Dominican Republic',
      dialCode: '180918291849',
      flag: '🇩🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CD',
      name: 'DR Congo',
      dialCode: '243',
      flag: '🇨🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'EC',
      name: 'Ecuador',
      dialCode: '593',
      flag: '🇪🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'EG',
      name: 'Egypt',
      dialCode: '20',
      flag: '🇪🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SV',
      name: 'El Salvador',
      dialCode: '503',
      flag: '🇸🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GQ',
      name: 'Equatorial Guinea',
      dialCode: '240',
      flag: '🇬🇶',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ER',
      name: 'Eritrea',
      dialCode: '291',
      flag: '🇪🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'EE',
      name: 'Estonia',
      dialCode: '372',
      flag: '🇪🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SZ',
      name: 'Eswatini',
      dialCode: '268',
      flag: '🇸🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ET',
      name: 'Ethiopia',
      dialCode: '251',
      flag: '🇪🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FK',
      name: 'Falkland Islands',
      dialCode: '500',
      flag: '🇫🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FO',
      name: 'Faroe Islands',
      dialCode: '298',
      flag: '🇫🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FJ',
      name: 'Fiji',
      dialCode: '679',
      flag: '🇫🇯',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FI',
      name: 'Finland',
      dialCode: '358',
      flag: '🇫🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FR',
      name: 'France',
      dialCode: '33',
      flag: '🇫🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GF',
      name: 'French Guiana',
      dialCode: '594',
      flag: '🇬🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PF',
      name: 'French Polynesia',
      dialCode: '689',
      flag: '🇵🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TF',
      name: 'French Southern Territories',
      dialCode: '262',
      flag: '🇹🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GA',
      name: 'Gabon',
      dialCode: '241',
      flag: '🇬🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GM',
      name: 'Gambia',
      dialCode: '220',
      flag: '🇬🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GE',
      name: 'Georgia',
      dialCode: '995',
      flag: '🇬🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'DE',
      name: 'Germany',
      dialCode: '49',
      flag: '🇩🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GH',
      name: 'Ghana',
      dialCode: '233',
      flag: '🇬🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GI',
      name: 'Gibraltar',
      dialCode: '350',
      flag: '🇬🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GR',
      name: 'Greece',
      dialCode: '30',
      flag: '🇬🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GL',
      name: 'Greenland',
      dialCode: '299',
      flag: '🇬🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GD',
      name: 'Grenada',
      dialCode: '1473',
      flag: '🇬🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GP',
      name: 'Guadeloupe',
      dialCode: '590',
      flag: '🇬🇵',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GU',
      name: 'Guam',
      dialCode: '1671',
      flag: '🇬🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GT',
      name: 'Guatemala',
      dialCode: '502',
      flag: '🇬🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GG',
      name: 'Guernsey',
      dialCode: '44',
      flag: '🇬🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GN',
      name: 'Guinea',
      dialCode: '224',
      flag: '🇬🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GW',
      name: 'Guinea-Bissau',
      dialCode: '245',
      flag: '🇬🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GY',
      name: 'Guyana',
      dialCode: '592',
      flag: '🇬🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HT',
      name: 'Haiti',
      dialCode: '509',
      flag: '🇭🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HM',
      name: 'Heard & McDonald Islands',
      dialCode: '672',
      flag: '🇭🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HN',
      name: 'Honduras',
      dialCode: '504',
      flag: '🇭🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HK',
      name: 'Hong Kong',
      dialCode: '852',
      flag: '🇭🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'HU',
      name: 'Hungary',
      dialCode: '36',
      flag: '🇭🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IS',
      name: 'Iceland',
      dialCode: '354',
      flag: '🇮🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IN',
      name: 'India',
      dialCode: '91',
      flag: '🇮🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ID',
      name: 'Indonesia',
      dialCode: '62',
      flag: '🇮🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IR',
      name: 'Iran',
      dialCode: '98',
      flag: '🇮🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IQ',
      name: 'Iraq',
      dialCode: '964',
      flag: '🇮🇶',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IE',
      name: 'Ireland',
      dialCode: '353',
      flag: '🇮🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IM',
      name: 'Isle of Man',
      dialCode: '44',
      flag: '🇮🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IL',
      name: 'Israel',
      dialCode: '972',
      flag: '🇮🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'IT',
      name: 'Italy',
      dialCode: '39',
      flag: '🇮🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'JM',
      name: 'Jamaica',
      dialCode: '1876',
      flag: '🇯🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'JP',
      name: 'Japan',
      dialCode: '81',
      flag: '🇯🇵',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'JE',
      name: 'Jersey',
      dialCode: '44',
      flag: '🇯🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'JO',
      name: 'Jordan',
      dialCode: '962',
      flag: '🇯🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KZ',
      name: 'Kazakhstan',
      dialCode: '7',
      flag: '🇰🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KE',
      name: 'Kenya',
      dialCode: '254',
      flag: '🇰🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KI',
      name: 'Kiribati',
      dialCode: '686',
      flag: '🇰🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KW',
      name: 'Kuwait',
      dialCode: '965',
      flag: '🇰🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KG',
      name: 'Kyrgyzstan',
      dialCode: '996',
      flag: '🇰🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LA',
      name: 'Laos',
      dialCode: '856',
      flag: '🇱🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LV',
      name: 'Latvia',
      dialCode: '371',
      flag: '🇱🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LB',
      name: 'Lebanon',
      dialCode: '961',
      flag: '🇱🇧',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LS',
      name: 'Lesotho',
      dialCode: '266',
      flag: '🇱🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LR',
      name: 'Liberia',
      dialCode: '231',
      flag: '🇱🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LY',
      name: 'Libya',
      dialCode: '218',
      flag: '🇱🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LI',
      name: 'Liechtenstein',
      dialCode: '423',
      flag: '🇱🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LT',
      name: 'Lithuania',
      dialCode: '370',
      flag: '🇱🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LU',
      name: 'Luxembourg',
      dialCode: '352',
      flag: '🇱🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MO',
      name: 'Macao',
      dialCode: '853',
      flag: '🇲🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MG',
      name: 'Madagascar',
      dialCode: '261',
      flag: '🇲🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MW',
      name: 'Malawi',
      dialCode: '265',
      flag: '🇲🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MY',
      name: 'Malaysia',
      dialCode: '60',
      flag: '🇲🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MV',
      name: 'Maldives',
      dialCode: '960',
      flag: '🇲🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ML',
      name: 'Mali',
      dialCode: '223',
      flag: '🇲🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MT',
      name: 'Malta',
      dialCode: '356',
      flag: '🇲🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MH',
      name: 'Marshall Islands',
      dialCode: '692',
      flag: '🇲🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MQ',
      name: 'Martinique',
      dialCode: '596',
      flag: '🇲🇶',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MR',
      name: 'Mauritania',
      dialCode: '222',
      flag: '🇲🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MU',
      name: 'Mauritius',
      dialCode: '230',
      flag: '🇲🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'YT',
      name: 'Mayotte',
      dialCode: '262',
      flag: '🇾🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MX',
      name: 'Mexico',
      dialCode: '52',
      flag: '🇲🇽',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'FM',
      name: 'Micronesia',
      dialCode: '691',
      flag: '🇫🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MD',
      name: 'Moldova',
      dialCode: '373',
      flag: '🇲🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MC',
      name: 'Monaco',
      dialCode: '377',
      flag: '🇲🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MN',
      name: 'Mongolia',
      dialCode: '976',
      flag: '🇲🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ME',
      name: 'Montenegro',
      dialCode: '382',
      flag: '🇲🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MS',
      name: 'Montserrat',
      dialCode: '1664',
      flag: '🇲🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MA',
      name: 'Morocco',
      dialCode: '212',
      flag: '🇲🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MZ',
      name: 'Mozambique',
      dialCode: '258',
      flag: '🇲🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MM',
      name: 'Myanmar',
      dialCode: '95',
      flag: '🇲🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NA',
      name: 'Namibia',
      dialCode: '264',
      flag: '🇳🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NR',
      name: 'Nauru',
      dialCode: '674',
      flag: '🇳🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NP',
      name: 'Nepal',
      dialCode: '977',
      flag: '🇳🇵',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NL',
      name: 'Netherlands',
      dialCode: '31',
      flag: '🇳🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NC',
      name: 'New Caledonia',
      dialCode: '687',
      flag: '🇳🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NZ',
      name: 'New Zealand',
      dialCode: '64',
      flag: '🇳🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NI',
      name: 'Nicaragua',
      dialCode: '505',
      flag: '🇳🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NE',
      name: 'Niger',
      dialCode: '227',
      flag: '🇳🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NG',
      name: 'Nigeria',
      dialCode: '234',
      flag: '🇳🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NU',
      name: 'Niue',
      dialCode: '683',
      flag: '🇳🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NF',
      name: 'Norfolk Island',
      dialCode: '672',
      flag: '🇳🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KP',
      name: 'North Korea',
      dialCode: '850',
      flag: '🇰🇵',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MK',
      name: 'North Macedonia',
      dialCode: '389',
      flag: '🇲🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MP',
      name: 'Northern Mariana Islands',
      dialCode: '1670',
      flag: '🇲🇵',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'NO',
      name: 'Norway',
      dialCode: '47',
      flag: '🇳🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'OM',
      name: 'Oman',
      dialCode: '968',
      flag: '🇴🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PK',
      name: 'Pakistan',
      dialCode: '92',
      flag: '🇵🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PW',
      name: 'Palau',
      dialCode: '680',
      flag: '🇵🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PS',
      name: 'Palestine',
      dialCode: '970',
      flag: '🇵🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PA',
      name: 'Panama',
      dialCode: '507',
      flag: '🇵🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PG',
      name: 'Papua New Guinea',
      dialCode: '675',
      flag: '🇵🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PY',
      name: 'Paraguay',
      dialCode: '595',
      flag: '🇵🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PE',
      name: 'Peru',
      dialCode: '51',
      flag: '🇵🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PH',
      name: 'Philippines',
      dialCode: '63',
      flag: '🇵🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PN',
      name: 'Pitcairn',
      dialCode: '870',
      flag: '🇵🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PL',
      name: 'Poland',
      dialCode: '48',
      flag: '🇵🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PT',
      name: 'Portugal',
      dialCode: '351',
      flag: '🇵🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PR',
      name: 'Puerto Rico',
      dialCode: '1',
      flag: '🇵🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'QA',
      name: 'Qatar',
      dialCode: '974',
      flag: '🇶🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'RE',
      name: 'Réunion',
      dialCode: '262',
      flag: '🇷🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'RO',
      name: 'Romania',
      dialCode: '40',
      flag: '🇷🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'RU',
      name: 'Russia',
      dialCode: '7',
      flag: '🇷🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'RW',
      name: 'Rwanda',
      dialCode: '250',
      flag: '🇷🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'WS',
      name: 'Samoa',
      dialCode: '685',
      flag: '🇼🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SM',
      name: 'San Marino',
      dialCode: '378',
      flag: '🇸🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ST',
      name: 'São Tomé & Príncipe',
      dialCode: '239',
      flag: '🇸🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SA',
      name: 'Saudi Arabia',
      dialCode: '966',
      flag: '🇸🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SN',
      name: 'Senegal',
      dialCode: '221',
      flag: '🇸🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'RS',
      name: 'Serbia',
      dialCode: '381',
      flag: '🇷🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SC',
      name: 'Seychelles',
      dialCode: '248',
      flag: '🇸🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SL',
      name: 'Sierra Leone',
      dialCode: '232',
      flag: '🇸🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SG',
      name: 'Singapore',
      dialCode: '65',
      flag: '🇸🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SX',
      name: 'Sint Maarten',
      dialCode: '1721',
      flag: '🇸🇽',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SK',
      name: 'Slovakia',
      dialCode: '421',
      flag: '🇸🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SI',
      name: 'Slovenia',
      dialCode: '386',
      flag: '🇸🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SB',
      name: 'Solomon Islands',
      dialCode: '677',
      flag: '🇸🇧',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SO',
      name: 'Somalia',
      dialCode: '252',
      flag: '🇸🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ZA',
      name: 'South Africa',
      dialCode: '27',
      flag: '🇿🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GS',
      name: 'South Georgia & South Sandwich Islands',
      dialCode: '500',
      flag: '🇬🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KR',
      name: 'South Korea',
      dialCode: '82',
      flag: '🇰🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SS',
      name: 'South Sudan',
      dialCode: '211',
      flag: '🇸🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ES',
      name: 'Spain',
      dialCode: '34',
      flag: '🇪🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LK',
      name: 'Sri Lanka',
      dialCode: '94',
      flag: '🇱🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'BL',
      name: 'St. Barthélemy',
      dialCode: '590',
      flag: '🇧🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SH',
      name: 'St. Helena',
      dialCode: '290',
      flag: '🇸🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'KN',
      name: 'St. Kitts & Nevis',
      dialCode: '1869',
      flag: '🇰🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'LC',
      name: 'St. Lucia',
      dialCode: '1758',
      flag: '🇱🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'MF',
      name: 'St. Martin',
      dialCode: '590',
      flag: '🇲🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'PM',
      name: 'St. Pierre & Miquelon',
      dialCode: '508',
      flag: '🇵🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VC',
      name: 'St. Vincent & Grenadines',
      dialCode: '1784',
      flag: '🇻🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SD',
      name: 'Sudan',
      dialCode: '249',
      flag: '🇸🇩',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SR',
      name: 'Suriname',
      dialCode: '597',
      flag: '🇸🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SJ',
      name: 'Svalbard & Jan Mayen',
      dialCode: '47',
      flag: '🇸🇯',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SE',
      name: 'Sweden',
      dialCode: '46',
      flag: '🇸🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'CH',
      name: 'Switzerland',
      dialCode: '41',
      flag: '🇨🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'SY',
      name: 'Syria',
      dialCode: '963',
      flag: '🇸🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TW',
      name: 'Taiwan',
      dialCode: '886',
      flag: '🇹🇼',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TJ',
      name: 'Tajikistan',
      dialCode: '992',
      flag: '🇹🇯',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TZ',
      name: 'Tanzania',
      dialCode: '255',
      flag: '🇹🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TH',
      name: 'Thailand',
      dialCode: '66',
      flag: '🇹🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TL',
      name: 'Timor-Leste',
      dialCode: '670',
      flag: '🇹🇱',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TG',
      name: 'Togo',
      dialCode: '228',
      flag: '🇹🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TK',
      name: 'Tokelau',
      dialCode: '690',
      flag: '🇹🇰',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TO',
      name: 'Tonga',
      dialCode: '676',
      flag: '🇹🇴',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TT',
      name: 'Trinidad & Tobago',
      dialCode: '1868',
      flag: '🇹🇹',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TN',
      name: 'Tunisia',
      dialCode: '216',
      flag: '🇹🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TR',
      name: 'Turkey',
      dialCode: '90',
      flag: '🇹🇷',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TM',
      name: 'Turkmenistan',
      dialCode: '993',
      flag: '🇹🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TC',
      name: 'Turks & Caicos Islands',
      dialCode: '1649',
      flag: '🇹🇨',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'TV',
      name: 'Tuvalu',
      dialCode: '688',
      flag: '🇹🇻',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VI',
      name: 'U.S. Virgin Islands',
      dialCode: '1340',
      flag: '🇻🇮',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'UG',
      name: 'Uganda',
      dialCode: '256',
      flag: '🇺🇬',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'UA',
      name: 'Ukraine',
      dialCode: '380',
      flag: '🇺🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'AE',
      name: 'United Arab Emirates',
      dialCode: '971',
      flag: '🇦🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'GB',
      name: 'United Kingdom',
      dialCode: '44',
      flag: '🇬🇧',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'US',
      name: 'United States',
      dialCode: '1',
      flag: '🇺🇸',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'UY',
      name: 'Uruguay',
      dialCode: '598',
      flag: '🇺🇾',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'UZ',
      name: 'Uzbekistan',
      dialCode: '998',
      flag: '🇺🇿',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VU',
      name: 'Vanuatu',
      dialCode: '678',
      flag: '🇻🇺',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VA',
      name: 'Vatican City',
      dialCode: '3906',
      flag: '🇻🇦',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VE',
      name: 'Venezuela',
      dialCode: '58',
      flag: '🇻🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'VN',
      name: 'Vietnam',
      dialCode: '84',
      flag: '🇻🇳',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'WF',
      name: 'Wallis & Futuna',
      dialCode: '681',
      flag: '🇼🇫',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'EH',
      name: 'Western Sahara',
      dialCode: '212',
      flag: '🇪🇭',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'YE',
      name: 'Yemen',
      dialCode: '967',
      flag: '🇾🇪',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ZM',
      name: 'Zambia',
      dialCode: '260',
      flag: '🇿🇲',
      nationalLengths: [6, 15],
    ),
    PhoneCountry(
      code: 'ZW',
      name: 'Zimbabwe',
      dialCode: '263',
      flag: '🇿🇼',
      nationalLengths: [6, 15],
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
    final lengths = country.nationalLengths;
    final len = national.length;
    if (lengths.length == 1) return len == lengths.first;
    // Two values mean a range: min and max national number length.
    return len >= lengths.first && len <= lengths.last;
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

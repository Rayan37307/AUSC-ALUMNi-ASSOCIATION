import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../utils/phone.dart';

/// Phone number box with two parts: a country code picker on the left and the
/// national number on the right. Use it inside a [Form] so the number is
/// validated when the form is submitted.
class PhoneInputField extends StatelessWidget {
  final PhoneCountry country;
  final ValueChanged<PhoneCountry> onCountryChanged;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final String label;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;

  const PhoneInputField({
    super.key,
    required this.country,
    required this.onCountryChanged,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.label = 'Mobile number',
    this.validator,
    this.textInputAction = TextInputAction.next,
  });

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await showPhoneCountryPicker(context, country);
    if (picked != null && picked.code != country.code) {
      onCountryChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: 'Select country',
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _pickCountry(context),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(country.flag, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    '+${country.dialCode}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: textTheme.bodySmall?.color,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.phone,
            textInputAction: textInputAction,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+\- ]')),
              LengthLimitingTextInputFormatter(17),
            ],
            onChanged: onChanged,
            onFieldSubmitted: (_) => onSubmitted?.call(),
            validator:
                validator ??
                (value) => Phone.validateNational(country, value),
            decoration: InputDecoration(
              labelText: label,
              hintText: Phone.hintFor(country),
              prefixIcon: const Icon(Icons.phone_iphone_rounded),
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens the country list in a bottom sheet and returns the picked country.
Future<PhoneCountry?> showPhoneCountryPicker(
  BuildContext context,
  PhoneCountry selected,
) {
  return showModalBottomSheet<PhoneCountry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _CountryPickerSheet(selected: selected),
  );
}

class _CountryPickerSheet extends StatefulWidget {
  final PhoneCountry selected;

  const _CountryPickerSheet({required this.selected});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  List<PhoneCountry> get _results {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return Phone.countries;
    final digits = query.replaceAll(RegExp(r'\D'), '');
    return Phone.countries.where((country) {
      return country.name.toLowerCase().contains(query) ||
          country.code.toLowerCase() == query ||
          (digits.isNotEmpty && country.dialCode.contains(digits));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SizedBox(
          height: maxHeight,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Text(
                      'Select country',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Search country or code',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Text(
                          'No country found',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final country = results[index];
                          final isSelected = country.code == widget.selected.code;
                          return ListTile(
                            leading: Text(
                              country.flag,
                              style: const TextStyle(fontSize: 22),
                            ),
                            title: Text(country.name),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '+${country.dialCode}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                            onTap: () => Navigator.pop(context, country),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

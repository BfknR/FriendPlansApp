import 'package:flutter/material.dart';

const _plum = Color(0xFF431A36);
const _mutedPlum = Color(0xFF7A5570);
const _coral = Color(0xFFFF8A70);
const _yellow = Color(0xFFFFC94D);
const _peach = Color(0xFFFFE6DB);
const _line = Color(0xFFF8E6DF);

/// For the initials of groups and people, chosen by id. The dark text can be read on all of them.
const groupColors = [_yellow, _coral, Color(0xFFA9DBC9), Color(0xFFE3B7EA)];

const _titleFont = 'Fredoka';
const _textFont = 'Nunito';

const _colors = ColorScheme.light(
  // Buttons.
  primary: _plum,
  onPrimary: Colors.white,
  // Free hours.
  secondary: _coral,
  onSecondary: _plum,
  // Highlights, such as the "My week" card.
  tertiary: _yellow,
  onTertiary: _plum,
  // The background, and the text on it.
  surface: _peach,
  onSurface: _plum,
  onSurfaceVariant: _mutedPlum,
  // Cards and dialogs.
  surfaceContainerLowest: Colors.white,
  outlineVariant: _line,
);

/// The look of the whole app. Screens read it with Theme.of(context).
final warmTheme = ThemeData(
  colorScheme: _colors,
  fontFamily: _textFont,
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    // Keeps the bar the same colour when the content scrolls under it.
    scrolledUnderElevation: 0,
    titleTextStyle: TextStyle(
      fontFamily: _titleFont,
      fontWeight: FontWeight.w600,
      fontSize: 26,
      color: _plum,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, 56),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: _titleFont,
        fontWeight: FontWeight.w600,
        fontSize: 19,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      textStyle: const TextStyle(
        fontFamily: _textFont,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    ),
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: Colors.white,
    titleTextStyle: TextStyle(
      fontFamily: _titleFont,
      fontWeight: FontWeight.w600,
      fontSize: 22,
      color: _plum,
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: _plum,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(18)),
    ),
  ),
);

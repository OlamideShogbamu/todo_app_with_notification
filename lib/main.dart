import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as timezone;
import 'models/todo.dart';
import 'screens/todo_home_page.dart';
import 'services/notification_service.dart';
import 'services/todo_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();
  timezone.setLocalLocation(timezone.getLocation('UTC'));

  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());
  await Hive.openBox<Todo>('todos');

  await NotificationService().initialize();
  TodoService().initialize();
  // Optional: Set system UI overlay style for a clean look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // Make status bar transparent
      statusBarIconBrightness:
          Brightness.dark, // Dark icons for light status bar
      systemNavigationBarColor: Colors.white, // Navigation bar color
      systemNavigationBarIconBrightness:
          Brightness.dark, // Dark icons for nav bar
    ),
  );
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Define your new color scheme
    final ColorScheme myColorScheme = const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF6B4EE6),
      onPrimary: Colors.white,
      secondary: Color(0xFFFF6F91),
      onSecondary: Colors.white,
      error: Color(0xFFB00020),
      onError: Colors.white, // Dark gray for text on background
      surface: Colors.white, // Card and dialog background
      onSurface: Color(0xFF2D3748), // Dark gray for text on surface
    );

    // Define your text theme using a friendly font
    final TextTheme myTextTheme = TextTheme(
      displayLarge: GoogleFonts.poppins(
        fontSize: 96,
        fontWeight: FontWeight.w300,
        letterSpacing: -1.5,
      ),
      displayMedium: GoogleFonts.poppins(
        fontSize: 60,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.5,
      ),
      displaySmall: GoogleFonts.poppins(
        fontSize: 48,
        fontWeight: FontWeight.w400,
      ),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.25,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ), // Used for App Bar title
      titleMedium: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
      ),
      bodySmall: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
      ),
      labelLarge: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.25,
      ),
      labelMedium: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.5,
      ),
      labelSmall: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.5,
      ),
    );

    return MaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: myColorScheme,
        textTheme: myTextTheme,
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
        scaffoldBackgroundColor: myColorScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: myColorScheme.surface,
          foregroundColor: myColorScheme.onSurface,
          elevation: 0, // No shadow for a flat look
          centerTitle: false,
          titleTextStyle: myTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          iconTheme: IconThemeData(color: myColorScheme.onSurface),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: myColorScheme.secondary, // Accent color for FAB
          foregroundColor: myColorScheme.onSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ), // Slightly rounded FAB
        ),
        cardTheme: CardThemeData(
          color: myColorScheme.surface,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: myColorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return myColorScheme.primary; // Primary color when checked
            }
            return myColorScheme.onSurface.withValues(
              alpha: 0.6,
            ); // Default border color
          }),
          checkColor: WidgetStateProperty.all(
            myColorScheme.onPrimary,
          ), // White checkmark
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
      ),
      home: TodoHomePage(),
    );
  }
}

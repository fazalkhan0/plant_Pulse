import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().refreshWeather();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _bg(bool isDark) =>
      isDark ? const Color(0xFF0A0E0A) : ThemeProvider.lightBackground;
  Color _text(bool isDark) =>
      isDark ? const Color(0xFFEAF3E8) : ThemeProvider.lightText;
  Color _muted(bool isDark) => isDark
      ? Colors.white.withValues(alpha: 0.55)
      : ThemeProvider.lightTextMuted;
  Color _surface(bool isDark) =>
      isDark ? const Color(0xFF121A12) : const Color(0xFFFCFEF8);

  IconData _weatherIcon(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny_rounded;
      case 'clouds':
        return Icons.cloud_rounded;
      case 'rain':
      case 'drizzle':
        return Icons.grain_rounded;
      case 'thunderstorm':
        return Icons.flash_on_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'mist':
      case 'fog':
      case 'haze':
        return Icons.blur_on_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final weatherProv = context.watch<WeatherProvider>();
    final weather = weatherProv.currentWeather;

    return Scaffold(
      backgroundColor: _bg(isDark),
      body: Stack(
        children: [
          // Gradient background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? const [Color(0xFF0B1F14), Color(0xFF0A0E0A)]
                      : const [Color(0xFFECF7F0), Color(0xFFF3F7EE)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.18 : 0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: _text(isDark),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Weather',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF145F22),
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      // Refresh button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () =>
                              context.read<WeatherProvider>().refreshWeather(),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.18 : 0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.refresh_rounded,
                              color: _text(isDark),
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: weatherProv.isLoading
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: const Color(0xFF145F22),
                                strokeWidth: 2.5,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Fetching weather...',
                                style: GoogleFonts.poppins(
                                  color: _muted(isDark),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : weather == null
                          ? _buildErrorState(isDark, weatherProv)
                          : _buildWeatherContent(isDark, weather),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark, WeatherProvider weatherProv) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 72,
              color: _muted(isDark),
            ),
            const SizedBox(height: 20),
            Text(
              'Weather Unavailable',
              style: GoogleFonts.poppins(
                color: _text(isDark),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weatherProv.error ?? 'Unable to fetch weather data.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: _muted(isDark),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<WeatherProvider>().refreshWeather(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('Retry', style: GoogleFonts.poppins()),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF145F22),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherContent(bool isDark, dynamic weather) {
    final temp = weather.temp.toStringAsFixed(0);
    final feels = (weather.temp - 2).toStringAsFixed(0);
    final humidity = '${weather.humidity}%';
    final wind = '${weather.windSpeed.toStringAsFixed(1)} m/s';

    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero weather card
            Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1B452A), const Color(0xFF0F2916)]
                      : [const Color(0xFF2CB85E), const Color(0xFF145F22)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF145F22)
                        .withValues(alpha: isDark ? 0.35 : 0.25),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Icon(
                      _weatherIcon(weather.main),
                      color: Colors.white.withValues(alpha: 0.12),
                      size: 200,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                weather.locationName,
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$temp°',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 84,
                                      height: 1.0,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    weather.main,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _weatherIcon(weather.main),
                                color: Colors.white,
                                size: 54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          weather.description[0].toUpperCase() +
                              weather.description.substring(1),
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.water_drop_rounded,
                    label: 'Humidity',
                    value: humidity,
                    iconColor: const Color(0xFF2196F3),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard(
                    icon: Icons.air_rounded,
                    label: 'Wind',
                    value: wind,
                    iconColor: const Color(0xFF00BCD4),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statCard(
                    icon: Icons.thermostat_rounded,
                    label: 'Feels Like',
                    value: '$feels°C',
                    iconColor: const Color(0xFFFF7043),
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Disease risk advisory card
            _buildDiseaseAdvisory(isDark, weather),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: _text(isDark),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: _muted(isDark),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseAdvisory(bool isDark, dynamic weather) {
    final humidity = weather.humidity as int;
    final temp = weather.temp as double;

    String advisory;
    Color advisoryColor;
    IconData advisoryIcon;

    if (humidity > 80 && temp > 25) {
      advisory =
          'High humidity and warm temperatures detected. Elevated risk of fungal diseases such as Blast and Brown Spot. Inspect crops early.';
      advisoryColor = const Color(0xFFE53935);
      advisoryIcon = Icons.warning_amber_rounded;
    } else if (humidity > 65) {
      advisory =
          'Moderate humidity levels detected. Monitor crops for early signs of disease. Apply preventive fungicide if needed.';
      advisoryColor = const Color(0xFFE8A51D);
      advisoryIcon = Icons.info_outline_rounded;
    } else {
      advisory =
          'Current weather conditions are favourable for crops. Continue regular monitoring and maintain irrigation.';
      advisoryColor = const Color(0xFF4CAF50);
      advisoryIcon = Icons.check_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: advisoryColor.withValues(alpha: isDark ? 0.10 : 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: advisoryColor.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(advisoryIcon, color: advisoryColor, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Field Advisory',
                  style: GoogleFonts.poppins(
                    color: advisoryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  advisory,
                  style: GoogleFonts.poppins(
                    color: _text(isDark),
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

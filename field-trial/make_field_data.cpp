// Generates the group's original field-station file for the FieldDrop field trial.
//
// It simulates one week of readings from a small prairie weather and soil
// station ("LETH-FS01") sampled every 15 minutes (672 rows). Each row holds:
//   timestamp, air temperature (C), relative humidity (%), wind speed (m/s),
//   soil moisture (% volumetric), battery voltage (V)
// Values follow a daily temperature cycle with small pseudo-random noise.
// A fixed seed makes the file identical every time it is generated.
//
// Build and run (from the project root):
//   g++ -std=c++17 -O2 -o field-trial/make-field-data field-trial/make_field_data.cpp
//   ./field-trial/make-field-data field-trial/station_readings.csv

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>

namespace {

// Small deterministic generator (xorshift32) so output never depends on the platform.
std::uint32_t state = 3780u;
double noise() {  // uniform in [-1, 1]
    state ^= state << 13;
    state ^= state >> 17;
    state ^= state << 5;
    return (state / 4294967295.0) * 2.0 - 1.0;
}

} // namespace

int main(int argc, char* argv[]) {
    if (argc != 2) {
        std::cerr << "Usage: " << argv[0] << " OUTPUT_CSV\n";
        return 2;
    }
    std::ofstream out(argv[1], std::ios::binary);
    if (!out) {
        std::cerr << "cannot open " << argv[1] << "\n";
        return 1;
    }

    const double pi = 3.14159265358979323846;
    out << "# FieldDrop field trial - simulated station LETH-FS01, 15-minute samples\n";
    out << "timestamp_utc,air_temp_c,rel_humidity_pct,wind_speed_mps,"
           "soil_moisture_pct,battery_v\n";

    double soil = 31.0;
    double battery = 12.9;
    char line[160];
    for (int i = 0; i < 7 * 96; ++i) {
        const int day = i / 96;
        const int minutes = (i % 96) * 15;
        const double hourOfDay = minutes / 60.0;

        // Daily cycle: coolest near 05:00, warmest near 15:00.
        const double cycle = std::sin((hourOfDay - 9.0) / 24.0 * 2.0 * pi);
        const double temp = 8.0 + 9.0 * cycle + 0.8 * noise() - 0.4 * day;
        const double humidity = 62.0 - 22.0 * cycle + 3.0 * noise();
        const double wind = 4.5 + 2.5 * std::fabs(cycle) + 1.5 * noise();
        soil += -0.01 + 0.02 * noise();  // slow drying
        // Solar charging by day, small drain at night.
        battery += (cycle > 0 ? 0.004 : -0.003) + 0.002 * noise();

        std::snprintf(line, sizeof(line),
                      "2026-11-%02dT%02d:%02d:00Z,%.2f,%.1f,%.2f,%.2f,%.3f\n",
                      2 + day, minutes / 60, minutes % 60, temp, humidity,
                      wind, soil, battery);
        out << line;
    }
    if (!out) {
        std::cerr << "error writing " << argv[1] << "\n";
        return 1;
    }
    return 0;
}

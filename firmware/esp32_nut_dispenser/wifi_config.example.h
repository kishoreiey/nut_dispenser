#pragma once
// Copy this file to `wifi_config.h` and enter your home 2.4 GHz Wi-Fi credentials.
// `wifi_config.h` is listed in .gitignore so your password is NEVER pushed to GitHub.

#define WIFI_SSID     "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"

// mDNS hostname -> open http://nutdispenser.local in your browser
#define MDNS_HOSTNAME "nutdispenser"

// POSIX timezone string (default: US Pacific Time with automatic DST)
// Examples:
//   US Pacific:  "PST8PDT,M3.2.0,M11.1.0"
//   US Mountain: "MST7MDT,M3.2.0,M11.1.0"
//   US Central:  "CST6CDT,M3.2.0,M11.1.0"
//   US Eastern:  "EST5EDT,M3.2.0,M11.1.0"
#define TZ_INFO       "PST8PDT,M3.2.0,M11.1.0"

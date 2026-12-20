/*
 * ============================================================================
 * Inverted Nescafé 7 oz Jar — Smart Anti-Jam Nut Dispenser (ESP32 + SG90 360°)
 * ============================================================================
 * Features:
 *   - Web UI at http://nutdispenser.local (mDNS — no IP address needed!)
 *   - Dispense 1x / 2x, Nudge Forward/Backward, Live 360° calibration
 *   - Daily Auto-Dispense Schedule synced via Wi-Fi NTP (saved in ESP32 NVS)
 *   - Physical push-button (GPIO 19) + Serial commands (115200 baud)
 *
 * Setup:
 *   1. Edit `wifi_config.h` with your 2.4 GHz Wi-Fi SSID & password.
 *   2. Flash to ESP32 (PlatformIO or Arduino IDE with `ESP32Servo`).
 *   3. Open http://nutdispenser.local on your phone and Add to Home Screen!
 * ============================================================================
 */

#include <Arduino.h>
#include <WiFi.h>
#include <ESPmDNS.h>
#include <WebServer.h>
#include <Preferences.h>
#include <time.h>
#include <ESP32Servo.h>
#include "wifi_config.h"
#include "web_ui.h"

// --- PINS ---
constexpr int SERVO_PIN  = 18;
constexpr int BUTTON_PIN = 19;

// --- SG90 360° TUNING (Saved in NVS Preferences) ---
int stopUs       = 1500;  // Deadband stop pulse (us)
int fwdUs        = 1800;  // Smooth continuous forward speed (stronger torque)
int revUs        = 1200;  // Smooth continuous reverse speed
int spin360Ms    = 1500;  // 1 full uninterrupted 360° turn (tune live on Web UI!)

// --- DAILY SCHEDULE (Saved in NVS Preferences) ---
bool schedEnabled   = false;
int  schedHour      = 21;   // Default: 9:00 PM
int  schedMin       = 0;
int  lastDispDay    = -1;   // tm_yday guard so it fires once per day
String lastDispText = "Not yet dispensed";

Servo drumServo;
WebServer server(80);
Preferences prefs;
bool wifiConnected = false;

// ============================================================================
// SERVO CONTROL (SG90 360° Continuous Rotation)
// ============================================================================
void stopServo() {
  if (drumServo.attached()) {
    drumServo.writeMicroseconds(stopUs); // Send clean 1500 us neutral stop pulse
    delay(300);                          // Hold 15+ PWM frames so digital SG90 latches STOP
    drumServo.detach();
  }
  // Clamp signal pin solidly LOW (0V) so floating noise can never trigger a spin!
  pinMode(SERVO_PIN, OUTPUT);
  digitalWrite(SERVO_PIN, LOW);
}

void spinFor(int pulseUs, int durationMs) {
  if (!drumServo.attached()) {
    drumServo.attach(SERVO_PIN, 500, 2500);
    delay(40);
  }
  drumServo.writeMicroseconds(pulseUs);
  delay(durationMs);
  drumServo.writeMicroseconds(stopUs);
  delay(100);
}

String getTimeString() {
  struct tm ti;
  if (!getLocalTime(&ti, 50)) return "Time not synced";
  char buf[32];
  strftime(buf, sizeof(buf), "%I:%M:%S %p (%a)", &ti);
  return String(buf);
}

void dispenseBatch(int count = 1, const char* source = "Manual") {
  count = constrain(count, 1, 5);
  Serial.printf("[DISPENSE] %s: %dx continuous 360° turn (spin360Ms=%d ms)\n", source, count, spin360Ms);

  // Single smooth, uninterrupted full rotation(s) — no mid-turn stop/restart!
  spinFor(fwdUs, spin360Ms * count);
  stopServo();

  lastDispText = String(source) + " (" + String(count) + "x) at " + getTimeString();
  Serial.println("[DISPENSE] Done! Servo stopped & detached.");
}

void unjamWiggle() {
  Serial.println("[UNJAM] Running quick reverse-forward shake...");
  for (int i = 0; i < 2; i++) {
    spinFor(revUs, 160);
    delay(60);
    spinFor(fwdUs, 160);
    delay(60);
  }
  stopServo();
}

// ============================================================================
// PERSISTENT SETTINGS (NVS)
// ============================================================================
void loadSettings() {
  prefs.begin("nutdisp", true);
  spin360Ms    = prefs.getInt("spinMs", 1500);
  schedEnabled = prefs.getBool("schedEn", false);
  schedHour    = prefs.getInt("schedH", 21);
  schedMin     = prefs.getInt("schedM", 0);
  prefs.end();
}

void saveSettings() {
  prefs.begin("nutdisp", false);
  prefs.putInt("spinMs", spin360Ms);
  prefs.putBool("schedEn", schedEnabled);
  prefs.putInt("schedH", schedHour);
  prefs.putInt("schedM", schedMin);
  prefs.end();
}

// ============================================================================
// WEB UI (HTML served from web_ui.h at http://nutdispenser.local)
// ============================================================================
void setupWebServer() {
  server.on("/", HTTP_GET, []() {
    server.send_P(200, "text/html", INDEX_HTML);
  });

  server.on("/api/status", HTTP_GET, []() {
    String json = "{";
    json += "\"time\":\"" + getTimeString() + "\",";
    json += "\"last\":\"" + lastDispText + "\",";
    json += "\"spinMs\":" + String(spin360Ms) + ",";
    json += "\"schedEn\":" + String(schedEnabled ? "true" : "false") + ",";
    json += "\"schedH\":" + String(schedHour) + ",";
    json += "\"schedM\":" + String(schedMin);
    json += "}";
    server.send(200, "application/json", json);
  });

  server.on("/api/dispense", HTTP_POST, []() {
    int n = server.hasArg("n") ? server.arg("n").toInt() : 1;
    server.send(200, "text/plain", "Dispensed " + String(constrain(n, 1, 5)) + "x batch!");
    dispenseBatch(n, "Web");
  });

  server.on("/api/nudge", HTTP_POST, []() {
    String dir = server.hasArg("dir") ? server.arg("dir") : "f";
    if (dir == "b") {
      spinFor(revUs, 120);
      stopServo();
      server.send(200, "text/plain", "Nudged backward 120 ms");
    } else if (dir == "u") {
      server.send(200, "text/plain", "Unjam wiggle complete!");
      unjamWiggle();
    } else {
      spinFor(fwdUs, 120);
      stopServo();
      server.send(200, "text/plain", "Nudged forward 120 ms");
    }
  });

  server.on("/api/config", HTTP_POST, []() {
    if (server.hasArg("en")) schedEnabled = (server.arg("en").toInt() == 1);
    if (server.hasArg("h"))  schedHour    = constrain(server.arg("h").toInt(), 0, 23);
    if (server.hasArg("m"))  schedMin     = constrain(server.arg("m").toInt(), 0, 59);
    if (server.hasArg("ms")) spin360Ms    = constrain(server.arg("ms").toInt(), 200, 5000);
    saveSettings();
    server.send(200, "text/plain", "Saved! (Schedule " + String(schedEnabled ? "ON" : "OFF") + ")");
  });

  server.begin();
}

void setupWiFiAndMDNS() {
  if (String(WIFI_SSID) == "YOUR_WIFI_SSID") {
    Serial.println("[WIFI] Set WIFI_SSID & WIFI_PASSWORD in wifi_config.h to enable http://nutdispenser.local");
    return;
  }

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.printf("[WIFI] Connecting to %s", WIFI_SSID);

  unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < 15000) {
    delay(300);
    Serial.print(".");
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    wifiConnected = true;
    Serial.printf("[WIFI] Connected! IP: %s\n", WiFi.localIP().toString().c_str());

    if (MDNS.begin(MDNS_HOSTNAME)) {
      MDNS.addService("http", "tcp", 80);
      Serial.printf("[MDNS] Open http://%s.local in your browser!\n", MDNS_HOSTNAME);
    }

    configTzTime(TZ_INFO, "pool.ntp.org", "time.nist.gov");
    setupWebServer();
  } else {
    Serial.println("[WIFI] Connection timed out. Push-button & Serial still work.");
  }
}

void printHelp() {
  Serial.println("\n=== Nescafe Nut Dispenser (SG90 360° + Web UI) ===");
  Serial.printf("spin360Ms=%d ms | Schedule: %s (%02d:%02d)\n",
                spin360Ms, schedEnabled ? "ON" : "OFF", schedHour, schedMin);
  Serial.println("Serial commands: d (dispense), f (fwd nudge), b (rev nudge), t <ms>, x (stop)");
}

void setup() {
  Serial.begin(115200);
  delay(300);
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  stopServo();
  loadSettings();
  setupWiFiAndMDNS();
  printHelp();
}

void loop() {
  if (wifiConnected) {
    server.handleClient();

    // Check daily wall-clock schedule
    if (schedEnabled) {
      struct tm ti;
      if (getLocalTime(&ti, 10)) {
        if (ti.tm_hour == schedHour && ti.tm_min == schedMin && ti.tm_yday != lastDispDay) {
          lastDispDay = ti.tm_yday;
          dispenseBatch(1, "Daily Schedule");
        }
      }
    }
  }

  // Serial commands
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();
    if (cmd.equalsIgnoreCase("d")) {
      dispenseBatch(1, "Serial");
    } else if (cmd.equalsIgnoreCase("f")) {
      spinFor(fwdUs, 120);
      stopServo();
      Serial.println("[NUDGE] Forward 120 ms");
    } else if (cmd.equalsIgnoreCase("b")) {
      spinFor(revUs, 120);
      stopServo();
      Serial.println("[NUDGE] Backward 120 ms");
    } else if (cmd.equalsIgnoreCase("x")) {
      stopServo();
      Serial.println("[STOP] Servo stopped & detached.");
    } else if ((cmd.startsWith("t ") || cmd.startsWith("T ")) && cmd.length() > 2) {
      int newMs = cmd.substring(2).toInt();
      if (newMs >= 200 && newMs <= 5000) {
        spin360Ms = newMs;
        saveSettings();
        Serial.printf("[CAL] Saved spin360Ms = %d ms\n", spin360Ms);
      }
    } else if (cmd.length() > 0) {
      printHelp();
    }
  }

  // Physical push-button (GPIO 19 -> GND)
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(40);
    if (digitalRead(BUTTON_PIN) == LOW) {
      dispenseBatch(1, "Button");
      while (digitalRead(BUTTON_PIN) == LOW) delay(20);
    }
  }

  delay(10);
}

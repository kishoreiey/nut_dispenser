/*
 * ============================================================================
 * Inverted Nescafé 7 oz Jar — Smart Anti-Jam Nut Dispenser (ESP32 + SG90 360°)
 * ============================================================================
 * Features:
 *   - Web UI at http://nutdispenser.local (mDNS — no IP address needed!)
 *   - Deferred servo execution in loop() (never overlaps Wi-Fi TX + motor spike)
 *   - Wi-Fi auto-reconnect watchdog (recovers automatically after router reboots)
 *   - Bulletproof SG90 360° stop: 300ms neutral pulse + detach + GPIO LOW clamp
 *   - Daily Auto-Dispense Schedule synced via Wi-Fi NTP (saved in ESP32 NVS)
 *   - Physical push-button (GPIO 19) + Serial diagnostic commands (115200 baud)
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
int stopUs       = 1500;  // Neutral stop pulse (tune with Serial 'z <us>' if needed)
int fwdUs        = 1760;  // Smooth continuous forward speed (moderate current draw)
int revUs        = 1240;  // Smooth continuous reverse speed
int spin360Ms    = 1500;  // 1 full uninterrupted 360° turn (tune live on Web UI!)

// --- DAILY SCHEDULE (Saved in NVS Preferences) ---
bool schedEnabled   = false;
int  schedHour      = 21;   // Default: 9:00 PM
int  schedMin       = 0;
int  lastDispDay    = -1;   // tm_yday guard so it fires once per day
String lastDispText = "Not yet dispensed";

// --- DEFERRED EXECUTION STATE (Decoupled from HTTP handler) ---
volatile bool servoBusy       = false;
int           pendingDispense = 0;
String        pendingSource   = "";
char          pendingNudge    = 0;  // 'f', 'b', 'u', or 0
unsigned long actionReadyAtMs = 0;
unsigned long lastWifiCheckMs = 0;

Servo drumServo;
WebServer server(80);
Preferences prefs;
bool wifiEnabled   = false;
bool serverStarted = false;

// ============================================================================
// SERVO CONTROL (SG90 360° Continuous Rotation)
// ============================================================================
void stopServo() {
  if (drumServo.attached()) {
    drumServo.writeMicroseconds(stopUs); // Clean neutral stop pulse
    delay(300);                          // 15+ PWM frames so digital SG90 latches STOP
    drumServo.detach();
  }
  // Clamp signal wire solidly LOW (0V) so floating noise can never trigger a spin
  pinMode(SERVO_PIN, OUTPUT);
  digitalWrite(SERVO_PIN, LOW);
  Serial.printf("[%lu ms] [SERVO] Stopped (stopUs=%d, GPIO %d clamped LOW)\n",
                millis(), stopUs, SERVO_PIN);
}

void spinFor(int pulseUs, int durationMs) {
  if (!drumServo.attached()) {
    drumServo.attach(SERVO_PIN, 500, 2500);
    delay(40);
  }
  Serial.printf("[%lu ms] [SERVO] Spin pulse=%d us for %d ms\n", millis(), pulseUs, durationMs);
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
  if (servoBusy) return;
  servoBusy = true;
  count = constrain(count, 1, 5);
  Serial.printf("[%lu ms] [DISPENSE] %s: %dx continuous 360° turn (spin360Ms=%d ms)\n",
                millis(), source, count, spin360Ms);

  // Single smooth, uninterrupted full rotation(s)
  spinFor(fwdUs, spin360Ms * count);
  stopServo();

  lastDispText = String(source) + " (" + String(count) + "x) at " + getTimeString();
  servoBusy = false;
  Serial.printf("[%lu ms] [DISPENSE] Complete.\n", millis());
}

void unjamWiggle() {
  if (servoBusy) return;
  servoBusy = true;
  Serial.printf("[%lu ms] [UNJAM] Running quick reverse-forward shake...\n", millis());
  for (int i = 0; i < 2; i++) {
    spinFor(revUs, 160);
    delay(60);
    spinFor(fwdUs, 160);
    delay(60);
  }
  stopServo();
  servoBusy = false;
}

// ============================================================================
// PERSISTENT SETTINGS (NVS)
// ============================================================================
void loadSettings() {
  prefs.begin("nutdisp", true);
  spin360Ms    = prefs.getInt("spinMs", 1500);
  stopUs       = prefs.getInt("stopUs", 1500);
  schedEnabled = prefs.getBool("schedEn", false);
  schedHour    = prefs.getInt("schedH", 21);
  schedMin     = prefs.getInt("schedM", 0);
  prefs.end();
}

void saveSettings() {
  prefs.begin("nutdisp", false);
  prefs.putInt("spinMs", spin360Ms);
  prefs.putInt("stopUs", stopUs);
  prefs.putBool("schedEn", schedEnabled);
  prefs.putInt("schedH", schedHour);
  prefs.putInt("schedM", schedMin);
  prefs.end();
}

// ============================================================================
// WEB UI (HTML served from web_ui.h at http://nutdispenser.local)
// ============================================================================
void setupWebServer() {
  if (serverStarted) return;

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

  // Deferred execution: send HTTP 200 FIRST, run servo in loop() 150 ms later!
  server.on("/api/dispense", HTTP_POST, []() {
    if (servoBusy || pendingDispense > 0) {
      server.send(409, "text/plain", "Busy — please wait for current spin to finish.");
      return;
    }
    int n = server.hasArg("n") ? constrain(server.arg("n").toInt(), 1, 5) : 1;
    pendingDispense = n;
    pendingSource   = "Web";
    actionReadyAtMs = millis() + 150;
    server.send(200, "text/plain", "Dispensing " + String(n) + "x batch...");
  });

  server.on("/api/nudge", HTTP_POST, []() {
    if (servoBusy || pendingNudge != 0) {
      server.send(409, "text/plain", "Busy — please wait.");
      return;
    }
    String dir = server.hasArg("dir") ? server.arg("dir") : "f";
    actionReadyAtMs = millis() + 120;
    if (dir == "b") {
      pendingNudge = 'b';
      server.send(200, "text/plain", "Nudging backward 120 ms...");
    } else if (dir == "u") {
      pendingNudge = 'u';
      server.send(200, "text/plain", "Running unjam shake...");
    } else {
      pendingNudge = 'f';
      server.send(200, "text/plain", "Nudging forward 120 ms...");
    }
  });

  server.on("/api/config", HTTP_POST, []() {
    if (server.hasArg("en")) schedEnabled = (server.arg("en").toInt() == 1);
    if (server.hasArg("h"))  schedHour    = constrain(server.arg("h").toInt(), 0, 23);
    if (server.hasArg("m"))  schedMin     = constrain(server.arg("m").toInt(), 0, 59);
    if (server.hasArg("ms")) spin360Ms    = constrain(server.arg("ms").toInt(), 200, 5000);
    saveSettings();
    server.send(200, "text/plain", "Saved! (spin=" + String(spin360Ms) + " ms, schedule " + String(schedEnabled ? "ON" : "OFF") + ")");
  });

  server.begin();
  serverStarted = true;
}

void startNetworkServices() {
  if (MDNS.begin(MDNS_HOSTNAME)) {
    MDNS.addService("http", "tcp", 80);
    Serial.printf("[MDNS] Open http://%s.local in your browser!\n", MDNS_HOSTNAME);
  }
  configTzTime(TZ_INFO, "pool.ntp.org", "time.nist.gov");
  setupWebServer();
}

void setupWiFiAndMDNS() {
  if (String(WIFI_SSID) == "YOUR_WIFI_SSID") {
    Serial.println("[WIFI] Set WIFI_SSID & WIFI_PASSWORD in wifi_config.h to enable http://nutdispenser.local");
    return;
  }

  wifiEnabled = true;
  WiFi.mode(WIFI_STA);
  WiFi.persistent(false);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.printf("[WIFI] Connecting to %s", WIFI_SSID);

  unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < 15000) {
    delay(300);
    Serial.print(".");
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("[WIFI] Connected! IP: %s\n", WiFi.localIP().toString().c_str());
    startNetworkServices();
  } else {
    Serial.println("[WIFI] Initial connect timed out. Will auto-retry every 30s.");
  }
}

void printHelp() {
  Serial.println("\n=== Nescafe Nut Dispenser (SG90 360° + Web UI) ===");
  Serial.printf("spin360Ms=%d ms | stopUs=%d us | Schedule: %s (%02d:%02d)\n",
                spin360Ms, stopUs, schedEnabled ? "ON" : "OFF", schedHour, schedMin);
  Serial.println("Serial commands: d (dispense), f (fwd), b (rev), u (unjam), t <ms>, z <stopUs>, x (stop)");
}

void setup() {
  Serial.begin(115200);
  delay(300);
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  stopServo(); // Clamp GPIO 18 LOW immediately on boot
  loadSettings();
  setupWiFiAndMDNS();
  printHelp();
}

void loop() {
  // 1. Handle Wi-Fi web server & 30s auto-reconnect watchdog
  if (wifiEnabled) {
    if (WiFi.status() == WL_CONNECTED) {
      if (!serverStarted) {
        Serial.printf("[WIFI] Reconnected! IP: %s\n", WiFi.localIP().toString().c_str());
        startNetworkServices();
      }
      server.handleClient();

      // Check daily wall-clock schedule
      if (schedEnabled && !servoBusy) {
        struct tm ti;
        if (getLocalTime(&ti, 10)) {
          if (ti.tm_hour == schedHour && ti.tm_min == schedMin && ti.tm_yday != lastDispDay) {
            lastDispDay = ti.tm_yday;
            dispenseBatch(1, "Daily Schedule");
          }
        }
      }
    } else if (millis() - lastWifiCheckMs > 30000) {
      lastWifiCheckMs = millis();
      Serial.println("[WIFI] Disconnected — attempting reconnect...");
      WiFi.reconnect();
    }
  }

  // 2. Execute deferred web servo commands AFTER HTTP response finished
  if (!servoBusy && millis() >= actionReadyAtMs) {
    if (pendingDispense > 0) {
      int n = pendingDispense;
      pendingDispense = 0;
      dispenseBatch(n, pendingSource.c_str());
    } else if (pendingNudge != 0) {
      char dir = pendingNudge;
      pendingNudge = 0;
      if (dir == 'b') {
        servoBusy = true;
        spinFor(revUs, 120);
        stopServo();
        servoBusy = false;
      } else if (dir == 'f') {
        servoBusy = true;
        spinFor(fwdUs, 120);
        stopServo();
        servoBusy = false;
      } else if (dir == 'u') {
        unjamWiggle();
      }
    }
  }

  // 3. Serial diagnostic commands
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();
    if (cmd.equalsIgnoreCase("d")) {
      dispenseBatch(1, "Serial");
    } else if (cmd.equalsIgnoreCase("f")) {
      spinFor(fwdUs, 120);
      stopServo();
    } else if (cmd.equalsIgnoreCase("b")) {
      spinFor(revUs, 120);
      stopServo();
    } else if (cmd.equalsIgnoreCase("u")) {
      unjamWiggle();
    } else if (cmd.equalsIgnoreCase("x")) {
      stopServo();
    } else if ((cmd.startsWith("t ") || cmd.startsWith("T ")) && cmd.length() > 2) {
      int newMs = cmd.substring(2).toInt();
      if (newMs >= 200 && newMs <= 5000) {
        spin360Ms = newMs;
        saveSettings();
        Serial.printf("[CAL] Saved spin360Ms = %d ms\n", spin360Ms);
      }
    } else if ((cmd.startsWith("z ") || cmd.startsWith("Z ")) && cmd.length() > 2) {
      int newStop = cmd.substring(2).toInt();
      if (newStop >= 1350 && newStop <= 1650) {
        stopUs = newStop;
        saveSettings();
        stopServo();
        Serial.printf("[CAL] Saved stopUs = %d us\n", stopUs);
      }
    } else if (cmd.length() > 0) {
      printHelp();
    }
  }

  // 4. Physical push-button (GPIO 19 -> GND)
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(40);
    if (digitalRead(BUTTON_PIN) == LOW) {
      dispenseBatch(1, "Button");
      while (digitalRead(BUTTON_PIN) == LOW) delay(20);
    }
  }

  delay(10);
}

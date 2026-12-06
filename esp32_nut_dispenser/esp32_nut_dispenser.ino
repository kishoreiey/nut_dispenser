/*
 * ============================================================================
 * Inverted Nescafé 7 oz Jar — Anti-Jam Nut Dispenser (ESP32 + SG90 Servo)
 * ============================================================================
 * Library needed in Arduino IDE: "ESP32Servo" by Kevin Harrington
 * (If using Arduino Uno instead of ESP32, replace #include <ESP32Servo.h>
 *  with #include <Servo.h> and change SERVO_PIN / BUTTON_PIN to 9 and 2.)
 *
 * WIRING (IMPORTANT — DO NOT POWER SG90 FROM ESP32 5V PIN!):
 *   - 5V 2A USB Charger (+5V) ---> SG90 Red wire
 *   - 5V 2A USB Charger (GND) ---> SG90 Brown wire + ESP32 GND (SHARED GND!)
 *   - ESP32 GPIO 18           ---> SG90 Orange/Yellow signal wire
 *   - ESP32 GPIO 19           ---> Push Button ---> GND (uses internal pullup)
 *
 * HOW THE 0°–180° CYCLE WORKS:
 *   - PARK / SEALED = 90°  (Solid drum wall faces UP — blocks bowl humidity!)
 *   - FILL          =  5°  (Pocket faces UP under jar + gentle bridge-break wiggle)
 *   - DUMP          = 175° (Pocket faces DOWN over bowl + ±15° shake-out wiggle)
 *   - Servo detaches after parking so it stays cool, silent, and draws ~0 mA.
 * ============================================================================
 */

#include <ESP32Servo.h>

// --- PINS ---
constexpr int SERVO_PIN  = 18;
constexpr int BUTTON_PIN = 19;

// --- CALIBRATED ANGLES (Tune ±5° after mounting SG90 horn) ---
constexpr int ANGLE_FILL   = 5;    // Pocket straight UP under jar neck
constexpr int ANGLE_SEALED = 90;   // Solid wall UP (seals jar from soaking bowl)
constexpr int ANGLE_DUMP   = 175;  // Pocket straight DOWN over bowl

// --- TIMING ---
constexpr int STEP_DELAY_MS = 14;  // Slow smooth sweep reduces torque spikes on SG90
constexpr unsigned long DAILY_INTERVAL_MS = 24UL * 60UL * 60UL * 1000UL;
constexpr bool ENABLE_DAILY_AUTO = false; // Set true to auto-dispense every 24h from boot

Servo drumServo;
int currentAngle = ANGLE_SEALED;
unsigned long lastDispenseMs = 0;

// Smooth stepped move so the SG90 doesn't slam into almonds at full speed
void moveSlow(int targetAngle, int stepDelayMs = STEP_DELAY_MS) {
  targetAngle = constrain(targetAngle, 0, 180);
  int dir = (targetAngle > currentAngle) ? 1 : -1;
  while (currentAngle != targetAngle) {
    currentAngle += dir;
    drumServo.write(currentAngle);
    delay(stepDelayMs);
  }
}

void dispenseBatch() {
  Serial.println("[DISPENSE] Starting anti-jam dispense cycle...");
  drumServo.attach(SERVO_PIN, 500, 2400);
  delay(80);

  // 1. Rotate from SEALED (90°) to FILL (5°)
  moveSlow(ANGLE_FILL, 14);
  delay(350);

  // 2. Gentle bridge-breaker wiggle at top so almonds settle into flared pocket
  moveSlow(ANGLE_FILL + 14, 10);
  moveSlow(ANGLE_FILL, 10);
  delay(350);

  // 3. Sweep past gravity anti-jam flap down to DUMP (175°)
  //    Slow sweep lets the gravity PLA flap lift smoothly if an almond protrudes
  moveSlow(ANGLE_DUMP, 18);
  delay(250);

  // 4. Double ±15° shake-out wiggle at bottom so no almond clings inside pocket
  for (int i = 0; i < 2; i++) {
    moveSlow(ANGLE_DUMP - 18, 9);
    moveSlow(ANGLE_DUMP, 9);
  }
  delay(200);

  // 5. Return to SEALED park position (90°) and detach servo (silent & cool)
  moveSlow(ANGLE_SEALED, 14);
  delay(150);
  drumServo.detach();

  lastDispenseMs = millis();
  Serial.println("[DISPENSE] Done! Parked sealed at 90 deg.");
}

void setup() {
  Serial.begin(115200);
  pinMode(BUTTON_PIN, INPUT_PULLUP);

  // Park sealed on boot
  drumServo.attach(SERVO_PIN, 500, 2400);
  drumServo.write(ANGLE_SEALED);
  delay(400);
  drumServo.detach();

  lastDispenseMs = millis();
  Serial.println("Nescafe Nut Dispenser Ready. Press button to dispense 1 batch.");
}

void loop() {
  // Manual push-button trigger (active LOW)
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(40); // debounce
    if (digitalRead(BUTTON_PIN) == LOW) {
      dispenseBatch();
      while (digitalRead(BUTTON_PIN) == LOW) {
        delay(20); // wait for release
      }
    }
  }

  // Optional 24-hour auto-dispense timer
  if (ENABLE_DAILY_AUTO && (millis() - lastDispenseMs >= DAILY_INTERVAL_MS)) {
    dispenseBatch();
  }

  delay(20);
}

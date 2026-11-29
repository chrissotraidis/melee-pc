#include "internal.hpp"

#include <dolphin/os.h>

#include <cstring>

static bool AlreadyInitialized;

void OSInit() {
  if (AlreadyInitialized) {
    return;
  }

  AlreadyInitialized = true;

  AuroraOSInitMemory();
  AuroraFillBootInfo();
  AuroraInitClock();
  AuroraInitArena();
}

// Embedded reboot: MEM1 as a freshly booted console has it.
extern "C" void aurora_os_reset_memory_for_reboot() {
  if (MEM1Start == nullptr) {
    return;
  }
  memset(MEM1Start, 0, static_cast<size_t>(static_cast<u8*>(MEM1End) - static_cast<u8*>(MEM1Start)));
  AuroraFillBootInfo();
  AuroraInitArena();
}

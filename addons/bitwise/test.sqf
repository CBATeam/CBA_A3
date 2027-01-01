#define DEBUG_MODE_FULL
#include "script_component.hpp"

#define TESTS ["bitwise"]

SCRIPT(test-bitwise);

// ----------------------------------------------------------------------------

LOG("=== Testing Bitwise ===");

{
    private _test = execVM format ["\x\cba\addons\bitwise\test_%1.sqf", _x];
    waitUntil { scriptDone _test };
} forEach TESTS;

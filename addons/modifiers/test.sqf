// ----------------------------------------------------------------------------
#define DEBUG_MODE_FULL
#include "script_component.hpp"

#define TESTS ["modifiers"]

SCRIPT(test-modifiers);

// ----------------------------------------------------------------------------

LOG("=== Testing Modifiers ===");

{
    private _test = execVM format ["\x\cba\addons\modifiers\test_%1.sqf", _x];
    waitUntil { scriptDone _test };
} forEach TESTS;

nil;

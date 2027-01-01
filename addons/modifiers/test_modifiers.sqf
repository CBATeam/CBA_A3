// ----------------------------------------------------------------------------
#define DEBUG_MODE_FULL
#include "script_component.hpp"

SCRIPT(test_modifiers);

// execVM "\x\cba\addons\modifiers\test_modifiers.sqf";
// ----------------------------------------------------------------------------

LOG("Testing Modifiers");

TEST_DEFINED("CBA_fnc_addModifier","");
TEST_DEFINED("CBA_fnc_getModifier","");
TEST_DEFINED("CBA_fnc_removeModifier","");

// Targets are only defined in config, so add them by hand
private _targets = ["cba_test_sum", "cba_test_product", "cba_test_max", "cba_test_min"];
{
    GVAR(targets) set [_x, [["sum", "product", "max", "min"] select _forEachIndex, [0, 1, 1, 5] select _forEachIndex]];
    GVAR(sources) deleteAt _x;
} forEach _targets;

// Without sources
private _result = _targets apply {[_x] call CBA_fnc_getModifier};
TEST_OP(_result,isEqualTo,[ARR_4(0,1,1,5)],"default values");

// Operations
{
    [_x, "a", 2] call CBA_fnc_addModifier;
    [_x, "b", {3}] call CBA_fnc_addModifier;
} forEach _targets;

_result = _targets apply {[_x] call CBA_fnc_getModifier};
TEST_OP(_result,isEqualTo,[ARR_4(5,6,3,2)],"operations");

// Missing value is ignored, the existing source is kept
["cba_test_product", "a"] call CBA_fnc_addModifier;
["cba_test_product", "c", nil] call CBA_fnc_addModifier;
_result = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_OP(_result,==,6,"missing value");

// Duration is ignored for code
["cba_test_product", "a", {4}, 10] call CBA_fnc_addModifier;
_result = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_OP(_result,==,12,"code with duration");

// Same ID replaces the source, names are not case sensitive
["CBA_Test_Sum", "A", 10] call CBA_fnc_addModifier;
_result = ["cba_test_sum"] call CBA_fnc_getModifier;
TEST_OP(_result,==,13,"replace");

["cba_test_SUM", "B"] call CBA_fnc_removeModifier;
_result = ["cba_test_sum"] call CBA_fnc_getModifier;
TEST_OP(_result,==,10,"remove");

// Removing something that doesn't exist
["cba_test_sum", "doesNotExist"] call CBA_fnc_removeModifier;
["cba_test_doesNotExist", "a"] call CBA_fnc_removeModifier;
_result = ["cba_test_sum"] call CBA_fnc_getModifier;
TEST_OP(_result,==,10,"remove unknown");

// Unit is passed as _this
["cba_test_sum", "unit", {parseNumber (_this isEqualTo player)}] call CBA_fnc_addModifier;
_result = ["cba_test_sum", player] call CBA_fnc_getModifier;
TEST_OP(_result,==,11,"unit");
_result = ["cba_test_sum"] call CBA_fnc_getModifier;
TEST_OP(_result,==,10,"no unit");

// Bad sources are skipped and logged once
["cba_test_sum", "nil", {nil}] call CBA_fnc_addModifier;
["cba_test_sum", "string", {"1"}] call CBA_fnc_addModifier;
_result = ["cba_test_sum"] call CBA_fnc_getModifier;
TEST_OP(_result,==,10,"bad sources");
_result = ["cba_test_sum", "nil"] in GVAR(loggedErrors);
TEST_TRUE(_result,"bad source is remembered");

// Source that removes itself
["cba_test_sum", "once", {["cba_test_sum", "once"] call CBA_fnc_removeModifier; 1}] call CBA_fnc_addModifier;
_result = [["cba_test_sum"] call CBA_fnc_getModifier, ["cba_test_sum"] call CBA_fnc_getModifier];
TEST_OP(_result,isEqualTo,[ARR_2(11,10)],"source removes itself");

// Unknown target
_result = ["cba_test_doesNotExist"] call CBA_fnc_getModifier;
TEST_TRUE(isNil "_result","unknown target");
_result = "cba_test_doesnotexist" in GVAR(loggedErrors);
TEST_TRUE(_result,"unknown target is remembered");

// Transition, new sources start without effect
["cba_test_product", "a"] call CBA_fnc_removeModifier;
["cba_test_product", "b"] call CBA_fnc_removeModifier;
["cba_test_product", "transition", 3, 2] call CBA_fnc_addModifier;
_result = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_TRUE(_result >= 1 && {_result < 1.2},"transition start");

uiSleep 1;
_result = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_TRUE(_result > 1.2 && {_result < 2.8},"transition middle");

// New transition starts at the current value
["cba_test_product", "transition", 1, 10] call CBA_fnc_addModifier;
private _restart = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_TRUE(abs (_restart - _result) < 0.2,"transition restart");

["cba_test_product", "transition", 3, 0.5] call CBA_fnc_addModifier;
uiSleep 1.5;
_result = ["cba_test_product"] call CBA_fnc_getModifier;
TEST_OP(_result,==,3,"transition end");

// Config entries, function name or code
GVAR(testFunction) = {4};
(GVAR(sources) get "cba_test_max") set ["function", QGVAR(testFunction)];
_result = ["cba_test_max"] call CBA_fnc_getModifier;
TEST_OP(_result,==,4,"function name");
(GVAR(sources) get "cba_test_max") set ["text", "2 + 4"];
_result = ["cba_test_max"] call CBA_fnc_getModifier;
TEST_OP(_result,==,6,"code as text");

// Config entries that remove each other, both have to be gone regardless of the order
(GVAR(sources) get "cba_test_min") set ["first", "['cba_test_min', 'second'] call CBA_fnc_removeModifier; 1"];
(GVAR(sources) get "cba_test_min") set ["second", "['cba_test_min', 'first'] call CBA_fnc_removeModifier; 1"];
["cba_test_min"] call CBA_fnc_getModifier;
_result = ["first", "second"] select {_x in (GVAR(sources) get "cba_test_min")};
TEST_OP(_result,isEqualTo,[],"removed during evaluation");

// Clean up
{
    GVAR(targets) deleteAt _x;
    GVAR(sources) deleteAt _x;
} forEach _targets;
GVAR(loggedErrors) deleteAt "cba_test_doesnotexist";
GVAR(testFunction) = nil;

nil;

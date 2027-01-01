// ----------------------------------------------------------------------------
#define DEBUG_MODE_FULL
#include "script_component.hpp"

SCRIPT(test_bitwise);

// execVM "\x\cba\addons\bitwise\test_bitwise.sqf";

// ----------------------------------------------------------------------------

LOG("Testing Bitwise");

// UNIT TESTS, format: [function name, [[arguments, expected result], ...]]
{
    _x params ["_fn", "_cases"];
    TEST_DEFINED(_fn,"");

    {
        _x params ["_args", "_expected"];
        private _message = format ["%1 call %2", _args, _fn];
        private _result = _args call (missionNamespace getVariable [_fn, {}]);
        TEST_DEFINED_AND_OP(_result,isEqualTo,_expected,_message);
    } forEach _cases;
} forEach [
    ["CBA_fnc_bitwiseAND", [
        [[55, 25], 17],
        [[25, 55], 17],
        [[0, 7], 0],
        [[8193, 8192], 8192],
        [[16777215, 5], 5],
        [[16777216, 16777216], -1] // 2^24, too big
    ]],
    ["CBA_fnc_bitwiseOR", [
        [[55, 15], 63],
        [[0, 0], 0],
        [[8192, 1], 8193],
        [[16777215, 1], 16777215],
        [[16777216, 1], -1]
    ]],
    ["CBA_fnc_bitwiseXOR", [
        [[55, 15], 56],
        [[0, 0], 0],
        [[8192, 1], 8193],
        [[16777215, 1], 16777214],
        [[16777216, 1], -1]
    ]],
    ["CBA_fnc_bitwiseNOT", [
        [[12], 3],
        [[12, 6], 51],
        [[0], 1],
        [[0, 8], 255],
        [[16777216], -1]
    ]],
    ["CBA_fnc_bitwiseLROT", [
        [[25, 1], 19],
        [[25, 2], 7],
        [[25, 2, 6], 37],
        [[8192, 1], 1]
    ]],
    ["CBA_fnc_bitwiseRROT", [
        [[25, 1], 28],
        [[19, 1], 25],
        [[1, 1, 14], 8192]
    ]],
    ["CBA_fnc_bitflagsSet", [
        [[1, 8192], 8193],
        [[8193, 8192], 8193]
    ]],
    ["CBA_fnc_bitflagsUnset", [
        [[8193, 8192], 1],
        [[1, 8192], 1]
    ]],
    ["CBA_fnc_bitflagsFlip", [
        [[8193, 8192], 1],
        [[1, 8192], 8193]
    ]],
    ["CBA_fnc_bitflagsCheck", [
        [[8193, 8192], 0],
        [[5, 3], 2]
    ]],
    ["CBA_fnc_bitflagsCheckBool", [
        [[8193, 8192], true],
        [[5, 3], false]
    ]]
];

// Go through every usable bit, as a wrong bit count only shows up for some of them (e.g. 2^13 and 2^15)
private _power = 1;
for "_bit" from 0 to 23 do {
    private _allSet = _power * 2 - 1; // this bit and every bit below it

    private _message = format ["single bit %1", _bit];
    private _result = [
        [_power, _power] call CBA_fnc_bitwiseAND,
        [_power, 0] call CBA_fnc_bitwiseOR,
        [_power, 0] call CBA_fnc_bitwiseXOR,
        [_power] call CBA_fnc_bitwiseNOT
    ];
    private _expected = [_power, _power, _power, _power - 1];
    TEST_DEFINED_AND_OP(_result,isEqualTo,_expected,_message);

    _message = format ["all bits up to %1", _bit];
    _result = [
        [_allSet, _allSet] call CBA_fnc_bitwiseAND,
        [_allSet, 0] call CBA_fnc_bitwiseOR,
        [_allSet, 0] call CBA_fnc_bitwiseXOR,
        [_allSet] call CBA_fnc_bitwiseNOT
    ];
    _expected = [_allSet, _allSet, _allSet, 0];
    TEST_DEFINED_AND_OP(_result,isEqualTo,_expected,_message);

    _power = _power * 2;
};

nil

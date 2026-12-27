#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: CBA_fnc_getModifier

Description:
    Returns the result of a modifier target, combined from its default value and all local sources.
    Sources that don't return a number are skipped and logged once.

    Sources are only evaluated when this function is called, on the machine where it is called.
    The addon that provides the target decides where and how often that happens and should document it.

    Function names in config are looked up on first use, so don't use this before postInit.

Parameters:
    _target - Target name <STRING>
    _unit   - Unit that is passed to the sources (optional, default: objNull) <OBJECT>

Returns:
    Result, nil if the target doesn't exist <NUMBER>

Examples:
    (begin example)
        private _factor = ["ace_advanced_fatigue", player] call CBA_fnc_getModifier;
    (end)

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(getModifier);

params [["_target", "", [""]], ["_unit", objNull, [objNull]]];

_target = toLowerANSI _target;

private _definition = GVAR(targets) get _target;

if (isNil "_definition") exitWith {
    if !(_target in GVAR(loggedErrors)) then {
        GVAR(loggedErrors) set [_target, true];
        ERROR_1("getModifier - Unknown target [%1]",_target);
    };

    nil
};

_definition params ["_operation", "_default"];

private _values = [];

{
    private _value = [_y, _unit, _target, _x] call FUNC(getSourceValue);

    if (!isNil "_value") then {
        _values pushBack _value;
    };
} forEach +(GVAR(sources) getOrDefault [_target, createHashMap]); // Copy, sources can add or remove sources

switch (_operation) do {
    case "sum": {
        private _result = _default;

        {
            _result = _result + _x;
        } forEach _values;

        _result
    };
    case "product": {
        private _result = _default;

        {
            _result = _result * _x;
        } forEach _values;

        _result
    };
    case "max": {
        _values pushBack _default;
        selectMax _values
    };
    case "min": {
        _values pushBack _default;
        selectMin _values
    };
};

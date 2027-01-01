#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Internal Function: CBA_modifiers_fnc_getSourceValue

Description:
    Returns the current value of a single source.

Parameters:
    _value  - Stored value of the source <NUMBER, CODE, ARRAY, STRING>
    _unit   - Unit that is passed to code (optional, default: objNull) <OBJECT>
    _target - Target name, lower case (optional, default: "") <STRING>
    _source - Source ID, lower case (optional, default: "") <STRING>

Returns:
    Current value, nil if the source didn't return a number <NUMBER>

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(getSourceValue);

params ["_value", ["_unit", objNull], ["_target", ""], ["_source", ""]];

if (_value isEqualType 0) exitWith {_value};

// Transition
if (_value isEqualType []) exitWith {
    _value params ["_startTime", "_endTime", "_startValue", "_endValue"];

    linearConversion [_startTime, _endTime, CBA_missionTime, _startValue, _endValue, true]
};

// Config entry, functions weren't available when the config was loaded
if (_value isEqualType "") then {
    private _code = [_value] call FUNC(getCode);
    private _sources = GVAR(sources) get _target;

    // Might have been removed or replaced by another source that was evaluated before
    if ((_sources getOrDefault [_source, 0]) isEqualTo _value) then {
        _sources set [_source, _code];
    };

    _value = _code;
};

private _result = _unit call _value;

if (!isNil "_result" && {_result isEqualType 0} && {finite _result}) exitWith {_result};

if !([_target, _source] in GVAR(loggedErrors)) then {
    GVAR(loggedErrors) set [[_target, _source], true];
    ERROR_2("Source didn't return a number and is ignored [target: %1, source: %2]",_target,_source);
};

nil

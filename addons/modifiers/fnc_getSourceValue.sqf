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
    _value = [_value] call FUNC(getCode);
    (GVAR(sources) get _target) set [_source, _value];
};

private _result = _unit call _value;

if (!isNil "_result" && {_result isEqualType 0} && {finite _result}) exitWith {_result};

if !([_target, _source] in GVAR(badSources)) then {
    GVAR(badSources) set [[_target, _source], true];
    ERROR_2("Source didn't return a number and is ignored [target: %1, source: %2]",_target,_source);
};

nil

#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: CBA_fnc_addModifier

Description:
    Adds a source to a modifier target or replaces the source with the same ID.
    A target is a number that is combined from any number of sources, e.g. a fatigue factor.
    Targets are defined in config (see example.hpp). Sources for targets that don't exist are ignored.

    Only has a local effect. Has to be called where the target is used, see the documentation of the target.

Parameters:
    _target   - Target name <STRING>
    _source   - Unique source ID <STRING>
    _value    - Number or code that returns a number, the unit is passed as _this <NUMBER, CODE>
    _duration - Time in seconds until the value is reached. Ignored for code. (optional, default: 0) <NUMBER>

Returns:
    None

Examples:
    (begin example)
        ["ace_advanced_fatigue", "my_mod", {[1, 1.3] select (_this getVariable ["my_mod_heavy", false])}] call CBA_fnc_addModifier;
        ["ace_weather_temperature", "my_mod", 10, 600] call CBA_fnc_addModifier;
    (end)

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(addModifier);

params [["_target", "", [""]], ["_source", "", [""]], ["_value", nil, [0, {}]], ["_duration", 0, [0]]];
TRACE_4("addModifier",_target,_source,_value,_duration);

// No default for the value, 0 would block targets that are multiplied
if (_target == "" || {_source == ""} || {isNil "_value"}) exitWith {
    ERROR_1("addModifier - Target, source ID and value are required %1",_this);
};

_target = toLowerANSI _target;
_source = toLowerANSI _source;

private _sources = GVAR(sources) getOrDefault [_target, createHashMap, true];

if (_duration > 0 && {_value isEqualType {}}) then {
    WARNING_2("addModifier - Duration is ignored for code [target: %1, source: %2]",_target,_source);
    _duration = 0;
};

if (_duration > 0) then {
    (GVAR(targets) getOrDefault [_target, ["sum", 0]]) params ["_operation", "_default"];

    // Start where the source is now. New sources and code start at the value that has no effect
    private _start = _sources getOrDefault [_source, {}];

    _start = switch (true) do {
        case (_start isEqualType 0): {_start};
        case (_start isEqualType []): {[_start] call FUNC(getSourceValue)};
        case (_operation == "sum"): {0};
        case (_operation == "product"): {1};
        default {_default};
    };

    _value = [CBA_missionTime, CBA_missionTime + _duration, _start, _value];
};

_sources set [_source, _value];
GVAR(loggedErrors) deleteAt [_target, _source];

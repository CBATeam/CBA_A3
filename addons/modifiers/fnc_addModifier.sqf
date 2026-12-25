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
    _duration - Time in seconds until the value is reached. Only for numbers. (optional, default: 0) <NUMBER>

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

params [["_target", "", [""]], ["_source", "", [""]], ["_value", 0, [0, {}]], ["_duration", 0, [0]]];
TRACE_4("addModifier",_target,_source,_value,_duration);

if (_target == "" || {_source == ""}) exitWith {
    ERROR_1("addModifier - Target and source ID are required %1",_this);
};

_target = toLowerANSI _target;
_source = toLowerANSI _source;

private _sources = GVAR(sources) getOrDefault [_target, createHashMap, true];

if (_duration > 0) then {
    if (_value isEqualType {}) exitWith {
        WARNING_2("addModifier - Code can't have a duration [target: %1, source: %2]",_target,_source);
    };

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
GVAR(badSources) deleteAt [_target, _source];

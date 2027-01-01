#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Internal Function: CBA_modifiers_fnc_loadConfig

Description:
    Loads modifier targets and sources from a config class.

Parameters:
    _config - CBA_Modifiers class <CONFIG>

Returns:
    None

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(loadConfig);

params ["_config"];

{
    private _target = toLowerANSI configName _x;

    // Classes without operation only add sources, the addon that provides the target might not be loaded
    if (isText (_x >> "operation")) then {
        private _operation = toLowerANSI getText (_x >> "operation");

        if !(_operation in OPERATIONS) exitWith {
            ERROR_2("Unknown operation [target: %1, operation: %2]",_target,_operation);
        };

        if (_target in GVAR(targets)) exitWith {
            WARNING_1("Target already exists, only sources are added [%1]",_target);
        };

        private _default = parseNumber (_operation == "product");

        if (isNumber (_x >> "default")) then {
            _default = getNumber (_x >> "default");
        };

        GVAR(targets) set [_target, [_operation, _default]];
    };

    private _sources = GVAR(sources) getOrDefault [_target, createHashMap, true];

    {
        private _entry = _x >> "code";

        // getText returns an empty string for numbers
        private _code = if (isNumber _entry) then {
            getNumber _entry
        } else {
            getText _entry
        };

        if (_code isEqualTo "") then {
            ERROR_2("Source has no code [target: %1, source: %2]",_target,configName _x);
        } else {
            _sources set [toLowerANSI configName _x, _code];
        };
    } forEach configProperties [_x >> "Sources", "isClass _x", true];
} forEach configProperties [_config, "isClass _x", true];

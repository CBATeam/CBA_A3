#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: CBA_fnc_removeModifier

Description:
    Removes a source from a modifier target.
    Also works for sources that were added in config. Only has a local effect.

Parameters:
    _target - Target name <STRING>
    _source - Unique source ID <STRING>

Returns:
    None

Examples:
    (begin example)
        ["ace_advanced_fatigue", "my_mod"] call CBA_fnc_removeModifier;
    (end)

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(removeModifier);

params [["_target", "", [""]], ["_source", "", [""]]];
TRACE_2("removeModifier",_target,_source);

_target = toLowerANSI _target;
_source = toLowerANSI _source;

if (_target in GVAR(sources)) then {
    (GVAR(sources) get _target) deleteAt _source;
    GVAR(loggedErrors) deleteAt [_target, _source];
};

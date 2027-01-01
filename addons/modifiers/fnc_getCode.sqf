#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Internal Function: CBA_modifiers_fnc_getCode

Description:
    Returns the code of a config entry that is either the name of a function or code.

Parameters:
    _text - Function name or code <STRING>

Returns:
    Code <CODE>

Author:
    OverlordZorn
---------------------------------------------------------------------------- */
SCRIPT(getCode);

params ["_text"];

private _function = missionNamespace getVariable _text;

if (!isNil "_function" && {_function isEqualType {}}) exitWith {_function};

compile _text

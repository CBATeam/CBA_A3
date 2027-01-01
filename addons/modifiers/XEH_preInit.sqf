#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Target -> [operation, default]
GVAR(targets) = createHashMap;
// Target -> source ID -> number, code, transition (array) or not yet compiled config entry (string)
GVAR(sources) = createHashMap;
// Unknown targets (string) and sources with a bad value ([target, source]) that were already logged
GVAR(loggedErrors) = createHashMap;

{
    [_x >> "CBA_Modifiers"] call FUNC(loadConfig);
} forEach [configFile, campaignConfigFile, missionConfigFile];

ADDON = true;

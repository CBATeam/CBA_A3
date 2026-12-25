#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Target -> [operation, default]
GVAR(targets) = createHashMap;
// Target -> source ID -> number, code, transition (array) or not yet compiled config entry (string)
GVAR(sources) = createHashMap;
// Sources that already logged a bad value
GVAR(badSources) = createHashMap;

{
    [_x >> "CBA_Modifiers"] call FUNC(loadConfig);
} forEach [configFile, campaignConfigFile, missionConfigFile];

ADDON = true;

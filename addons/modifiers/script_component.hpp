#define COMPONENT modifiers
#include "\x\cba\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define DEBUG_ENABLED_MODIFIERS

#ifdef DEBUG_ENABLED_MODIFIERS
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_MODIFIERS
    #define DEBUG_SETTINGS DEBUG_SETTINGS_MODIFIERS
#endif

#include "\x\cba\addons\main\script_macros.hpp"

#define OPERATIONS ["sum", "product", "max", "min"]

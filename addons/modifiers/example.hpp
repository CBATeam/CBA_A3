// Example for a mod that provides a target and for other mods and missions that hook into it.

// Mod that provides the target. Gets the result with CBA_fnc_getModifier where and when it is needed:
//     private _factor = ["my_stamina", player] call CBA_fnc_getModifier;
// Nothing is synchronized, so document on which machine the target is used.
class CBA_Modifiers {
    class my_stamina {
        operation = "product";              // "sum", "product", "max" or "min"
        default = 1;                        // Start value, result without any sources. Optional, 1 for "product", otherwise 0

        class Sources {};
    };
};

// Any other mod (config.cpp) or mission (description.ext). Does nothing if the target doesn't exist.
class CBA_Modifiers {
    class my_stamina {
        class Sources {
            // Function name or code that returns a number, the unit is passed as _this.
            // The function has to exist before the target is used for the first time (CfgFunctions or preInit)
            class other_mod_load { code = "other_mod_fnc_getLoadFactor"; };
            class other_mod_heavy { code = "[1, 1.3] select (_this getVariable ['other_mod_heavy', false])"; };
            // Constant
            class other_mod_constant { code = 1.2; };
        };
    };
};

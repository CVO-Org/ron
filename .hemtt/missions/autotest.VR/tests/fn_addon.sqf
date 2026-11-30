/*
* Author: Zorn
* Suite: the mod is loaded - config, functions, modules, settings.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["CfgPatches and functions", {
        params ["_ctx"];
        private _core = configFile >> "CfgPatches" >> "ron_core";

        ["ron_main exists", isClass (configFile >> "CfgPatches" >> "ron_main")] call autotest_fnc_check;
        ["ron_core exists", isClass _core] call autotest_fnc_check;
        ["ron_core needs CBA", "cba_main" in getArray (_core >> "requiredAddons"), getArray (_core >> "requiredAddons")] call autotest_fnc_check;

        private _missing = [];
        {
            {
                private _name = format ["ron_core_fnc_%1", configName _x];
                if !((missionNamespace getVariable [_name, 0]) isEqualType {}) then { _missing pushBack _name };
            } forEach configProperties [_x, "isClass _x"];
        } forEach configProperties [configFile >> "CfgFunctions" >> "ron_core", "isClass _x"];
        ["every function compiled", _missing isEqualTo [], _missing] call autotest_fnc_check;
    }],

    ["Area modules in config (#44)", {
        params ["_ctx"];
        {
            [format ["%1 is a module", _x], isClass (configFile >> "CfgVehicles" >> _x) && { _x isKindOf "Module_F" }] call autotest_fnc_check;
        } forEach ["ron_moduleAreaAllowed", "ron_moduleAreaForbidden", "ron_moduleAreaIgnorePlayers"];
    }],

    ["CBA settings ready", {
        params ["_ctx"];
        private _ready = [{ missionNamespace getVariable ["cba_settings_ready", false] }, 10] call autotest_fnc_waitFor;
        ["settings ready within 10 s", _ready] call autotest_fnc_check;

        {
            [format ["%1 is set", _x], !isNil _x, missionNamespace getVariable _x] call autotest_fnc_check;
        } forEach [
            "ron_core_set_timeFrame_Mode",
            "ron_core_set_condition_playerDistance",
            "ron_core_set_condition_playerCheck",
            "ron_core_set_condition_didRonRecently_duration",
            "ron_core_set_interruption_weight_patrol",
            "ron_core_set_confirmation_enabled"
        ];
    }, 30]
]

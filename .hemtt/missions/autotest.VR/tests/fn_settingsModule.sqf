/*
* Author: Zorn
* Suite: the "RON Mission Settings" module (#53) - the getter, derived values and the module function.
* Every test clears ron_moduleSettings again, so the other suites see the CBA settings.
*
* Return Value:
* Tests <ARRAY>
*
* Public: No
*/

[
    ["Without the module: CBA settings", {
        params ["_ctx"];
        missionNamespace setVariable ["ron_moduleSettings", nil];
        ["player distance from CBA", ["ron_core_set_condition_playerDistance"] call ron_core_fnc_getSetting, ron_core_set_condition_playerDistance] call autotest_fnc_checkEqual;
        ["mode from CBA", ["ron_core_set_timeFrame_Mode"] call ron_core_fnc_getSetting, ron_core_set_timeFrame_Mode] call autotest_fnc_checkEqual;
    }],

    ["Module values win, any case", {
        params ["_ctx"];
        missionNamespace setVariable ["ron_moduleSettings", createHashMapFromArray [
            ["ron_core_set_condition_playerdistance", 999],
            ["ron_core_set_timeframe_mode", "DAY"]
        ]];
        ["player distance from the module", ["ron_core_set_condition_playerDistance"] call ron_core_fnc_getSetting, 999] call autotest_fnc_checkEqual;
        ["other case of the name", ["RON_CORE_SET_CONDITION_PLAYERDISTANCE"] call ron_core_fnc_getSetting, 999] call autotest_fnc_checkEqual;
        ["mode from the module", ["ron_core_set_timeFrame_Mode"] call ron_core_fnc_getSetting, "DAY"] call autotest_fnc_checkEqual;
        ["a setting the module doesn't set comes from CBA", ["ron_core_set_displayMode"] call ron_core_fnc_getSetting, ron_core_set_displayMode] call autotest_fnc_checkEqual;
        missionNamespace setVariable ["ron_moduleSettings", nil];
    }],

    ["Derived values follow the module", {
        params ["_ctx"];
        missionNamespace setVariable ["ron_moduleSettings", createHashMapFromArray [
            ["ron_core_set_interruption_enemy_side_east", false],
            ["ron_core_set_interruption_enemy_side_west", true],
            ["ron_core_set_interruption_enemy_side_guer", false]
        ]];
        ["enemy sides from the module", call ron_core_fnc_getEnemySides, [west]] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_moduleSettings", nil];
        private _cba = [];
        if (ron_core_set_interruption_enemy_side_east) then { _cba pushBack east };
        if (ron_core_set_interruption_enemy_side_west) then { _cba pushBack west };
        if (ron_core_set_interruption_enemy_side_guer) then { _cba pushBack independent };
        ["enemy sides from CBA again", call ron_core_fnc_getEnemySides, _cba] call autotest_fnc_checkEqual;
    }],

    ["Module function reads the attributes", {
        params ["_ctx"];
        missionNamespace setVariable ["ron_moduleSettings", nil];

        private _group = createGroup [sideLogic, true];
        private _logic = _group createUnit ["Logic", player getPos [20, 0], [], 0, "NONE"];
        _logic setVariable ["displayMode", "NONE"];                 // list
        _logic setVariable ["condition_playerDistance", "77"];      // number
        _logic setVariable ["interruption_enabled", 0];             // yes / no: no
        _logic setVariable ["confirmation_enabled", 2];             // CBA setting
        _logic setVariable ["interruption_enemy_classes", ""];      // empty: CBA setting
        _logic setVariable ["interruption_enemy_side_west", 1];     // yes

        ["init", [_logic, true, false]] call ron_core_fnc_moduleSettings;
        private _settings = missionNamespace getVariable ["ron_moduleSettings", createHashMap];

        ["display mode", _settings get "ron_core_set_displaymode", "NONE"] call autotest_fnc_checkEqual;
        ["player distance as a number", _settings get "ron_core_set_condition_playerdistance", 77] call autotest_fnc_checkEqual;
        ["interruptions off", _settings get "ron_core_set_interruption_enabled", false] call autotest_fnc_checkEqual;
        ["west is enemy", _settings get "ron_core_set_interruption_enemy_side_west", true] call autotest_fnc_checkEqual;
        ["'CBA setting' is left out", !("ron_core_set_confirmation_enabled" in _settings)] call autotest_fnc_check;
        ["empty text is left out", !("ron_core_set_interruption_enemy_classes" in _settings)] call autotest_fnc_check;
        ["the conditions use it", ["ron_core_set_condition_playerDistance"] call ron_core_fnc_getSetting, 77] call autotest_fnc_checkEqual;

        // a second module is ignored
        private _second = _group createUnit ["Logic", player getPos [25, 0], [], 0, "NONE"];
        _second setVariable ["displayMode", "WATCH"];
        ["init", [_second, true, false]] call ron_core_fnc_moduleSettings;
        ["second module ignored", (missionNamespace getVariable ["ron_moduleSettings", createHashMap]) get "ron_core_set_displaymode", "NONE"] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["ron_moduleSettings", nil];
        deleteVehicle _logic;
        deleteVehicle _second;
    }],

    ["Mission settings module in config", {
        params ["_ctx"];
        private _cfg = configFile >> "CfgVehicles" >> "ron_moduleSettings";
        ["is a module", isClass _cfg && { "ron_moduleSettings" isKindOf "Module_F" }] call autotest_fnc_check;
        private _attributes = (configProperties [_cfg >> "Attributes", "isClass _x"]) apply { configName _x };
        ["has an attribute per setting", count _attributes >= 26, count _attributes] call autotest_fnc_check;
        ["runs before the area modules", getNumber (_cfg >> "functionPriority"), 0] call autotest_fnc_checkEqual;
    }]
]

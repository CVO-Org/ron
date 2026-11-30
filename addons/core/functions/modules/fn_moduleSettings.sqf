#include "..\..\script_component.hpp"

/*
* Author: Zorn
* "RON Mission Settings" module (is3DEN = 1).
*
* Mission start (server): every attribute that is not left on "CBA setting" goes into the public hashmap
* ron_moduleSettings (setting variable name -> value), which fn_getSetting reads before the CBA setting.
* Only one module per mission: a second one is ignored, with a warning in the RPT.
*
* Eden: placing a second module shows a warning.
*
* Arguments:
* 0: Mode <STRING>
* 1: Input <ARRAY>
*
* Return Value:
* None
*
* Example:
* - (called by the module)
*
* Public: No
*/

params [["_mode", "", [""]], ["_input", [], [[]]]];

switch (_mode) do {

    case "init": {
        if (is3DEN && { !is3DENPreview }) exitWith {};
        if (!isServer) exitWith {};
        _input params [["_logic", objNull, [objNull]]];
        if (isNull _logic) exitWith {};

        if (!isNil QPVAR(moduleSettings)) exitWith {
            WARNING("More than one RON Mission Settings module - only the first one is used");
        };

        // [setting, kind] - the attribute class of each setting has the setting's short name
        // BOOL: 2 CBA, 0 no, 1 yes | NUMBER / STRING: "" CBA | LIST: "" CBA, else the value
        private _attributes = [
            ["displayMode", "LIST"],
            ["confirmation_enabled", "BOOL"],
            ["confirmation_time", "NUMBER"],
            ["timeFrame_Mode", "LIST"],
            ["condition_didRonRecently", "BOOL"],
            ["condition_didRonRecently_duration", "NUMBER"],
            ["condition_playerCheck", "LIST"],
            ["condition_playerDistance", "NUMBER"],
            ["interruption_location_types", "STRING"],
            ["interruption_location_distance", "NUMBER"],
            ["suppress_supressed_cooldown", "NUMBER"],
            ["interruption_enemy_inner_radius", "NUMBER"],
            ["interruption_enabled", "BOOL"],
            ["interruption_chance_min", "NUMBER"],
            ["interruption_chance_max", "NUMBER"],
            ["interruption_enemy_outer_radius", "NUMBER"],
            ["interruption_enemy_side_east", "BOOL"],
            ["interruption_enemy_side_west", "BOOL"],
            ["interruption_enemy_side_guer", "BOOL"],
            ["interruption_enemy_size_min", "NUMBER"],
            ["interruption_enemy_size_max", "NUMBER"],
            ["interruption_enemy_source", "LIST"],
            ["interruption_enemy_classes", "STRING"],
            ["interruption_weight_patrol", "NUMBER"],
            ["interruption_weight_alarm", "NUMBER"],
            ["interruption_weight_attack", "NUMBER"]
        ];

        private _settings = createHashMap;
        {
            _x params ["_name", "_kind"];
            private _raw = _logic getVariable _name;
            if (isNil "_raw") then { continue };

            private _value = switch (_kind) do {
                case "BOOL":   { if (_raw isEqualTo 2) then { nil } else { _raw isEqualTo 1 } };
                case "NUMBER": { if (_raw isEqualTo "") then { nil } else { parseNumber _raw } };
                default        { if (_raw isEqualTo "") then { nil } else { _raw } };
            };
            if (!isNil "_value") then { _settings set [toLower format ["%1_%2", QUOTE(DOUBLES(ADDON,set)), _name], _value] };
        } forEach _attributes;

        INFO_1("RON Mission Settings module: %1",_settings);
        missionNamespace setVariable [QPVAR(moduleSettings), _settings, true];
    };

    case "registeredToWorld3DEN": {
        private _modules = (all3DENEntities select 3) select { typeOf _x == QPVAR(moduleSettings) };
        if (count _modules > 1) then {
            [LLSTRING(module_settings_duplicate), 1, 5] call BIS_fnc_3DENNotification;
        };
    };
};

#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Registers the Zeus modules with ZEN (Zeus Enhanced), if it is loaded.
*
* - Block / Allow RON              ron_API_block
* - Interruptions                  ron_api_interruption_overwrite (by chance, always, never)
* - Custom Target Time             ron_API_custom_targetTime
* - Area here                      ron_areas_allowed / _forbidden / _ignorePlayers, or remove all
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* - (postInit)
*
* Public: No
*/

if (!hasInterface || { !isClass (configFile >> "CfgPatches" >> "zen_custom_modules") }) exitWith {};

private _category = LLSTRING(module_category);
private _icon = PATH_TO_ADDON(logo.paa);


// ## Block / Allow RON - toggles the block
[_category, LLSTRING(zeus_block), {
    if (isNil QPVAR(API_block)) then {
        missionNamespace setVariable [QPVAR(API_block), true, true];
        [LLSTRING(zeus_block_on)] call zen_common_fnc_showMessage;
    } else {
        missionNamespace setVariable [QPVAR(API_block), nil, true];
        [LLSTRING(zeus_block_off)] call zen_common_fnc_showMessage;
    };
}, _icon] call zen_custom_modules_fnc_register;


// ## Interruptions: by chance (settings), always, never
[_category, LLSTRING(zeus_interruptions), {
    private _current = missionNamespace getVariable QPVAR(api_interruption_overwrite);
    private _index = 0;
    if (!isNil "_current" && { _current isEqualType true }) then { _index = [2, 1] select _current };

    [LLSTRING(zeus_interruptions), [
        ["COMBO", LLSTRING(zeus_interruptions), [
            [0, 1, 2],
            [LLSTRING(zeus_interruptions_chance), LLSTRING(zeus_interruptions_always), LLSTRING(zeus_interruptions_never)],
            _index
        ], true]
    ], {
        params ["_values"];
        _values params ["_choice"];
        missionNamespace setVariable [QPVAR(api_interruption_overwrite), [nil, true, false] select _choice, true];
        [LLSTRING(zeus_saved)] call zen_common_fnc_showMessage;
    }] call zen_dialog_fnc_create;
}, _icon] call zen_custom_modules_fnc_register;


// ## Custom Target Time - used by the "Custom" mode
[_category, LLSTRING(zeus_targetTime), {
    private _time = missionNamespace getVariable [QPVAR(API_custom_targetTime), 6];

    [LLSTRING(zeus_targetTime), [
        ["SLIDER", [LLSTRING(zeus_targetTime), LLSTRING(zeus_targetTime_desc)], [0, 24, _time, 2], true]
    ], {
        params ["_values"];
        missionNamespace setVariable [QPVAR(API_custom_targetTime), _values select 0, true];
        [LLSTRING(zeus_saved)] call zen_common_fnc_showMessage;
    }] call zen_dialog_fnc_create;
}, _icon] call zen_custom_modules_fnc_register;


// ## Area here - a circle at the module position, or remove all areas
[_category, LLSTRING(zeus_area), {
    params ["_posASL"];

    [LLSTRING(zeus_area), [
        ["COMBO", LLSTRING(zeus_area_type), [
            ["allowed", "forbidden", "ignorePlayers", "clear"],
            [LLSTRING(module_areaAllowed), LLSTRING(module_areaForbidden), LLSTRING(module_areaIgnorePlayers), LLSTRING(zeus_area_clear)],
            0
        ]],
        ["SLIDER", LLSTRING(zeus_area_radius), [25, 2000, 200, 0]]
    ], {
        params ["_values", "_posASL"];
        _values params ["_type", "_radius"];

        if (_type == "clear") exitWith {
            { missionNamespace setVariable [_x, [], true] } forEach [QPVAR(areas_allowed), QPVAR(areas_forbidden), QPVAR(areas_ignorePlayers)];
            [LLSTRING(zeus_saved)] call zen_common_fnc_showMessage;
        };

        private _variable = format ["%1_%2", QPVAR(areas), _type];
        private _areas = missionNamespace getVariable [_variable, []];
        _areas pushBack [ASLToAGL _posASL, _radius, _radius, 0, false];
        missionNamespace setVariable [_variable, _areas, true];
        [LLSTRING(zeus_saved)] call zen_common_fnc_showMessage;
    }, {}, _posASL] call zen_dialog_fnc_create;
}, _icon] call zen_custom_modules_fnc_register;

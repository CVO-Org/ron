#include "..\..\script_component.hpp"

/*
* Author: Zorn
* RON's watch screen: a close-up of the watch the player wears.
* Every watch has its own display class (CfgWatches.hpp): ron_RscDisplayWatch_<item>, of the item or its nearest
* parent, else ron_RscDisplayWatch (the vanilla watch). The engine moves the hands only for the model a display is
* created with, so the model is never swapped by script.
*
* Arguments:
* 0: Mode <STRING>
*    "watch_display"   - [enable <BOOL>]: open or close the screen
*    "watch_fade"      - [transition "TOBLACK"/"FROMBLACK", target "OVERLAY"/"BACKGROUND", duration <NUMBER>]
*    "getDisplayClass" - [item <STRING>]: the display class for this watch item <STRING>
*    "onLoad", "onUnload" - from the display's config
* 1: Arguments <ARRAY>
*
* Return Value:
* "watch_display": the display, or displayNull when closed <DISPLAY>
* "getDisplayClass": <STRING>
* else nothing
*
* Example:
* ["watch_display", [true]] call ron_core_fnc_watch;
*
* Public: No
*/

params [ ["_mode", "", [""]], ["_args", []] ];

switch (_mode) do {
    case "watch_display": {
        _args params [ ["_enable", false, [false]] ];

        // close exactly the watch we opened - closeDialog would close whatever dialog is on top
        private _old = uiNamespace getVariable [QGVAR(watchDisplay), displayNull];
        if (!isNull _old) then { _old closeDisplay 1 };
        uiNamespace setVariable [QGVAR(watchDisplay), displayNull];
        if (!_enable) exitWith { displayNull };

        // on top of displays of other mods, so nothing covers it
        private _class = ["getDisplayClass", [player getSlotItemName 610]] call FUNC(watch);
        private _display = createDialog [_class, true];
        uiNamespace setVariable [QGVAR(watchDisplay), _display];

        // the background starts clear and fades in with "watch_fade"
        private _background = _display displayCtrl 999;
        _background ctrlSetFade 1;
        _background ctrlCommit 0;

        // safety net: close this watch on the client even if the server's close event never arrives
        [{
            if (!isNull _this) then { _this closeDisplay 1 };
        }, _display, 70] call CBA_fnc_waitAndExecute;

        _display
    };

    case "watch_fade": {
        _args params [ ["_transition", "FROMBLACK", [""]], ["_target", "OVERLAY", [""]], ["_duration", 5, [0]] ];

        private _display = uiNamespace getVariable [QGVAR(watchDisplay), displayNull];
        if (isNull _display) exitWith {};

        private _ctrl = _display displayCtrl ([1002, 999] select (_target == "BACKGROUND"));
        // to black: fade 0 (visible), from black: fade 1 (clear)
        _ctrl ctrlSetFade parseNumber (_transition != "TOBLACK");
        _ctrl ctrlCommit _duration;
    };

    case "getDisplayClass": {
        _args params [ ["_item", "", [""]] ];

        private _class = QPVAR(RscDisplayWatch);
        private _cfg = configFile >> "CfgWeapons" >> _item;
        while { isClass _cfg } do {
            private _candidate = format ["%1_%2", QPVAR(RscDisplayWatch), configName _cfg];
            if (isClass (configFile >> _candidate)) exitWith { _class = _candidate };
            _cfg = inheritsFrom _cfg;
        };
        _class
    };

    case "onLoad": {
        _args params ["_display"];

        _display setVariable [QGVAR(shownHud), shownHUD];
        showHUD (shownHUD apply { false });

        // Esc: open the pause menu over the watch
        _display displayAddEventHandler ["KeyDown", {
            params ["_display", "_dik"];
            if (_dik != 1) exitWith { false };
            _display spawn {
                disableSerialization;
                (findDisplay 46) createDisplay "RscDisplayInterrupt";
            };
            true
        }];
    };

    case "onUnload": {
        _args params ["_display"];
        showHUD (_display getVariable [QGVAR(shownHud), [true, true, true, true, true, true, true, true]]);
    };
};

#include "..\..\script_component.hpp"

/*
* Author: Zorn
* function to black in/out watch screen
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['watch_display', true] call ron_core_fnc_sog_watch;
*
* Public: No
*/


params [ "_mode", "_args"];

switch (_mode) do {
    case "watch_display": {
        _args params [ ["_enable", false, [false] ] ];

        // close exactly the watch we opened - closeDialog would close whatever dialog is on top
        private _closeWatch = {
            private _display = uiNamespace getVariable [QGVAR(watchDisplay), displayNull];
            if (!isNull _display) then { _display closeDisplay 1 };
            uiNamespace setVariable [QGVAR(watchDisplay), displayNull];
        };

        switch (_enable) do {
            case true:  {
                call _closeWatch; // a watch left over from an earlier RON

                // on top of displays of other mods, so nothing covers it
                private _display = createDialog ["RscDisplaySOGWatch", true];
                uiNamespace setVariable [QGVAR(watchDisplay), _display];

                private _background = uiNamespace getVariable ["RscDisplaySOGWatch_background", controlNull];
                _background ctrlSetFade 1;
                _background ctrlCommit 0;

                // safety net: close this watch on the client even if the server's close event never arrives
                [{
                    if (!isNull _this) then { _this closeDisplay 1 };
                }, _display, 70] call CBA_fnc_waitAndExecute;
            };
            case false: {
                call _closeWatch;
            };
        };
    };
    case "watch_fade": {
        _args params [ "_transition", ["_target", "OVERLAY", [""]], ["_duration", 5, [0]] ];

        private _value = switch (_transition) do {
            case "TOBLACK": { 0 };
            case "FROMBLACK": { 1 };
            default { 1 };
        };

        private _ctrl = switch (_target) do {
            case "OVERLAY": { uiNamespace getVariable ["RscDisplaySOGWatch_overlay", controlNull]; };
            case "BACKGROUND": { uiNamespace getVariable ["RscDisplaySOGWatch_background", controlNull]; };
        };

        _ctrl ctrlSetFade _value;
        _ctrl ctrlCommit _duration;

    };
};


#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to initialize the suppression handler for players
*
* The "Suppressed" event only fires where the unit is local, so every client adds it to its own player unit
* and reports to the server. The server keeps the time of the last suppression and broadcasts
* QPVAR(condition_inContact), which fn_canRON reads on the client.
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* [] call ron_core_fnc_suppressionHandler
*
* Public: No
*/

if (isServer) then {

    // Define GVAR on Mission Start
    missionNamespace setVariable [QPVAR(suppress_lastSuppressed), -1 * SET(suppress_supressed_cooldown)];

    // A client reports that its player got suppressed - the server's own time is used
    [QGVAR(EH_suppressed), {
        missionNamespace setVariable [QPVAR(suppress_lastSuppressed), CBA_missionTime];
    }] call CBA_fnc_addEventHandler;

    // Broadcast updated QPVAR(condition_inContact) state only when the state changes
    [{
        private _delta = missionNamespace getVariable [QSET(suppress_supressed_cooldown), 300];
        private _newState = (PVAR(suppress_lastSuppressed) + _delta) > CBA_missionTime;
        private _previousState = missionNamespace getVariable [QPVAR(condition_inContact), false];
        if (_previousState isNotEqualTo _newState) then { missionNamespace setVariable [QPVAR(condition_inContact), _newState, true] };

    }, 5, []] call CBA_fnc_addPerFrameHandler;
};

if (hasInterface) then {

    // Adds the event to the local player unit - again after respawn, team switch or Zeus remote control
    ["unit", {
        params ["_newUnit", "_oldUnit"];

        if (!isNull _oldUnit) then {
            private _oldId = _oldUnit getVariable [QPVAR(suppressHandler), -1];
            if (_oldId >= 0) then {
                _oldUnit removeEventHandler ["Suppressed", _oldId];
                _oldUnit setVariable [QPVAR(suppressHandler), nil];
            };
        };

        if (isNull _newUnit || { _newUnit getVariable [QPVAR(suppressHandler), -1] >= 0 }) exitWith {};

        private _id = _newUnit addEventHandler ["Suppressed", {
            // params ["_unit", "_distance", "_shooter", "_instigator", "_ammoObject", "_ammoClassName", "_ammoConfig"];

            // report at most every 5 seconds - a firefight raises this event many times per second
            if (CBA_missionTime < (missionNamespace getVariable [QGVAR(suppress_lastReport), -10]) + 5) exitWith {};
            missionNamespace setVariable [QGVAR(suppress_lastReport), CBA_missionTime];

            [QGVAR(EH_suppressed), []] call CBA_fnc_serverEvent;
        }];
        _newUnit setVariable [QPVAR(suppressHandler), _id];
    }, true] call CBA_fnc_addPlayerEventHandler;
};

#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call ron_core_fnc_functionname
*
* Public: No
*/


params ["_pos"];

/*
// Condition for the ACE ACTION
// Request can only be made by the SL

// Current Daytime between Sunset and Sunrise
[] call ron_fnc_isNight
*/

private _canRON = true;

// CONDITION CHECK DURING EXECUTION

// Didnt got interrupted recently....
if ( missionNamespace getVariable [QPVAR(suppress_gotInterrupted), false] isEqualTo true ) exitWith { systemChat LRANDOM_MSG(msg_gotInterrupted); false };

// Didnt RON recently....
if ( missionNamespace getVariable [QPVAR(condition_didRONRecently), false] ) then { _canRON = false; systemChat LRANDOM_MSG(msg_didRONRecently) };


// Not in contact (based on suppressed Eventhandler)
if ( missionNamespace getVariable [QPVAR(condition_inContact), false] isEqualTo true ) then { _canRON = false; systemChat LRANDOM_MSG(msg_inContact) };

// No village or town within the location distance setting
if ((nearestLocations [_pos, LOCATION_TYPES, GETSET(interruption_location_distance)]) isNotEqualTo []) then { _canRON = false; systemChat LRANDOM_MSG(msg_nearLocation) };

// Area modules (fn_moduleArea): with any allowed area, RON only inside one of them - never inside a forbidden area
private _allowedAreas = missionNamespace getVariable [QPVAR(areas_allowed), []];
if (_allowedAreas isNotEqualTo [] && { _allowedAreas findIf { _pos inArea _x } == -1 }) then { _canRON = false; systemChat LRANDOM_MSG(msg_outsideAllowedArea) };
if ((missionNamespace getVariable [QPVAR(areas_forbidden), []]) findIf { _pos inArea _x } > -1) then { _canRON = false; systemChat LRANDOM_MSG(msg_inForbiddenArea) };


// All players need to be within the player distance setting (default 25m) of the RON Site - except dead players, players with Zeus access and players in blacklisted areas
// copy, so the mission's hashmap isn't changed - entries of the legacy API (vn_ron_, before v1.1) are added, the new API wins
private _blacklist_posCheck = +(missionNamespace getVariable [QPVAR(api_blacklist_playerDistance), createHashMap]);
_blacklist_posCheck merge [missionNamespace getVariable ["vn_ron_blacklist_playerDistance", createHashMap], false];

// "GROUP": only the players of the requester's group have to be close - fn_canRON runs on the requester's client
private _allPlayers = [call BIS_fnc_listPlayers, units group player] select (GETSET(condition_playerCheck) == "GROUP");
_allPlayers = _allPlayers select { isPlayer _x && { alive _x } && { isNull getAssignedCuratorLogic _x } };
{
    private _markerName = _x;
    private _radius = _y;
    _allPlayers = _allPlayers select { _x distance2D (getMarkerPos _markerName) > _radius };
} forEach _blacklist_posCheck;

// players inside an "Ignore Players" area module don't count
private _ignoreAreas = missionNamespace getVariable [QPVAR(areas_ignorePlayers), []];
_allPlayers = _allPlayers select { private _player = _x; _ignoreAreas findIf { _player inArea _x } == -1 };

_allPlayers = _allPlayers select { (_x distance2D _pos) > GETSET(condition_playerDistance) };

if (_allPlayers isNotEqualTo []) then {
    _canRON = false;
    systemChat format [LRANDOM_MSG(msg_playersTooFar), _allPlayers apply { name _x } joinString ", "];
};

// Check for enemies nearby
if ( ([_pos, ENEMY_SIDES, GETSET(interruption_enemy_inner_radius) ] call FUNC(nearbyUnits)) isNotEqualTo [] ) then {
    _canRON = false;
    systemChat LRANDOM_MSG(msg_enemiesNearby);
};

if (_canRON) then { systemChat LRANDOM_MSG(msg_starting) };

_canRON

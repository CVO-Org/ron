#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to execute the interruption
*
* Arguments:
*
* Return Value:
* Patrol group, grpNull when none was spawned <GROUP>
*
* Example:
* ['something', player] call ron_core_fnc_functionname
*
* Public: No
*/


params ["_requester"];


/*
private _interruption_type = selectRandom ["ENEMY_PATROL", "NOTHING", "ANIMALS"];

switch (_interruption_type) do {
    case "value": { };
};

*/


// no enemy side selected in the CBA settings - nothing to spawn
if (PVAR(interruption_enemy_sides) isEqualTo []) exitWith { WARNING("Interruption skipped - no enemy side selected in the CBA settings"); grpNull };

private _side = selectRandom PVAR(interruption_enemy_sides);

// only classnames of the loaded mods - the default ones need S.O.G. Prairie Fire
private _classNames = PVAR(interruption_enemy_classes) select { isClass (configFile >> "CfgVehicles" >> _x) };
if (_classNames isEqualTo []) then {
    WARNING_1("None of the interruption classnames exist - using vanilla soldiers of side %1. Set them in the CBA settings.",_side);
    _classNames = switch (_side) do {
        case west:        { ["B_Soldier_F", "B_Soldier_AR_F", "B_Soldier_GL_F", "B_medic_F"] };
        case independent: { ["I_soldier_F", "I_Soldier_AR_F", "I_Soldier_GL_F", "I_medic_F"] };
        default           { ["O_Soldier_F", "O_Soldier_AR_F", "O_Soldier_GL_F", "O_medic_F"] };
    };
};
PVAR(interruption_enemy_size) params ["_size_min", "_size_max"];
private _size = ceil random _size_max max _size_min;

private _ronPosition = getPos _requester;

private _enemy_direction = ceil random 360;
private _enemy_distance = linearConversion [0,1,random 1, 150, 350];

private _destination_direction = (_enemy_direction + 180) mod 360;
private _destination_distance = linearConversion [0,1,random 1, 500, 3000];

private _waypoint_direction = (_enemy_direction + selectRandom [-90, 90]) mod 360;
private _waypoint_distance = linearConversion [0,1,random 1, 10, 50];

private _pos_enemy_Spawn = _ronPosition getPos [_enemy_distance, _enemy_direction];
private _pos_waypoint =    _ronPosition getPos [_waypoint_distance, _waypoint_direction];
private _pos_destination = _ronPosition getPos [_destination_distance, _destination_direction];


private _classes = [];
for "_i" from 1 to _size do {
    _classes pushBack selectRandom _classNames;
};


// https://community.bistudio.com/wiki/BIS_fnc_spawnGroup
private _grp = [
    _pos_enemy_Spawn,
    _side,
    _classes,
    [],
    [],
    [0.0, 0.25]
] call BIS_fnc_spawnGroup;

_grp deleteGroupWhenEmpty true;

private _wp1 = _grp addWaypoint [_pos_waypoint, 50];
_wp1 setWaypointBehaviour selectRandom ["SAFE","AWARE"];

private _wp2 = _grp addWaypoint [_pos_destination, 50];

// then on to the nearest village - without one, the patrol stays at its destination
private _location = nearestLocation [_pos_destination, PVAR(interruption_location_types)];
if (!isNull _location) then {
    private _wp3 = _grp addWaypoint [locationPosition _location, 100];
    _wp3 setWaypointLoiterRadius 200;
    _wp3 setWaypointLoiterType selectRandom ["CIRCLE", "CIRCLE_L"];
};

// cleanup: once the patrol is 10 minutes old and no player is within 1 km, it's deleted
[{
    params ["_args", "_handle"];
    _args params ["_grp", "_spawnTime"];

    if (isNull _grp || { units _grp isEqualTo [] }) exitWith { _handle call CBA_fnc_removePerFrameHandler };
    if (CBA_missionTime < _spawnTime + 600) exitWith {};

    private _units = units _grp;
    if (allPlayers findIf { private _player = _x; _units findIf { _x distance2D _player < 1000 } > -1 } > -1) exitWith {};

    { deleteVehicle _x } forEach _units;
    _handle call CBA_fnc_removePerFrameHandler;
}, 30, [_grp, CBA_missionTime]] call CBA_fnc_addPerFrameHandler;

_grp


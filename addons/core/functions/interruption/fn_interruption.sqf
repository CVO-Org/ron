#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Executes an interruption. The type is picked by the weights in the CBA settings:
* - PATROL: an enemy patrol walks past the camp, then on to the nearest village
* - ALARM:  a false alarm - the watch post wakes everyone, but nobody is there
* - ATTACK: a probing attack - the patrol moves on the camp, ready for combat
*
* Arguments:
* 0: Requester <OBJECT>
*
* Return Value:
* [Patrol group (grpNull when none was spawned), type] <ARRAY>
*
* Example:
* [player] call ron_core_fnc_interruption
*
* Public: No
*/

params ["_requester"];

private _weights = [SET(interruption_weight_patrol), SET(interruption_weight_alarm), SET(interruption_weight_attack)];
private _type = if (_weights isEqualTo [0, 0, 0]) then { "PATROL" } else { ["PATROL", "ALARM", "ATTACK"] selectRandomWeighted _weights };

if (_type == "ALARM") exitWith { [grpNull, "ALARM"] };

// no enemy side selected in the CBA settings - nothing to spawn
if (PVAR(interruption_enemy_sides) isEqualTo []) exitWith { WARNING("Interruption without patrol - no enemy side selected in the CBA settings"); [grpNull, "ALARM"] };

private _ronPosition = getPos _requester;
private _side = selectRandom PVAR(interruption_enemy_sides);
private _classNames = [];

// "Automatic": the unit types of the enemies in the mission - nearby first, then anywhere
if (SET(interruption_enemy_source) == "AUTO") then {
    ([_ronPosition, PVAR(interruption_enemy_sides)] call FUNC(getPatrolUnits)) params ["_autoSide", "_autoClasses"];
    if (_autoClasses isNotEqualTo []) then {
        _side = _autoSide;
        _classNames = _autoClasses;
    };
};

// the classname setting - only classnames of the loaded mods, the default ones need S.O.G. Prairie Fire
if (_classNames isEqualTo []) then {
    _classNames = PVAR(interruption_enemy_classes) select { isClass (configFile >> "CfgVehicles" >> _x) };
};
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

private _enemy_direction = ceil random 360;
private _enemy_distance = linearConversion [0,1,random 1, 150, 350];
private _pos_enemy_Spawn = _ronPosition getPos [_enemy_distance, _enemy_direction];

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

if (_type == "ATTACK") then {

    // probing attack: straight on the camp, then search the area
    private _wp1 = _grp addWaypoint [_ronPosition, 30];
    _wp1 setWaypointType "SAD";
    _wp1 setWaypointBehaviour "AWARE";
    _wp1 setWaypointCombatMode "RED";
    _wp1 setWaypointSpeed "NORMAL";

} else {

    // patrol: walks past the camp, then away and on to the nearest village
    private _destination_direction = (_enemy_direction + 180) mod 360;
    private _destination_distance = linearConversion [0,1,random 1, 500, 3000];

    private _waypoint_direction = (_enemy_direction + selectRandom [-90, 90]) mod 360;
    private _waypoint_distance = linearConversion [0,1,random 1, 10, 50];

    private _pos_waypoint =    _ronPosition getPos [_waypoint_distance, _waypoint_direction];
    private _pos_destination = _ronPosition getPos [_destination_distance, _destination_direction];

    private _wp1 = _grp addWaypoint [_pos_waypoint, 50];
    _wp1 setWaypointBehaviour selectRandom ["SAFE","AWARE"];

    _grp addWaypoint [_pos_destination, 50];

    // without a village, the patrol stays at its destination
    private _location = nearestLocation [_pos_destination, PVAR(interruption_location_types)];
    if (!isNull _location) then {
        private _wp3 = _grp addWaypoint [locationPosition _location, 100];
        _wp3 setWaypointLoiterRadius 200;
        _wp3 setWaypointLoiterType selectRandom ["CIRCLE", "CIRCLE_L"];
    };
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

[_grp, _type]

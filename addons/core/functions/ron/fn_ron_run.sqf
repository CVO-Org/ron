#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Runs the RON on the server: time acceleration, transitions on all clients and the time skip.
*
* Arguments:
* 0: Requester <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call ron_core_fnc_ron_run
*
* Public: No
*/

// 0. @0:       Function Call
// 1. @2:       Show Watch
// 1. 6-16:     Accelerate Time
// 1. 15-29:    Transition to Black
// 2. @30:      TimeSkip action - decides if the RON got interrupted
// 3. Not interrupted:
//    31-45:    Transition from Black
//    40-50:    Decelerate Time
//    @60:      Hide Watch
// 3. Interrupted - the players wake up right away, an enemy patrol is close:
//    30-33:    Transition from Black, Decelerate Time
//    @33:      Hide Watch

params ["_requester"];

// two leaders can request at the same time - the client only checks before sending the request
if (!isNil QGVAR(RONinProgress)) exitWith {
    WARNING_1("RON request of %1 ignored - a RON is already in progress",name _requester);
};

missionNamespace setVariable [QGVAR(RONinProgress), true, true];

[QPVAR(started), [_requester, GETSET(timeFrame_Mode)]] call CBA_fnc_globalEvent;

// who sees the transition: everyone ([]), or only the players of the requester's group
GVAR(transitionTargets) = [[], (units group _requester) select { isPlayer _x }] select (GETSET(condition_playerCheck) == "GROUP");

private _previousTimeAcc = timeMultiplier;

private _mode = GETSET(displayMode);
if (isNil "_mode") then { _mode = "DIGITAL" };
// Temp: Default to "DIGITAL" when SOG not loaded.
if (_mode == "WATCH" && { !isClass (configFile >> "CfgPatches" >> "missions_f_vietnam") }) then { _mode = "DIGITAL" };


// ## Phase 1: until the time skip

// Accelerate Time: 1 for dramatic effect, then up to 120 from 6s on
setTimeMultiplier 1;
[ FUNC(gradientTimeAcc), [120, 10], 6 ] call CBA_fnc_waitAndExecute;

// Fade Audio
[FUNC(sendTransition), [ QGVAR(EH_fadeEnvironment),["FADEOUT", 7]], 22] call CBA_fnc_waitAndExecute;

switch (_mode) do {
    case "DIGITAL": {
        [FUNC(sendTransition), [ QGVAR(EH_digital), [ "Ron_RscDigitalClock_layer", true, 2 ] ], 0.1] call CBA_fnc_waitAndExecute;
        [FUNC(sendTransition), [ QGVAR(EH_basic_fade), [   "TOBLACK", 14 ] ], 15] call CBA_fnc_waitAndExecute;
    };
    case "WATCH": {
        [FUNC(sendTransition), [ QGVAR(EH_watch), [ "watch_display", [true]                          ] ],  2] call CBA_fnc_waitAndExecute;
        [FUNC(sendTransition), [ QGVAR(EH_watch), [ "watch_fade",    [  "TOBLACK", "BACKGROUND", 10] ] ],  5] call CBA_fnc_waitAndExecute;
        [FUNC(sendTransition), [ QGVAR(EH_watch), [ "watch_fade",    [  "TOBLACK",    "OVERLAY", 14] ] ], 15] call CBA_fnc_waitAndExecute;
    };
    case "NONE": {
        [FUNC(sendTransition), [ QGVAR(EH_basic_fade), [ "TOBLACK",   14 ] ], 15] call CBA_fnc_waitAndExecute;
    };
};


// ## Phase 2: the time skip, then waking up - slow, or right away when interrupted

[{
    params ["_requester", "_mode", "_previousTimeAcc"];

    private _interrupted = [_requester] call FUNC(timeSkip);

    // end of the RON: a new one can be started, missions get the ron_finished event
    private _finish = {
        params ["_requester", "_interrupted"];
        missionNamespace setVariable [QGVAR(RONinProgress), nil, true];
        [QPVAR(finished), [_requester, _interrupted]] call CBA_fnc_globalEvent;
    };

    // [delay, code, args] relative to now
    private _schedule = if (_interrupted) then {
        [
            [0,  { [1, 2] call FUNC(gradientTimeAcc) }, []],
            [0,  { [QGVAR(EH_fadeEnvironment), ["FADEIN", 2]] call FUNC(sendTransition) }, []],
            [3,  { setTimeMultiplier _this }, _previousTimeAcc],
            [10, _finish, [_requester, _interrupted]]
        ] + (switch (_mode) do {
            case "DIGITAL": {[
                [0, { [QGVAR(EH_basic_fade), ["FROMBLACK", 3]] call FUNC(sendTransition) }, []],
                [1, { [QGVAR(EH_digital), ["Ron_RscDigitalClock_layer", false, 2]] call FUNC(sendTransition) }, []]
            ]};
            case "WATCH": {[
                [0, { [QGVAR(EH_watch), ["watch_fade", ["FROMBLACK", "OVERLAY", 3]]] call FUNC(sendTransition) }, []],
                [3, { [QGVAR(EH_watch), ["watch_display", [false]]] call FUNC(sendTransition) }, []]
            ]};
            case "NONE": {[
                [0, { [QGVAR(EH_basic_fade), ["FROMBLACK", 3]] call FUNC(sendTransition) }, []]
            ]};
            default {[]};
        })
    } else {
        [
            [1,  { [QGVAR(EH_fadeEnvironment), ["FADEIN", 7]] call FUNC(sendTransition) }, []],
            [10, { [1, 10] call FUNC(gradientTimeAcc) }, []],
            [31, { setTimeMultiplier _this }, _previousTimeAcc]
        ] + (switch (_mode) do {
            case "DIGITAL": {[
                [1,  { [QGVAR(EH_basic_fade), ["FROMBLACK", 14]] call FUNC(sendTransition) }, []],
                [28, { [QGVAR(EH_digital), ["Ron_RscDigitalClock_layer", false, 2]] call FUNC(sendTransition) }, []],
                [40, _finish, [_requester, _interrupted]]
            ]};
            case "WATCH": {[
                [1,  { [QGVAR(EH_watch), ["watch_fade", ["FROMBLACK", "OVERLAY", 14]]] call FUNC(sendTransition) }, []],
                [15, { [QGVAR(EH_watch), ["watch_fade", ["FROMBLACK", "BACKGROUND", 10]]] call FUNC(sendTransition) }, []],
                [30, { [QGVAR(EH_watch), ["watch_display", [false]]] call FUNC(sendTransition) }, []],
                [40, _finish, [_requester, _interrupted]]
            ]};
            case "NONE": {[
                [1,  { [QGVAR(EH_basic_fade), ["FROMBLACK", 14]] call FUNC(sendTransition) }, []],
                [10, _finish, [_requester, _interrupted]]
            ]};
            default {[
                [10, _finish, [_requester, _interrupted]]
            ]};
        })
    };

    {
        _x params ["_delay", "_code", "_args"];
        [_code, _args, _delay] call CBA_fnc_waitAndExecute;
    } forEach _schedule;

}, [_requester, _mode, _previousTimeAcc], 30] call CBA_fnc_waitAndExecute;

#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to handle the TimeSkipping
*
* Arguments:
*
* Return Value:
* Interrupted <BOOL>
*
* Example:
* ['something', player] call ron_core_fnc_functionname
*
* Public: No
*/

params ["_requester"];


private _timeToSkip = call FUNC(getTimeToSkip);

// check for Interruption?
private _interrupted = [_requester] call FUNC(interrupt_chance);
private _hint = "";

if (_interrupted) then {
    /* code that happens when they get intterrupted */
    // the wake-up message doesn't tell the type - a few seconds later a second line hints at it
    ([_requester] call FUNC(interruption)) params ["_patrol", "_type"];
    [QPVAR(interrupted), [_requester, _patrol, _type]] call CBA_fnc_globalEvent;

    _hint = RANDOM_MSG(msg_interrupted);

    private _typeMessage = [format ["msg_interruptionType_%1", toLower _type]] call FUNC(randomMessage);
    [CBA_fnc_globalEvent, [QGVAR(EH_hint), [_typeMessage]], 6] call CBA_fnc_waitAndExecute;

    skipTime (_timeToSkip * linearConversion [0,1,random 1, 0.20, 0.70]);

    missionNamespace setVariable [QPVAR(suppress_gotInterrupted), true, true];
    [ { missionNamespace setVariable [QPVAR(suppress_gotInterrupted), false, true]; } , [], 60*5] call CBA_fnc_waitAndExecute;

} else {
    /* code that happens when they dont get interrupted */
    
    _hint = RANDOM_MSG(msg_wakeUp);

    // never skip backwards when the target time is less than 45 minutes away
    skipTime ( 0 max (_timeToSkip - 0.75) );


    if (GETSET(condition_didRONRecently)) then {
        missionNamespace setVariable [QPVAR(condition_didRONRecently), true, true];
        [
            { missionNamespace setVariable [QPVAR(condition_didRONRecently), false, true]; },
            [],
            60 * GETSET(condition_didRonRecently_duration)
        ] call CBA_fnc_waitAndExecute;
    };
};



// when interrupted, the players wake up right away - warn them now
[ CBA_fnc_globalEvent , [QGVAR(EH_hint), [_hint]], [25, 0] select _interrupted ] call CBA_fnc_waitAndExecute;

// If overcast is above a certain value, it will reduce the current overcast over the next 15 minutes
// and only then it will take readjust the overcast to the previous value
if (overcast > 0.5 || {overcastForecast > 0.5}) then {
    [QGVAR(EH_remote), [[], { 15*60 setOvercast 0.25 }] ] call CBA_fnc_serverEvent;
    [ CBA_fnc_serverEvent , [QGVAR(EH_remote), [[], { nextWeatherChange setOvercast random 0.5 }] ], 15*60] call CBA_fnc_waitAndExecute;
};

_interrupted

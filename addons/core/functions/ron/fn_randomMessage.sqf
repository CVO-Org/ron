#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Picks one variant of a chat message at random. Returns the stringtable key, so the server can pick
* and every client localizes it. To add a variant: a stringtable entry, and its key in the list below.
*
* Arguments:
* 0: Message name <STRING>, e.g. "msg_wakeUp"
*
* Return Value:
* Stringtable key <STRING>, e.g. "STR_ron_core_msg_wakeUp_3" - "" for an unknown message
*
* Example:
* localize (["msg_wakeUp"] call ron_core_fnc_randomMessage)
*
* Public: No
*/

#define VARIANTS_4(NAME) [QUOTE(NAME), [LSTRING(NAME), LSTRING(DOUBLES(NAME,2)), LSTRING(DOUBLES(NAME,3)), LSTRING(DOUBLES(NAME,4))]]
#define VARIANTS_3(NAME) [QUOTE(NAME), [LSTRING(NAME), LSTRING(DOUBLES(NAME,2)), LSTRING(DOUBLES(NAME,3))]]

params [["_name", "", [""]]];

if (isNil QGVAR(messages)) then {
    GVAR(messages) = createHashMapFromArray [
        // conditions (fn_canRON)
        VARIANTS_4(msg_gotInterrupted),
        VARIANTS_4(msg_didRONRecently),
        VARIANTS_4(msg_inContact),
        VARIANTS_4(msg_nearLocation),
        VARIANTS_4(msg_playersTooFar),
        VARIANTS_4(msg_enemiesNearby),
        VARIANTS_4(msg_starting),
        VARIANTS_4(msg_outsideAllowedArea),
        VARIANTS_4(msg_inForbiddenArea),

        // waking up (fn_timeSkip)
        VARIANTS_4(msg_interrupted),
        VARIANTS_4(msg_wakeUp),

        // a few seconds after an interruption, per type (fn_timeSkip)
        VARIANTS_3(msg_interruptionType_patrol),
        VARIANTS_3(msg_interruptionType_alarm),
        VARIANTS_3(msg_interruptionType_attack)
    ];
};

private _variants = GVAR(messages) getOrDefault [_name, []];
if (_variants isEqualTo []) exitWith {
    WARNING_1("No message variants for %1",_name);
    ""
};

selectRandom _variants

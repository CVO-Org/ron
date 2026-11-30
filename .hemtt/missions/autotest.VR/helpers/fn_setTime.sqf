/*
* Author: Zorn
* Test helper: sets the time of day (hours, e.g. 23.5) on today's date and waits a moment.
*
* Arguments:
* 0: Time of day in hours <NUMBER>
*
* Return Value:
* None
*
* Example:
* [23] call autotest_helper_fnc_setTime;
*
* Public: No
*/

params ["_hour"];

date params ["_year", "_month", "_day"];
setDate [_year, _month, _day, floor _hour, round ((_hour mod 1) * 60)];
uiSleep 0.2;

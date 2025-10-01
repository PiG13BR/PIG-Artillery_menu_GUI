/*
    File: fn_registerCaller.sqf
    Author: PiG13BR - https://github.com/PiG13BR
    Date: 28/07/2025
    Last update: 28/07/2025

    Description:
        Register player to have access to the artillery menu
        [this] call PIG_fnc_registerCaller

    Parameter(s):
        _caller - player [OBJECT, defaults to objNull]
    
    Returns:
        -
*/
params [["_caller", objNull, [objNull]]];

if (!isServer) exitWith {}; // Exit on client
if (isNull _caller) exitWith {["[ARTY MENU] Caller object is null"] call BIS_fnc_error;};
if (!(_caller isKindOf "Man") || {!isPlayer _caller}) exitWith {["[ARTY MENU] Caller object must be human"] call BIS_fnc_error;};

// Allow only one caller
if (isNil "PIG_ARTY_supportCaller") then {PIG_ARTY_supportCaller = _caller};
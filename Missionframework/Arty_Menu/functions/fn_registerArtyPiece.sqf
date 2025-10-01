/*
    File: fn_registerArtillery.sqf
    Author: PiG13BR - https://github.com/PiG13BR
    Date: 27/07/2025
    Last update: 30/09/2025

    Description:
        Register artillery to be called in the artillery menu
        [this] call PIG_fnc_registerArtyPiece

    Parameter(s):
        _arty - artillery piece object [OBJECT, defaults to objNull]
    
    Returns:
        BOOL - true on success
*/

params[["_arty", objNull, [objNull]]];

if (!isServer) exitWith {false}; // Exit on client
if (isNull _arty) exitWith {["[ARTY MENU] Arty object is null"] call BIS_fnc_error; false};
if (getNumber(configFile >> "cfgVehicles" >> typeOf _arty >> "artilleryScanner") < 1) exitWith {["[ARTY MENU] this vehicle is not an artillery piece by configs"] call BIS_fnc_error; false};

if (isNil "PIG_ARTY_supportList") then {PIG_ARTY_supportList = []; publicVariable "PIG_ARTY_supportList";};

PIG_ARTY_supportList pushBack _arty;
publicVariable "PIG_ARTY_supportList";

// Add EH
_arty addEventHandler ["Killed", {
    params ["_unit", "_killer", "_instigator", "_useEffects"];

    PIG_ARTY_supportList deleteAt (PIG_ARTY_supportList find _unit);
    publicVariable "PIG_ARTY_supportList";
    _unit removeEventHandler [_thisEvent, _thisEventHandler];
}];

_arty addEventHandler ["HandleDamage", {
	params ["_unit", "_selection", "_damage", "_source", "_projectile", "_hitPartIndex", "_instigator", "_hitPoint", "_directHit", "_context"];

    if (!canFire _unit) then {
        PIG_ARTY_supportList deleteAt (PIG_ARTY_supportList find _unit);
        publicVariable "PIG_ARTY_supportList";
        _unit removeEventHandler [_thisEvent, _thisEventHandler];
    };
}];

_arty addEventHandler ["GetOut", {
	params ["_vehicle", "_role", "_unit", "_turret", "_isEject"];

    if (count crew _vehicle == 0) then {
        PIG_ARTY_supportList deleteAt (PIG_ARTY_supportList find _unit);
        publicVariable "PIG_ARTY_supportList";
        _unit removeEventHandler [_thisEvent, _thisEventHandler];
    };
}];

true
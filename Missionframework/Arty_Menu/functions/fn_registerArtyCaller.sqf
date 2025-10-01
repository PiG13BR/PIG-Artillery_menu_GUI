/*
    File: fn_addActionCaller.sqf
    Author: PiG13BR - https://github.com/PiG13BR
    Date: 28/07/2025
    Last update: 30/09/2025

    Description:
        Register who is going to have access to the artillery menu
        [this] call PIG_fnc_registerArtyCaller

    Parameter(s):
        _player - player [OBJECT, defaults to objNull]
    
    Returns:
        -
*/
params[["_player", player, [objNull]]];

if (!isServer) exitWith {false};
if (isNull _player) exitWith {["[ARTY MENU] object is null"] call BIS_fnc_error; false};
if (!(_player isKindOf "Man") || {!isPlayer _player}) exitWith {["[ARTY MENU] Caller object must be human"] call BIS_fnc_error;};

_player setVariable ["PIG_ARTY_canCallArtillery", true, true];

true
/*
_player addAction [["<img size='2' image='a3\ui_f\data\gui\cfg\communicationmenu\artillery_ca.paa'/>", "<t size='1.3' color='#8D5C07'>", localize "STR_ARTY_MENU_ACTION","</t>"] joinString "", {
    [] call PIG_fnc_fetchArtyInfo;
    }, nil, 1.5, true, true, "", 
    "isNull (objectParent _this) && 
    leader _this == _this && {
    alive _this
    }" 
];
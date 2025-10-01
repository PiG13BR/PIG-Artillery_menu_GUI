/*
    File: fn_addArtyMenuAction.sqf
    Author: PiG13BR - https://github.com/PiG13BR
    Date: 30/09/2025
    Last update: 30/09/2025

    Description:
        Register artillery to be called in the artillery menu
        [this] call PIG_fnc_registerArtillery

    Parameter(s):
        _player - player who is going to receive the action [OBJECT, defaults to player]
    
    Returns:
        BOOL - true on success
*/
params[["_player", player, [objNull]]];

if !(isClass (configfile >> "CfgPatches" >> "ace_common")) exitWith {["[ARTY MENU] Ace mod required"] call BIS_fnc_error; false};
if (isNull _player) exitWith {["[ARTY MENU] object is null"] call BIS_fnc_error; false};

private _supportAction = [
    "PIG_SUPPORTS_ACE",
    "Support",
    "a3\modules_f_curator\data\portraitradio_ca.paa",   
    {nil},{true},
    // Create children
	{
        params ["_target", "_player", "_params"];
        private _artyAction = [
            "PIG_ARTY_callArty_ACE",
            "Artillery Support", 
            "a3\ui_f\data\gui\cfg\communicationmenu\artillery_ca.paa",
            {
                [_player] call PIG_fnc_manageArtyMenu;
            },
            {
                alive _player && {isNull (objectParent _player)} && {_player getVariable ["PIG_ARTY_canCallArtillery", false]}
            },
            nil,
            ["ACE_SelfActions"] 
        ] call ace_interact_menu_fnc_createAction;

        [[_artyAction, [], _target]] // Required return
    },
	["ACE_SelfActions"]
] call ace_interact_menu_fnc_createAction;


[player, 1, ["ACE_SelfActions"], _supportAction] call ace_interact_menu_fnc_addActionToObject;

true
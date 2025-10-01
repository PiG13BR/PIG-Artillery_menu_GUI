params["_player"];

if (_player getVariable ["PIG_ARTY_canCallArtillery", false]) then {
    // Add action to the player to have access to the arty menu (ACE REQUIRED)
    [_player] call PIG_fnc_addArtyMenuAction;
}
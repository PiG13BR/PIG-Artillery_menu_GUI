/*  
    File: fn_manageArtyMenu.sqf
    Author: PiG13BR - https://github.com/PiG13BR
    Date: 02/07/2024
    Last Update: 01/10/2025

    Description:
        Get all the information about the artillery units to fill the list boxes of the artillery menu
    
    Parameter(s):
        -

    Return(s):
        -
*/

createDialog "PIG_RscArtyMenu";

// Always clear the main list box
lbClear 35210;

// Update the artillery list. Check if the unit is alive and has crew on it.
PIG_ARTY_supportList = PIG_ARTY_supportList select {(alive _x) && (count (fullCrew [_x, "gunner", false]) != 0)};
publicVariable "PIG_ARTY_supportList";

// Check if there are artillery vehicles inside the PIG_ARTY_supportList
if (count PIG_ARTY_supportList == 0) exitWith {
	hint localize "STR_ARTY_AVAILABLE";
};

// Get the name of each artillery in PIG_ARTY_supportList and add to the first list box
{	
	_type = typeOf _x;
	// Filter the list with only artillery units. Those units have "artilleryScanner = 1" under CfgVehicles;
	if ((getNumber(configfile >> "CfgVehicles" >> _type >> "artilleryScanner") > 0)) then {
		private _name = getText(configFile >> "CfgVehicles" >> _type >> "displayName");
		_name = _name + " " + "(" + (groupID (group _x)) + ")"; // Update with the group ID
		lbAdd [35210, _name];
		// Store list box data
		lbSetData [35210, _forEachIndex, _type];
	};

}forEach PIG_ARTY_supportList;

// Artillery position marker
createMarkerLocal ["PIG_ARTY_artyMarker", [99999,99999,0]];
"PIG_ARTY_artyMarker" setMarkerTypeLocal "b_art";
"PIG_ARTY_artyMarker" setMarkerColorLocal "ColorBLUFOR";
"PIG_ARTY_artyMarker" setMarkerSize [1.2, 1.2]; // Make it a little bigger

ctrlEnable [35160, false]; // Disable fire button as default

// Add control event handler to the artillery list box
(displayCtrl 35210) ctrlAddEventHandler ["LBSelChanged",{
	params ["_control", "_lbCurSel", "_lbSelection"];

	// Clear the second list box
	lbClear 35211;

	// Get artillery list box data
	private _arty = lbData [35210,_lbCurSel];

	// Ace ammo handling on
	if (_arty isKindOf "StaticMortar" && {!isNil "ace_mk6mortar_useAmmoHandling"} && {ace_mk6mortar_useAmmoHandling}) exitWith {
    	hintSilent localize "STR_ARTY_AMMO_HANDLING_ERROR"
	};

	// Get the selected artillery object and store it in a variable to be used later
	private _gun = (PIG_ARTY_supportList select {typeOf _x == _arty}) # 0;
	"PIG_ARTY_artyMarker" setMarkerPosLocal (_gun);
	"PIG_ARTY_artyMarker" setMarkerText (getText (configFile >> "CfgVehicles" >> typeOf _gun >> "displayName")) + " " + "(" + (groupId (group _gun)) + ")";
	_control setVariable ["PIG_ARTY_gunSelected", _gun];

	// Get artillery ammo
	private _ammo = getArtilleryAmmo [_gun];

	// Add the name of the available magazines to the second list box
	{
		private _name = getText(configFile >> "CfgMagazines" >> _x >> "displayName");
		lbAdd [35211, _name];
		lbSetData [35211, _forEachIndex,_x];
	}forEach _ammo;
}];

// Add control event handler for the ammo list box
(displayCtrl 35211) ctrlAddEventHandler ["LBSelChanged",{
	params ["_control", "_lbCurSel", "_lbSelection"];

	// Clear the third list box
	lbClear 35212;

	// Get the artillery object from the stored variable
	private _arty = (displayCtrl 35210) getVariable ["PIG_ARTY_gunSelected", objNull];
	if (isNull _arty) exitWith {};

	// Check avaiable magazines and how many rounds per magazine
	private _magArray = magazinesAmmo _arty;
	// Select only rounds left for the selected magazine (The order of the _magArray respects the order of the list box)
	// If some magazine is empty, the array in _magArray will be deleted.
	private _rounds = (_magArray select _lbCurSel) select 1;
	private _allRounds = [];

	// Add how many rounds the player can select for the magazine selected in the second list box. From 1 to the number of rounds.
	for "_i" from 1 to _rounds do {
		lbAdd [35212, str _i];
		_allRounds pushBack _i;
	};
	
	// Store the data to be used later
	{
		lbSetValue [35212, _forEachIndex, _x];
	}forEach _allRounds;

}];

// Add on mouse button down EH for the control map
(displayCtrl 51) ctrlAddEventHandler ["MouseButtonDown", { 
	params ["_displayOrControl", "_button", "_xPos", "_yPos", "_shift", "_ctrl", "_alt"];
	if (_button == 0) then {
		getMousePosition params ["_mouseX", "_mouseY"];
		
		_targetPos = (_displayOrControl ctrlMapScreenToWorld [_mouseX, _mouseY]);
		_displayOrControl setVariable ["PIG_ARTY_fireArtyPos", _targetPos];

		_createMarker = createMarkerLocal ["PIG_ARTY_targetMarker", _targetPos];
		"PIG_ARTY_targetMarker" setMarkerTypeLocal "hd_objective";
		"PIG_ARTY_targetMarker" setMarkerTextLocal (localize "STR_ARTY_MARKER_TARGET");
		"PIG_ARTY_targetMarker" setMarkerPos _targetPos;
	}
}];

// Draw EH fires per frame. Use this to draw lines in the map and check list boxes selections.
(displayCtrl 51) ctrlAddEventHandler ["Draw",{
	params ["_controlOrDisplay"];
	private _pos = _controlOrDisplay getVariable ["PIG_ARTY_fireArtyPos", [0,0,0]];
	if (_pos isEqualTo [0,0,0]) exitWith {};
	private _gun = (displayCtrl 35210) getVariable ["PIG_ARTY_gunSelected", objNull];
	if (isNull _gun) exitWith {};
	private _ranges = [(typeOf _gun), lbData [35211, (lbCurSel 35211)]] call PIG_fnc_getArtilleryRanges;
	_ranges params ["_min", "_max"];
	
	if ((!isNil "_pos") && {!isNull _gun}) then {
		// Draws line from artillery gun to target position
		_controlOrDisplay drawLine [getPos _gun, _pos, [0, 0, 0, 1]];

		// Draws an ellipse that represents min range for the artillery gun
		_controlOrDisplay drawEllipse [
			_gun, _min, _min, 0, [0, 0, 0, 1], ""
		];
		// Draws an ellipse that represents max range for the artillery gun
		_controlOrDisplay drawEllipse [
			_gun, _max, _max, 0, [0, 0, 0, 1], ""
		];
	};

	private _inRange = false;
	// Check range
	if (((_pos distance2d _gun) < _min) || {(_pos distance2d _gun) > _max}) then {
		_inRange = false;
	} else {
		_inRange = true;
	};

	private _listBoxesSel = false;
	// Check list boxes selections
	if ((lbCurSel 35210 == -1) || {lbCurSel 35211 == -1} || {lbCurSel 35212 == -1}) then {
		_listBoxesSel = false;
	} else {
		// All list boxes a value selected
		_listBoxesSel = true;
	};

	// Disable/enable fire button
	if (_inRange && {_listBoxesSel}) then {
		ctrlEnable [35160, true]; // Enable fire button
		(displayCtrl 35160) ctrlSetTooltip "";
	} else {
		ctrlEnable [35160, false]; // Disable fire button
		(displayCtrl 35160) ctrlSetTooltip "Fire Disabled/Not in range";
	};
}];

// Fire button
(displayCtrl 35160) ctrlAddEventHandler ["ButtonClick",{
	params ["_control"];

	// Check if the artillery is selected
	private _indexArty = lbCurSel 35210;
	if (_indexArty == -1) exitWith {hint localize "STR_SELECT_ARTY";};
	// Get the selected artillery object
	private _arty = (displayCtrl 35210) getVariable ["PIG_ARTY_gunSelected", objNull];

	// Check if the ammunition is selected
	private _indexAmmo = lbCurSel 35211;
	if (_indexAmmo == -1) exitWith {hint localize "STR_SELECT_AMMO";};
	// Get the selected artillery ammo
	_ammo = lbData [35211, _indexAmmo]; 

	// Check how many rounds
	private _indexRound = lbCurSel 35212;
	if (_indexRound == -1) exitWith {hint localize "STR_SELECT_ROUNDS";};
	// Get the selected rounds
	_rounds = lbValue [35212,_indexRound];

	// Check if the player clicked on the map
	private _pos = (displayCtrl 51) getVariable ["PIG_ARTY_fireArtyPos", [0,0,0]];
	if (_pos isEqualTo [0,0,0]) exitWith {hint localize "STR_SELECT_POSITION";};
	// Get marker position and it's elevation (Legion)
	_targetPos = getMarkerPos ["PIG_ARTY_targetMarker", true];

	[_arty, _targetPos, _ammo, _rounds] remoteExec ["PIG_fnc_fireArty", 2];

	// Delete the placeholder target marker
	deleteMarkerLocal "PIG_ARTY_targetMarker";

	// Clear pos variable
	(displayCtrl 51) setVariable ["PIG_ARTY_fireArtyPos", nil];
}];

// On Display/Dialog closed
(findDisplay 1000) displayAddEventHandler ["Unload",{
	params ["_display", "_closedChildDisplay", "_exitCode"];

	// Clear variables
	(displayCtrl 51) setVariable ["PIG_ARTY_fireArtyPos", nil];
	(displayCtrl 35210) setVariable ['PIG_ARTY_gunSelected', nil];
	deleteMarkerLocal 'PIG_ARTY_artyMarker'; 
	deleteMarkerLocal 'PIG_ARTY_targetMarker';
}];


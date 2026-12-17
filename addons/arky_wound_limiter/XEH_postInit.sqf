private _woundNames = missionNamespace getVariable ["ace_medical_damage_woundClassNames", []];
private _headVars = _woundNames apply { format ["arky_wl_cap_head_%1", _x] };
private _torsoVars = _woundNames apply { format ["arky_wl_cap_torso_%1", _x] };
private _armVars = _woundNames apply { format ["arky_wl_cap_arms_%1", _x] };
private _legVars = _woundNames apply { format ["arky_wl_cap_legs_%1", _x] };

arky_wl_capVarsByPart = createHashMapFromArray [
    ["head", _headVars],
    ["body", _torsoVars],
    ["leftarm", _armVars],
    ["rightarm", _armVars],
    ["leftleg", _legVars],
    ["rightleg", _legVars]
];

if (!isNil "ace_medical_damage_damageTypeDetails") then {
    arky_wl_origDamageWoundDetails = createHashMap;
    {
        arky_wl_origDamageWoundDetails set [_x, +(_y select 3)];
        _y params ["", "", ["_woundHandlers", [], [[]]]];
        if (count _woundHandlers > 0 && {(_woundHandlers findIf {(_x select 0) isEqualTo "arky_wl_preSnapshot"}) == -1}) then {
            private _newHandlers = [["arky_wl_preSnapshot", arky_wl_fnc_preWoundSnapshot]];
            _newHandlers append _woundHandlers;
            _woundHandlers resize 0;
            _woundHandlers append _newHandlers;
        };
    } forEach ace_medical_damage_damageTypeDetails;
    call arky_wl_fnc_refreshDamageTypes;
};

["ace_medical_injured", {
    if !(missionNamespace getVariable ["arky_wl_enabled", true]) exitWith {};

    params [["_unit", objNull, [objNull]]];
    if (isNull _unit || {!local _unit} || {!alive _unit}) exitWith {};

    if ((missionNamespace getVariable ["arky_wl_targetScope", 0]) == 1 && {!([_unit, false] call ace_common_fnc_isPlayer)}) exitWith {};

    if (_unit getVariable ["arky_wl_pending", false]) exitWith {};
    _unit setVariable ["arky_wl_pending", true];

    [arky_wl_fnc_limitUnitWounds, [_unit]] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addEventHandler;

if !(missionNamespace getVariable ["arky_wl_enabled", true]) exitWith { _this };

params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!local _unit} || {!alive _unit}) exitWith { _this };

if ((missionNamespace getVariable ["arky_wl_targetScope", 0]) == 1 && {!([_unit, false] call ace_common_fnc_isPlayer)}) exitWith { _this };

if (!isNil {_unit getVariable "arky_wl_preSnapshot"}) exitWith { _this };

private _capVarsByPart = missionNamespace getVariable ["arky_wl_capVarsByPart", createHashMap];
if (count _capVarsByPart == 0) exitWith { _this };

private _groupByFamily = (missionNamespace getVariable ["arky_wl_typeGrouping", 0]) == 0;
private _openWounds = _unit getVariable ["ace_medical_openWounds", createHashMap];
private _snapshot = createHashMap;

{
    private _partName = _x;
    private _woundsOnPart = _y;
    if (_woundsOnPart isEqualTo []) then { continue; };

    private _partCapVars = _capVarsByPart getOrDefault [_partName, []];
    if (_partCapVars isEqualTo []) then { continue; };

    private _totals = createHashMap;
    {
        _x params ["_classComplex", "_amountOf"];
        if (_amountOf <= 0.0001) then { continue; };

        private _groupKey = if (_groupByFamily) then { floor (_classComplex / 10) } else { _classComplex };
        _totals set [_groupKey, (_totals getOrDefault [_groupKey, 0]) + _amountOf];
    } forEach _woundsOnPart;

    private _overCap = createHashMap;
    {
        private _woundTypeID = if (_groupByFamily) then { _x } else { floor (_x / 10) };
        private _capVar = _partCapVars param [_woundTypeID, ""];
        private _typeCap = if (_capVar isNotEqualTo "") then { round (missionNamespace getVariable [_capVar, -1]) } else { -1 };
        if (_typeCap > 0 && {_y > _typeCap}) then {
            _overCap set [_x, _y];
        };
    } forEach _totals;

    if (count _overCap > 0) then {
        _snapshot set [_partName, _overCap];
    };
} forEach _openWounds;

_unit setVariable ["arky_wl_preSnapshot", _snapshot];

if !(_unit getVariable ["arky_wl_pending", false]) then {
    _unit setVariable ["arky_wl_pending", true];
    [arky_wl_fnc_limitUnitWounds, [_unit]] call CBA_fnc_execNextFrame;
};

_this

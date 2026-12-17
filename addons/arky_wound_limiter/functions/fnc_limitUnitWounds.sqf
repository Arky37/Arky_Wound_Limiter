params [["_unit", objNull, [objNull]]];
if (isNull _unit) exitWith {};

private _preSnapshot = _unit getVariable ["arky_wl_preSnapshot", createHashMap];
_unit setVariable ["arky_wl_pending", false];
_unit setVariable ["arky_wl_preSnapshot", nil];

if (!local _unit || {!alive _unit} || {!(missionNamespace getVariable ["arky_wl_enabled", true])}) exitWith {};

private _capVarsByPart = missionNamespace getVariable ["arky_wl_capVarsByPart", createHashMap];
if (count _capVarsByPart == 0) exitWith {};

private _groupByFamily = (missionNamespace getVariable ["arky_wl_typeGrouping", 0]) == 0;

private _openWounds = _unit getVariable ["ace_medical_openWounds", createHashMap];
if (count _openWounds == 0) exitWith {};

private _modified = false;

{
    private _partPreCaps = _preSnapshot getOrDefault [_x, createHashMap];
    private _partCapVars = _capVarsByPart getOrDefault [_x, []];
    private _woundsOnPart = _y;
    if (_woundsOnPart isEqualTo [] || {_partCapVars isEqualTo []}) then { continue; };

    private _groups = createHashMap;
    for "_idx" from 0 to (count _woundsOnPart - 1) do {
        private _entry = _woundsOnPart select _idx;
        _entry params ["_classComplex", "_amountOf"];
        if (_amountOf <= 0.0001) then { continue; };

        private _groupKey = if (_groupByFamily) then { floor (_classComplex / 10) } else { _classComplex };
        private _grp = _groups getOrDefault [_groupKey, [0, []], true];
        _grp set [0, (_grp select 0) + _amountOf];
        (_grp select 1) pushBack _idx;
    };

    {
        _y params ["_groupTotal", "_indices"];
        private _woundTypeID = if (_groupByFamily) then { _x } else { floor (_x / 10) };
        private _capVar = _partCapVars param [_woundTypeID, ""];
        private _typeCap = if (_capVar isNotEqualTo "") then { round (missionNamespace getVariable [_capVar, -1]) } else { -1 };
        if (_typeCap < 0) then { continue; };

        private _effectiveCap = if (_typeCap == 0) then { 0 } else { _typeCap max (_partPreCaps getOrDefault [_x, 0]) };
        if (_groupTotal <= _effectiveCap) then { continue; };

        private _excess = _groupTotal - _effectiveCap;
        private _candidates = _indices apply {
            private _e = _woundsOnPart select _x;
            [(_e select 0) mod 10, _e select 2, _e select 3, _x]
        };
        _candidates sort true;

        {
            if (_excess <= 0.0001) then { break; };
            private _idx = _x select 3;
            private _entry = _woundsOnPart select _idx;
            private _amt = _entry select 1;
            if (_amt <= 0.0001) then { continue; };

            private _cut = _amt min _excess;
            private _newAmt = _amt - _cut;
            if (_newAmt <= 0.0001) then {
                _cut = _amt;
                _newAmt = 0;
            };

            _entry set [1, _newAmt];
            _excess = _excess - _cut;
            _modified = true;
        } forEach _candidates;
    } forEach _groups;
} forEach _openWounds;

if (_modified) then {
    _unit setVariable ["ace_medical_openWounds", _openWounds, true];
    [_unit] call ace_medical_status_fnc_updateWoundBloodLoss;
};

private _blockedByPart = createHashMap;
{
    private _blocked = [];
    {
        if (round (missionNamespace getVariable [_x, -1]) == 0) then {
            _blocked pushBack _forEachIndex;
        };
    } forEach _y;
    if (_blocked isNotEqualTo []) then {
        _blockedByPart set [_x, _blocked];
    };
} forEach _capVarsByPart;

if (count _blockedByPart > 0) then {
    private _bandagedWounds = _unit getVariable ["ace_medical_bandagedWounds", createHashMap];
    if (count _bandagedWounds > 0) then {
        private _bandagedChanged = false;
        {
            private _partBlocked = _blockedByPart getOrDefault [_x, []];
            if (_partBlocked isEqualTo []) then { continue; };
            private _filtered = _y select { !((floor ((_x select 0) / 10)) in _partBlocked) };
            if (count _filtered != count _y) then {
                _bandagedWounds set [_x, _filtered];
                _bandagedChanged = true;
            };
        } forEach _bandagedWounds;
        if (_bandagedChanged) then {
            _unit setVariable ["ace_medical_bandagedWounds", _bandagedWounds, true];
        };
    };

    private _stitchedWounds = _unit getVariable ["ace_medical_stitchedWounds", createHashMap];
    if (count _stitchedWounds > 0) then {
        private _stitchedChanged = false;
        {
            private _partBlocked = _blockedByPart getOrDefault [_x, []];
            if (_partBlocked isEqualTo []) then { continue; };
            private _filtered = _y select { !((floor ((_x select 0) / 10)) in _partBlocked) };
            if (count _filtered != count _y) then {
                _stitchedWounds set [_x, _filtered];
                _stitchedChanged = true;
            };
        } forEach _stitchedWounds;
        if (_stitchedChanged) then {
            _unit setVariable ["ace_medical_stitchedWounds", _stitchedWounds, true];
        };
    };
};

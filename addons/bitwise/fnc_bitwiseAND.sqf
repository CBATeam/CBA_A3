/* ----------------------------------------------------------------------------
Function: CBA_fnc_bitwiseAND

Description:
    Performs a bitwise AND operation between two numbers. 

    * This function converts all inputs into positive integers.
    * This function also sorts the input array. Despite the naming of _min and _max, the input array does not have to be presorted.
    * Values above 2^24 suffer inaccuracy at the hands of the Virtual Reality Engine. Inputs exceeding this value will error.

Parameters:
    _min   -   a number <NUMBER>
    _max   -   another number to compare to the first <NUMBER>

Returns:
    Resulting number on success, -1 otherwise. <NUMBER>

Examples:
    (begin example)
        [55,25] call CBA_fnc_bitwiseAND; // returns 17
        // 55's set bits   = 110111 (32,16,4,2,1)
        // 25's set bits   = 011001 (16,8,1)
        // common set bits = 010001 (16,1)
        // sum of common bits = 17
    (end)

Author:
    Daisy
---------------------------------------------------------------------------- */
#define BITGRAB(num,pow) ((floor (num / pow)) mod 2)

private _input = _this;
_input resize 2;
_input = _input apply {floor abs _x};
_input sort true;
_input params [["_min",0,[0]],["_max",1,[1]]];

if (_min >= 16777216) exitWith {-1}; // precision drop after 2^24

// bits above the highest set bit of _min can not be common. Exact below 2^24, unlike a ln based bit count
private _power = 1;
private _return = 0;

while {_power <= _min} do {
    _return = _return + (_power * (BITGRAB(_max,_power) * BITGRAB(_min,_power)));
    _power = _power * 2;
};

_return

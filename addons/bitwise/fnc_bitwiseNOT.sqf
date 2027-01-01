/* ----------------------------------------------------------------------------
Function: CBA_fnc_bitwiseNOT

Description:
    Performs a bitwise NOT operation on a number. All bits are flipped.
    
    The _numBits argument is limited to numbers greater the number of bits _num already occupies.

    * This function converts all inputs into positive integers.
    * Values above 2^24 suffer inaccuracy at the hands of the Virtual Reality Engine. Inputs exceeding this value will error.

Parameters:
    _num        -   the number to invert <NUMBER>
    _numBits    -   the number of bits this number should occupy (optional) <NUMBER>

Returns:
    Inverted number on success, -1 otherwise. <NUMBER>

Examples:
    (begin example)
        12 call CBA_fnc_bitwiseNOT; // returns 3
        // 12's set bits = 1100 (8,4)
        // flip all bits = 0011 (2,1)
        // sum of bits = 3

        [12,6] call CBA_fnc_bitwiseNOT; // returns 51
        // 12's set bits = 001100 (8,4)
        // flip all bits = 110011 (32,16,2,1)
        // sum of bits = 51
    (end)

Author:
    Daisy
---------------------------------------------------------------------------- */
params [["_num",1,[0]],"_numBits"];

_num = floor abs _num;

// minimal number of bits to represent _num (exact, unlike a float logarithm), stops at 25 for oversized inputs
private _bitCount = 1;
while {_bitCount <= 24 && {2^_bitCount <= _num}} do {_bitCount = _bitCount + 1};
if (!isNil "_numBits" && {_numBits isEqualType 0 && {_numBits > _bitCount}}) then {_bitCount = floor abs _numBits};
if (_bitCount > 24) exitWith {-1};

(2^_bitCount)-1-_num

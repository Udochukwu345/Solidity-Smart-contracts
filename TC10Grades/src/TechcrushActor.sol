// license 
// version 
// contract
// import
// data types
    // mapping 
    // unint etc
// modifier
// errors
// require
// events
// recieive and fallback functions
// funtion

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;


contract TechcrushActors {
    address public techCrushORG;

    error wrongOrgCaller();
    error wrongTutor();
    error tutorAdded();
    error tutorRemoved();
    error wrongScore();
    error zeroAddress();

    address[] public arr_tutors; // list of current tutors
    mapping(address => bool) public m_tutors;

    event TutorAdded(address indexed tutor);
    event TutorRemoved(address indexed tutor);

    constructor() {
        techCrushORG = msg.sender; // the deployer is the organiser
    }

    modifier onlyOrg() {
        if (msg.sender != techCrushORG) revert wrongOrgCaller();
        _;
    }

    function addTutors(address _tutorAccount) public onlyOrg {
        // CHECKS
        if (_tutorAccount == address(0)) revert zeroAddress();
        if (m_tutors[_tutorAccount]) revert tutorAdded();
        // EFFECTS
        m_tutors[_tutorAccount] = true;
        arr_tutors.push(_tutorAccount);
        emit TutorAdded(_tutorAccount);
    }

    function removeTutor(address _tutorAccount) public onlyOrg {
        // CHECKS
        if (!m_tutors[_tutorAccount]) revert tutorRemoved();
        // EFFECTS
        m_tutors[_tutorAccount] = false;
        // swap with the last entry, then pop
        uint256 length = arr_tutors.length;
        for (uint256 i = 0; i < length; i++) {
            if (arr_tutors[i] == _tutorAccount) {
                arr_tutors[i] = arr_tutors[length - 1];
                arr_tutors.pop();
                break;
            }
        }
        emit TutorRemoved(_tutorAccount);
    }

    function getTutors() public view returns (address[] memory) {
        return arr_tutors;
    }
}
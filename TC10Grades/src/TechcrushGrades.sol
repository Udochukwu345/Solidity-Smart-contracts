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


// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {TechcrushActors} from "./TechcrushActor.sol";

contract TechcrushGrades is TechcrushActors {
    error StudentCreatedAlready();
    error StudentNotFound();
    error WrongFee();
    error NotTreasurer();
    error TransferFailed();

    struct Student {
        string name;
        address student;
        uint256 score;
        bool hasPassed;
        bool studentCreated;
    }

    uint256 public constant REGISTRATION_FEE = 2 ether;
    uint256 public constant PASS_MARK = 65;

    uint256 public gradingFunds;
    address public immutable i_treasurer; // the deployer, who can withdraw fees

    mapping(address => Student) private studentFiles;

    event StudentRegistered(address indexed student, string name);
    event ScoreRecorded(address indexed student, uint256 score, bool hasPassed);
    event FundsWithdrawn(address indexed to, uint256 amount);
    event StudentNameUpdated(address indexed student, string newName);

    constructor() {
        i_treasurer = msg.sender;
    }

    function createStudent(string memory _name, address _studentAccount) public payable {
        // CHECKS
        if (studentFiles[_studentAccount].studentCreated) revert StudentCreatedAlready();
        if (msg.value != REGISTRATION_FEE) revert WrongFee();

        // EFFECTS
        studentFiles[_studentAccount] = Student({
            name: _name,
            student: _studentAccount,
            score: 0,
            hasPassed: false,
            studentCreated: true
        });
        gradingFunds += msg.value;

        emit StudentRegistered(_studentAccount, _name);
    }

    /// @notice Used by a tutor to record a student's score (1 to 100).
    /// @dev The last argument (hasPassed) is kept for the original signature but ignored:
    ///      the pass status is worked out from the score.
    function recordStudentScores(
        string memory _name,
        address _studentAccount,
        uint256 _score,
        bool /* _hasPassed */
    ) public {
        // CHECKS
        if (!m_tutors[msg.sender]) revert wrongTutor();
        // only registered (therefore paid) students can be graded
        if (!studentFiles[_studentAccount].studentCreated) revert StudentNotFound();
        if (_score == 0 || _score > 100) revert wrongScore();

        // EFFECTS
        bool passed = _score > PASS_MARK; // above 65 passes
        studentFiles[_studentAccount].name = _name;
        studentFiles[_studentAccount].score = _score;
        studentFiles[_studentAccount].hasPassed = passed;

        emit ScoreRecorded(_studentAccount, _score, passed);
    }

    /// @notice A student views their own grade.
    function viewGrade() public view returns (uint256 scores, bool hasPassed) {
        Student storage file = studentFiles[msg.sender];
        if (!file.studentCreated) revert StudentNotFound();
        return (file.score, file.hasPassed);
    }

    /// @notice A tutor views any student's file.
    function getStudent(address _studentAccount) public view returns (Student memory) {
        if (!m_tutors[msg.sender]) revert wrongTutor();
        if (!studentFiles[_studentAccount].studentCreated) revert StudentNotFound();
        return studentFiles[_studentAccount];
    }

    /// @notice A tutor corrects a registered student's name.
    function updateStudentName(address _studentAccount, string memory _newName) public {
        // CHECKS
        if (!m_tutors[msg.sender]) revert wrongTutor();
        if (!studentFiles[_studentAccount].studentCreated) revert StudentNotFound();
        // EFFECTS
        studentFiles[_studentAccount].name = _newName;
        emit StudentNameUpdated(_studentAccount, _newName);
    }

    /// @notice The deployer withdraws the collected fees.
    function withdrawFunds() public {
        // CHECKS
        if (msg.sender != i_treasurer) revert NotTreasurer();
        // EFFECTS
        uint256 amount = gradingFunds;
        gradingFunds = 0;
        emit FundsWithdrawn(msg.sender, amount);
        // INTERACTIONS
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        if (!ok) revert TransferFailed();
    }

    function doAdd(uint256 x, uint256 y) public pure returns (uint256) {
        return x + y;
    }
}

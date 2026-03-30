// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract EVotingSystem {
    address public commission;
    bool public votingActive;
    bool public winnerDeclared;
    uint public winnerId;

    struct Candidate {
        string name;
        uint voteCount;
        bool exists;
    }

    mapping(uint => Candidate) public candidates;
    mapping(address => bool) public isVoter;
    mapping(address => bool) public hasVoted;

    uint public candidateCount;
    uint public voterCount;

    constructor(
        string[3] memory _candidateNames,
        address[10] memory _voterAddresses
    ) {
        commission = msg.sender;

        // Add 3 candidates
        for (uint i = 0; i < 3; i++) {
            candidateCount++;
            candidates[candidateCount] = Candidate(_candidateNames[i], 0, true);
        }

        // Register 10 voters
        for (uint i = 0; i < 10; i++) {
            isVoter[_voterAddresses[i]] = true;
            voterCount++;
        }
    }

    // Add candidate (only commission, before voting)
    function addCandidate(string memory _name) public {
        require(msg.sender == commission, "Only commission");
        require(!votingActive, "Voting started");
        require(candidateCount < 3, "Max 3 candidates");

        candidateCount++;
        candidates[candidateCount] = Candidate(_name, 0, true);
    }

    // Delete candidate (only commission, before voting)
    function deleteCandidate(uint _candidateId) public {
        require(msg.sender == commission, "Only commission");
        require(!votingActive, "Voting started");
        require(candidates[_candidateId].exists, "Candidate not found");

        delete candidates[_candidateId];
        candidateCount--;
    }

    // Register voter (only commission, before voting)
    function registerVoter(address _voter) public {
        require(msg.sender == commission, "Only commission");
        require(!votingActive, "Voting started");
        require(voterCount < 10, "Max 10 voters");
        require(!isVoter[_voter], "Already registered");

        isVoter[_voter] = true;
        voterCount++;
    }

    // Remove voter (only commission, before voting)
    function removeVoter(address _voter) public {
        require(msg.sender == commission, "Only commission");
        require(!votingActive, "Voting started");
        require(isVoter[_voter], "Voter not found");

        isVoter[_voter] = false;
        voterCount--;
    }

    // Start voting (only commission)
    function startVoting() public {
        require(msg.sender == commission, "Only commission");
        require(candidateCount == 3, "Must have exactly 3 candidates");
        require(voterCount == 10, "Must have exactly 10 voters");
        votingActive = true;
    }

    // Vote for a candidate (voters vote themselves)
    function vote(uint _candidateId) public {
        require(votingActive, "Voting not active");
        require(isVoter[msg.sender], "Not registered voter");
        require(!hasVoted[msg.sender], "Already voted");
        require(_candidateId > 0 && _candidateId <= 3, "Invalid candidate");
        require(candidates[_candidateId].exists, "Candidate not found");

        hasVoted[msg.sender] = true;
        candidates[_candidateId].voteCount++;
    }

    // End voting (only commission)
    function endVoting() public {
        require(msg.sender == commission, "Only commission");
        require(votingActive, "Voting not active");
        votingActive = false;
    }

    // Declare winner (only commission, after voting ends)
    function declareWinner() public {
        require(msg.sender == commission, "Only commission");
        require(!votingActive, "Voting still active");
        require(!winnerDeclared, "Winner already declared");

        uint winningVotes = 0;
        uint winningId = 0;

        for (uint i = 1; i <= 3; i++) {
            if (candidates[i].exists && candidates[i].voteCount > winningVotes) {
                winningVotes = candidates[i].voteCount;
                winningId = i;
            }
        }

        winnerId = winningId;
        winnerDeclared = true;
    }

    // Get winner details
    function getWinner() public view returns (string memory winnerName, uint winnerVotes) {
        require(winnerDeclared, "Winner not declared yet");
        return (candidates[winnerId].name, candidates[winnerId].voteCount);
    }

    // Get total votes cast
    function getTotalVotes() public view returns (uint) {
        uint total = 0;
        for (uint i = 1; i <= 3; i++) {
            if (candidates[i].exists) {
                total += candidates[i].voteCount;
            }
        }
        return total;
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title SimpleVotingContract
 * @dev A basic voting system with candidate registration and vote counting
 * @author Simple Voting Contract Team
 */
contract SimpleVotingContract {
    
    // Structure to store candidate information
    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
        bool exists;
    }
    
    // State variables
    address public owner;
    uint256 public candidateCount;
    uint256 public totalVotes;
    bool public votingActive;
    
    // Mappings
    mapping(uint256 => Candidate) public candidates;
    mapping(address => bool) public hasVoted;
    
    // Events
    event CandidateRegistered(uint256 indexed candidateId, string name);
    event VoteCasted(uint256 indexed candidateId, address indexed voter);
    event VotingStatusChanged(bool status);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }
    
    modifier votingIsActive() {
        require(votingActive, "Voting is not active");
        _;
    }
    
    modifier hasNotVoted() {
        require(!hasVoted[msg.sender], "You have already voted");
        _;
    }
    
    modifier validCandidate(uint256 _candidateId) {
        require(_candidateId > 0 && _candidateId <= candidateCount, "Invalid candidate ID");
        require(candidates[_candidateId].exists, "Candidate does not exist");
        _;
    }
    
    /**
     * @dev Constructor sets the owner and initializes voting as inactive
     */
    constructor() {
        owner = msg.sender;
        candidateCount = 0;
        totalVotes = 0;
        votingActive = false;
    }
    
    /**
     * @dev Core Function 1: Register a new candidate
     * @param _name The name of the candidate to register
     */
    function registerCandidate(string memory _name) public onlyOwner {
        require(bytes(_name).length > 0, "Candidate name cannot be empty");
        
        candidateCount++;
        candidates[candidateCount] = Candidate({
            id: candidateCount,
            name: _name,
            voteCount: 0,
            exists: true
        });
        
        emit CandidateRegistered(candidateCount, _name);
    }
    
    /**
     * @dev Core Function 2: Cast a vote for a candidate
     * @param _candidateId The ID of the candidate to vote for
     */
    function vote(uint256 _candidateId) public 
        votingIsActive 
        hasNotVoted 
        validCandidate(_candidateId) 
    {
        // Mark voter as having voted
        hasVoted[msg.sender] = true;
        
        // Increment candidate's vote count
        candidates[_candidateId].voteCount++;
        
        // Increment total votes
        totalVotes++;
        
        emit VoteCasted(_candidateId, msg.sender);
    }
    
    /**
     * @dev Core Function 3: Get voting results and winner
     * @return winnerName The name of the winning candidate
     * @return winnerVotes The number of votes the winner received
     * @return winnerExists Whether a winner exists (tie handling)
     */
    function getResults() public view returns (
        string memory winnerName, 
        uint256 winnerVotes, 
        bool winnerExists
    ) {
        require(candidateCount > 0, "No candidates registered");
        
        uint256 winningVoteCount = 0;
        uint256 winnerId = 0;
        bool tie = false;
        
        // Find candidate with most votes
        for (uint256 i = 1; i <= candidateCount; i++) {
            if (candidates[i].voteCount > winningVoteCount) {
                winningVoteCount = candidates[i].voteCount;
                winnerId = i;
                tie = false;
            } else if (candidates[i].voteCount == winningVoteCount && winningVoteCount > 0) {
                tie = true;
            }
        }
        
        if (winnerId > 0 && !tie) {
            return (candidates[winnerId].name, winningVoteCount, true);
        } else {
            return ("No clear winner", winningVoteCount, false);
        }
    }
    
    /**
     * @dev Toggle voting status (start/stop voting)
     */
    function toggleVoting() public onlyOwner {
        votingActive = !votingActive;
        emit VotingStatusChanged(votingActive);
    }
    
    /**
     * @dev Get candidate information by ID
     * @param _candidateId The ID of the candidate
     * @return name The candidate's name
     * @return voteCount The candidate's current vote count
     */
    function getCandidate(uint256 _candidateId) public view 
        validCandidate(_candidateId) 
        returns (string memory name, uint256 voteCount) 
    {
        return (candidates[_candidateId].name, candidates[_candidateId].voteCount);
    }
    
    /**
     * @dev Get all candidates with their vote counts
     * @return candidateNames Array of candidate names
     * @return voteCounts Array of corresponding vote counts
     */
    function getAllCandidates() public view returns (
        string[] memory candidateNames, 
        uint256[] memory voteCounts
    ) {
        candidateNames = new string[](candidateCount);
        voteCounts = new uint256[](candidateCount);
        
        for (uint256 i = 1; i <= candidateCount; i++) {
            candidateNames[i - 1] = candidates[i].name;
            voteCounts[i - 1] = candidates[i].voteCount;
        }
        
        return (candidateNames, voteCounts);
    }
    
    /**
     * @dev Reset the voting system (only owner)
     * Note: This is a destructive operation
     */
    function resetVoting() public onlyOwner {
        // Reset all candidates
        for (uint256 i = 1; i <= candidateCount; i++) {
            delete candidates[i];
        }
        
        candidateCount = 0;
        totalVotes = 0;
        votingActive = false;
        
        // Note: hasVoted mapping cannot be reset efficiently
        // In production, consider using a different approach
    }
}


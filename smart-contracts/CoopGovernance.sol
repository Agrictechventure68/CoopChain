// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title CoopChain Governance
 * @dev A simple governance contract for cooperatives using $COOP tokens.
 * Members can create proposals and vote using their token balance.
 */
interface ICoopToken {
    function balanceOf(address account) external view returns (uint256);
}

contract Governance {
    struct Proposal {
        uint256 id;
        string description;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 deadline;
        bool executed;
    }

    ICoopToken public coopToken;
    uint256 public proposalCount;
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    event ProposalCreated(uint256 id, string description, uint256 deadline);
    event Voted(uint256 proposalId, address voter, bool support, uint256 weight);
    event Executed(uint256 proposalId, bool passed);

    constructor(address _coopToken) {
        coopToken = ICoopToken(_coopToken);
    }

    /**
     * @dev Create a new proposal.
     * @param _description Short text of what is being proposed.
     * @param _duration Voting duration in seconds.
     */
    function createProposal(string memory _description, uint256 _duration) external {
        proposalCount++;
        proposals[proposalCount] = Proposal({
            id: proposalCount,
            description: _description,
            votesFor: 0,
            votesAgainst: 0,
            deadline: block.timestamp + _duration,
            executed: false
        });

        emit ProposalCreated(proposalCount, _description, block.timestamp + _duration);
    }

    /**
     * @dev Vote on a proposal using $COOP tokens.
     * @param _proposalId Proposal to vote on.
     * @param _support true = support, false = against.
     */
    function vote(uint256 _proposalId, bool _support) external {
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp < proposal.deadline, "Voting ended");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");

        uint256 weight = coopToken.balanceOf(msg.sender);
        require(weight > 0, "No voting power");

        if (_support) {
            proposal.votesFor += weight;
        } else {
            proposal.votesAgainst += weight;
        }

        hasVoted[_proposalId][msg.sender] = true;
        emit Voted(_proposalId, msg.sender, _support, weight);
    }

    /**
     * @dev Execute proposal after deadline. Simple majority wins.
     */
    function execute(uint256 _proposalId) external {
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp >= proposal.deadline, "Voting not ended");
        require(!proposal.executed, "Already executed");

        proposal.executed = true;
        bool passed = proposal.votesFor > proposal.votesAgainst;

        emit Executed(_proposalId, passed);
        // In real projects, execution logic (like fund transfers) would go here.
    }
}
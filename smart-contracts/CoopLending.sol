// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * Lending.sol
 * CoopChain Lending Contract
 * 
 * This contract allows cooperative members to borrow funds 
 * against their $COOP tokens or contributions.
 * Repayment terms and penalties can be added later.
 */

contract Lending {
    struct Loan {
        uint256 id;
        address borrower;
        uint256 amount;
        bool repaid;
    }

    mapping(uint256 => Loan) public loans;
    uint256 public loanCount;

    event LoanCreated(uint256 loanId, address borrower, uint256 amount);
    event LoanRepaid(uint256 loanId);

    function requestLoan(uint256 _amount) public {
        loanCount++;
        loans[loanCount] = Loan(loanCount, msg.sender, _amount, false);
        emit LoanCreated(loanCount, msg.sender, _amount);
    }

    function repayLoan(uint256 _loanId) public {
        Loan storage loan = loans[_loanId];
        require(!loan.repaid, "Already repaid");
        require(msg.sender == loan.borrower, "Not borrower");

        loan.repaid = true;
        emit LoanRepaid(_loanId);
    }
}
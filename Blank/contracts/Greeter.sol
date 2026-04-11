// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ============================================================
// ORIGINAL SEED DAPP: Greeter Contract
// Source: https://github.com/tomhirst/solidity-nextjs-starter
// This is the UNMODIFIED seed contract for reference.
// It only stores and retrieves a single greeting string.
// ============================================================

contract Greeter {
    string private greeting;

    constructor(string memory _greeting) {
        greeting = _greeting;
    }

    function greet() public view returns (string memory) {
        return greeting;
    }

    function setGreeting(string memory _greeting) public {
        greeting = _greeting;
    }
}

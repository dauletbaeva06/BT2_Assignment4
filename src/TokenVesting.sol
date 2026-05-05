// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TokenVesting is Ownable {
    IERC20 public token;
    address public teamWallet;
    uint256 public startTime;
    uint256 public constant DURATION = 365 days;
    uint256 public released;

    constructor(address _token, address _teamWallet) Ownable() {
        token = IERC20(_token);
        teamWallet = _teamWallet;
        startTime = block.timestamp;
    }

    function vestedAmount() public view returns (uint256) {
        uint256 balance = token.balanceOf(address(this));
        if (block.timestamp >= startTime + DURATION) {
            return balance;
        }
        return (balance * (block.timestamp - startTime)) / DURATION;
    }

    function release() external onlyOwner {
        uint256 amount = vestedAmount() - released;
        require(amount > 0, "Nothing to release");
        released += amount;
        require(token.transfer(teamWallet, amount), "Transfer failed");
    }
}
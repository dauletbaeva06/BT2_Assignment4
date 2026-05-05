// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";

contract GovernanceToken is ERC20, ERC20Votes {
    uint256 public constant TOTAL_SUPPLY = 100_000_000 ether;

    constructor(
        address teamVesting,
        address treasury,
        address airdrop,
        address liquidity
    )
     ERC20("GovernanceToken", "GOV") ERC20Permit("GovernanceToken") {
        _mint(teamVesting, (TOTAL_SUPPLY * 40) / 100);
        _mint(treasury, (TOTAL_SUPPLY * 30) / 100);
        _mint(airdrop, (TOTAL_SUPPLY * 20) / 100);
        _mint(liquidity, (TOTAL_SUPPLY * 10) / 100);
    }

    function _mint(address to, uint256 amount)
        internal
        override(ERC20, ERC20Votes)
    {
        super._mint(to, amount);
    }

    function _burn(address account, uint256 amount)
        internal
        override(ERC20, ERC20Votes)
    {
        super._burn(account, amount);
    }

    function _afterTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal override(ERC20, ERC20Votes) {
        super._afterTokenTransfer(from, to, amount);
    }
}
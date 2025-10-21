// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "../lib/openzeppelin/token/ERC20/ERC20.sol";
import "../lib/openzeppelin/access/Ownable.sol";

contract MemeCoin is ERC20, Ownable{

    uint8 constant _decimals = 18;

    // TODO: create a _totalSupply of 1000 tokens which have 18 decimal places
    uint256 constant _totalSupply = 1000 * 10**18;

    constructor() ERC20("Meme Coin", "MC") {
        // TODO: mint the _totalSupply of tokens to the owner
        _mint(msg.sender, _totalSupply);
    }
}

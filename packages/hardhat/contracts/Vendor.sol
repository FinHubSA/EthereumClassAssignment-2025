//Do not change the solidity version as it negatively impacts submission grading
pragma solidity ^0.8.2; 
// SPDX-License-Identifier: MIT

import "./MemeCoin.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

// TODO: make the Vendor contract Ownable
contract Vendor is Ownable {
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);

    // NOTE: 1 token = 1 * 10**18 expressed in terms of the lowest units
    uint256 public constant tokensPerEth = 100;

    MemeCoin public memeCoin;

    // TODO: edit the constructor to set the owner's address
    constructor(address tokenAddress, address owner) Ownable(owner) {
        memeCoin = MemeCoin(tokenAddress);
    }

    // TODO: create a payable buyTokens() function
    // NOTE: the purpose of this function is to trade the MC token for the ETH provided by the function called
    function buyTokens() public payable {

        // TODO: check that the msg.value is set
        require(msg.value > 0, "Send ETH to buy tokens");

        // TODO: calculate the amount of tokens buyable
        // NOTE: tokens should be 10**18 i.e. expressed in the lowest unit
        uint256 tokensToBuy = msg.value * tokensPerEth;

        // TODO: check that vendor has enough tokens to sell to msg.sender
        uint256 vendorBalance = memeCoin.balanceOf(address(this));
        require(vendorBalance >= tokensToBuy, "Vendor has insufficient tokens");

        // TODO: transfer the tokens from the vendor to the msg.sender
        bool sent = memeCoin.transfer(msg.sender, tokensToBuy);
        require(sent, "Failed to transfer tokens");

        // TODO: calculate any change left from the MC token purchase and refund any excess
        // Note: In this case, there's no change since we use all ETH sent (tokensPerEth * msg.value)
        // If there was a different pricing model, we'd refund excess ETH here

        // TODO: emit a BuyTokens event
        emit BuyTokens(msg.sender, msg.value, tokensToBuy);
    }

    // TODO: create a withdraw() function that lets the owner withdraw ETH
    // NOTE: make sure only the owner can withdraw
    function withdraw() public onlyOwner {
        // TODO: check that the owner has a balance to withdraw first
        uint256 balance = address(this).balance;
        require(balance > 0, "No ETH to withdraw");

        // TODO: withdraw the total amount to the owner
        (bool sent, ) = owner().call{value: balance}("");
        require(sent, "Failed to withdraw ETH");
    }

    // TODO: create a sellTokens(uint256 _amount) function:
    function sellTokens(uint256 _amount) public {

        // TODO: check that the requested tokens to sell > 0
        require(_amount > 0, "Amount must be greater than zero");

        // TODO: check that the user has enough tokens to do the swap
        uint256 userBalance = memeCoin.balanceOf(msg.sender);
        require(userBalance >= _amount, "Insufficient token balance");

        // TODO: check that the vendor has enough ETH to pay for the tokens
        uint256 ethToTransfer = _amount / tokensPerEth;
        require(address(this).balance >= ethToTransfer, "Vendor has insufficient ETH");

        // TODO: transfer tokens to the vendor and check for success
        bool sent = memeCoin.transferFrom(msg.sender, address(this), _amount);
        require(sent, "Failed to transfer tokens to vendor");

        // TODO: transfer ETH to the seller and check for success
        (bool ethSent, ) = msg.sender.call{value: ethToTransfer}("");
        require(ethSent, "Failed to send ETH");
    }
}

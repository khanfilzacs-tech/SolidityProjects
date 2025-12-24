// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Auction {
    address public seller;
    uint public endTime;

    address public highestBidder;
    uint public highestBid;

    mapping(address => uint) public refunds;

    event NewHighestBid(address bidder, uint amount);
    event AuctionEnded(address winner, uint winningBid);

    constructor(uint _duration) {
        seller = msg.sender;
        endTime = block.timestamp + _duration;
    }

    function bid() external payable {
        require(block.timestamp < endTime, "Auction already ended");
        require(msg.value > highestBid, "Bid too low");

        // refund previous bidder (store it, don't send immediately)
        if (highestBid > 0) {
            refunds[highestBidder] += highestBid;
        }

        highestBidder = msg.sender;
        highestBid = msg.value;

        emit NewHighestBid(msg.sender, msg.value);
    }

    function withdrawRefund() external {
        uint amount = refunds[msg.sender];
        require(amount > 0, "No refund available");

        refunds[msg.sender] = 0; // important to prevent re-entrancy
        payable(msg.sender).transfer(amount);
    }

    function endAuction() external {
        require(block.timestamp >= endTime, "Auction not yet ended");
        require(msg.sender == seller, "Only seller can end the auction");

        emit AuctionEnded(highestBidder, highestBid);

        payable(seller).transfer(highestBid);
    }
}

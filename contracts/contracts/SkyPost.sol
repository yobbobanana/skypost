// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// SkyPost — On-chain forum with USDC tips
contract SkyPost {
    address public owner;
    struct Thread {
        string title; string content;
        address author; uint256 tips;
        uint256 replyCount; uint256 createdAt;
    }
    Thread[] public threads;
    mapping(uint256 => string[]) public replies;
    event ThreadCreated(uint256 indexed id, address author, string title);
    event Replied(uint256 indexed id, address author, uint256 replyIdx);
    event Tipped(uint256 indexed id, address tipper, uint256 amount);
    constructor() { owner = msg.sender; }
    function createThread(string calldata title, string calldata content) external returns (uint256) {
        threads.push(Thread(title, content, msg.sender, 0, 0, block.timestamp));
        emit ThreadCreated(threads.length - 1, msg.sender, title);
        return threads.length - 1;
    }
    function reply(uint256 threadId, string calldata content) external {
        require(threadId < threads.length, "Invalid thread");
        uint256 idx = replies[threadId].length;
        replies[threadId].push(content);
        threads[threadId].replyCount++;
        emit Replied(threadId, msg.sender, idx);
    }
    function tip(uint256 threadId) external payable {
        require(msg.value > 0, "Zero tip");
        require(threadId < threads.length, "Invalid thread");
        threads[threadId].tips += msg.value;
        payable(threads[threadId].author).transfer(msg.value);
        emit Tipped(threadId, msg.sender, msg.value);
    }
    function threadCount() external view returns (uint256) { return threads.length; }
    function getReplies(uint256 threadId) external view returns (string[] memory) { return replies[threadId]; }
}
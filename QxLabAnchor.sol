// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title QxLabAnchor — onchain research-integrity anchor for qx-lab.com
/// @notice The lab anchors a daily SHA-256 of its research ledger (strategy
///         verdicts, forward-test stats). Anyone can later verify the lab
///         never rewrote history. Visitors may co-attest any anchored hash.
contract QxLabAnchor {
    event Anchored(bytes32 indexed hash, string tag, uint256 ts);
    event Attested(address indexed by, bytes32 indexed hash, uint256 ts);

    address public immutable owner;
    mapping(bytes32 => uint256) public anchoredAt; // hash -> first anchor ts
    mapping(string => bytes32) public latest;      // tag  -> latest hash

    constructor() {
        owner = msg.sender;
    }

    function anchor(bytes32 h, string calldata tag) external {
        require(msg.sender == owner, "owner only");
        if (anchoredAt[h] == 0) anchoredAt[h] = block.timestamp;
        latest[tag] = h;
        emit Anchored(h, tag, block.timestamp);
    }

    /// @notice Public attestation — anyone can co-sign an anchored hash.
    function attest(bytes32 h) external {
        require(anchoredAt[h] != 0, "unknown hash");
        emit Attested(msg.sender, h, block.timestamp);
    }
}

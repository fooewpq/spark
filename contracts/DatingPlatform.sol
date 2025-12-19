// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {FHE} from "@fhevm/solidity/lib/FHE.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// dating platform with encrypted profiles
contract DatingPlatform is ZamaEthereumConfig {
    struct Profile {
        address user;
        euint32 age;
        euint32 compatibilityScore;
        string bio;  // plain text bio
        bool active;
    }
    
    struct Match {
        address user1;
        address user2;
        euint32 compatibility;
        bool mutual;
    }
    
    mapping(address => Profile) public profiles;
    mapping(address => mapping(address => Match)) public matches;
    mapping(address => address[]) public likedUsers;
    
    event ProfileCreated(address indexed user);
    event MatchFound(address indexed user1, address indexed user2);
    
    function createProfile(
        euint32 encryptedAge,
        string memory bio
    ) external {
        profiles[msg.sender] = Profile({
            user: msg.sender,
            age: encryptedAge,
            compatibilityScore: FHE.asEuint32(0),
            bio: bio,
            active: true
        });
        emit ProfileCreated(msg.sender);
    }
    
    function likeUser(address user) external {
        require(profiles[user].active, "Profile not active");
        require(user != msg.sender, "Cannot like self");
        
        likedUsers[msg.sender].push(user);
        
        // check for mutual like
        for (uint256 i = 0; i < likedUsers[user].length; i++) {
            if (likedUsers[user][i] == msg.sender) {
                // mutual match!
                matches[msg.sender][user] = Match({
                    user1: msg.sender,
                    user2: user,
                    compatibility: FHE.asEuint32(100),  // placeholder
                    mutual: true
                });
                emit MatchFound(msg.sender, user);
                break;
            }
        }
    }
}


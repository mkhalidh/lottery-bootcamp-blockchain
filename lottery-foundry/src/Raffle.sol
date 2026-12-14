

// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;


import {VRFCoordinatorV2Interface} from "@chainlink/contracts/src/v0.8/interfaces/VRFCoordinatorV2Interface.sol";
import {VRFConsumerBaseV2} from "@chainlink/contracts/src/v0.8/VRFConsumerBaseV2.sol";


// interface VRFCoordinatorV2Interface {
//     function requestRandomWords(
//         bytes32 keyHash,
//         uint64 subId,
//         uint16 minimumRequestConfirmations,
//         uint32 callbackGasLimit,
//         uint32 numWords
//     ) external returns (uint256 requestId);
// }

/**
 * @title A sample Raffle Contract 
 * @author Khalid
 * @notice The contract is for creating a simple raffle
 * @dev This implements Chainlink VRF v2 and Chainlink Keepers
 */
contract Raffle is VRFConsumerBaseV2{

    error Raffle__NotEnoughETHEntered();
    error Raffle__TransferFailed();


    /** State Variables */
    uint16 private constant REQUEST_CONFIRMATIONS = 3;
    // uint256

    // immutable variable is a variable that can only be assigned once during the contract's construction and cannot be modified afterward.
    //  It is used to store values that should remain constant throughout the lifetime of the contract, providing gas efficiency and ensuring that the value remains unchanged after deployment.
    uint256 private immutable i_entranceFee;
    uint256 private immutable  i_interval;
    uint256 private s_lastTimeStamp;
    address payable [] private s_players;
    address private s_recentWinner;

    VRFCoordinatorV2Interface private immutable i_vrfCoordinator;
    bytes32 private immutable i_gasLane;
    uint64 private immutable i_subscriptionId;
    uint32 private immutable i_callbackGasLimit;
    



    /**Events */
    event EnteredRaffle(address indexed player);
    

    constructor(uint256 _entranceFee, 
                uint256 interval, 
                address vrfCoordinatorV2, 
                bytes32 gasLane, 
                uint64 subscriptionId,
                uint32 callbackGasLimit
              ) VRFConsumerBaseV2(vrfCoordinatorV2)
              {
        i_entranceFee = _entranceFee;
        i_interval = interval;
        s_lastTimeStamp = block.timestamp;
        i_vrfCoordinator = VRFCoordinatorV2Interface(vrfCoordinatorV2);
        i_gasLane = gasLane;
        i_subscriptionId = subscriptionId;
        s_lastTimeStamp = block.timestamp;
        i_callbackGasLimit = callbackGasLimit;
    }

    function enterRaffle() public payable {
        // Function logic to enter the raffle

        if(msg.value < i_entranceFee){

            // gas efficient 
            revert Raffle__NotEnoughETHEntered();
        }
        s_players.push(payable(msg.sender));

        // makes migration easier,
        // make frontend "indexing" easier
        // logs 
        emit EnteredRaffle(msg.sender);
    }

// payable meaning that the function can receive Ether when called. In this case, participants can send Ether to enter the raffle. 
    function pickWinner() public  payable{
        // Function logic to pick a winner

        if((block.timestamp - s_lastTimeStamp )> i_interval){
            revert();

           
        } 
        // ChainlinkVrf
         // 1. Request the Random Number Generator (RNG)
            //  2. Get the random number from the RNG / callback function
        uint256 requestId = i_vrfCoordinator.requestRandomWords(
            i_gasLane, // gas lane
            i_subscriptionId, // subscription id
            REQUEST_CONFIRMATIONS, // request confirmations
            i_callbackGasLimit, // callback gas limit
            1 // number of random words
        );
    }



    function fulfillRandomWords(
        uint256 requestId,
        uint256[] memory randomWords
    ) internal override {
            uint256 indexOfWinner = randomWords[0] % s_players.length;
            address payable winner =  s_players[indexOfWinner];
            s_recentWinner = winner;
            (bool success,) = winner.call{value: address(this).balance}("");

            if(!success){
                revert Raffle__TransferFailed();
            }
    }


    /**Getter functions */

    // external view function that returns the entrance fee for the raffle.
    //  It allows external contracts or users to query the entrance fee without modifying the state of the contract.
    function getEntranceFee() external view returns (uint256) {
        return i_entranceFee;
    }
}

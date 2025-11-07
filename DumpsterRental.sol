// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;
///////////////////////////////////////////////////////
//  ____                                             //
// |  _ \   _   _   _ __ ___    _ __     ___   _ __  //
// | | | | | | | | | '_ ` _ \  | '_ \   / _ \ | '__| //
// | |_| | | |_| | | | | | | | | |_) | |  __/ | |    //
// |____/   \__,_| |_| |_| |_| | .__/   \___| |_|    //
//                             |_|                   //
///////////////////////////////////////////////////////

import "@openzeppelin/contracts/utils/Strings.sol"; // Imports OpenZeppelin string library

contract DumpsterRental {
// Variables
    address payable public owner;
    bool public available;
    uint public dailyRate;
    uint public dumpRate;
    address currentRenter;
    address managementWallet;
    event Log(string message);
    
// Constructor
    constructor() {
        owner = payable(msg.sender);
        available = true;
        dailyRate = 5 ether;
        dumpRate = 1 ether;
    }

// Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the contract owner can access this.");
        _;
    }

    modifier notOwnerMgt() {
        require(msg.sender != owner && msg.sender != managementWallet, "The contract owner, or management wallet, is unable to perform this task.");
        _;
    }

    modifier onlyMgt() {
        if (managementWallet == address(0)) {
            require(1 == 2, "No management wallet is set. The owner can set one with the setManagementWallet function.");
        }
        else {
            require(msg.sender == managementWallet, "Only the management wallet can set availability.");
        }
        _;
    }

// Customer Interactions
    function bookDumpster(uint numDays) public payable notOwnerMgt {
        require(available, "We currently have no 30-yard dumpsters available.");

        // Require request be over minimum rental price
        uint minOffer = dailyRate * numDays;
        require(msg.value >= minOffer, string(abi.encodePacked("You must pay full price for the rental. For ", Strings.toString(numDays), " days, you must pay ", Strings.toString((dailyRate / 1e18) * numDays), " ETH.")));

        available = false;
        currentRenter = msg.sender;
        emit Log(string(abi.encodePacked("Dumpster booked for ", Strings.toString(numDays), " days.")));
    }

    function requestDump() public payable notOwnerMgt {
        // Verifying request comes from current renter
        require(!available, "We currently have 30-yard dumpsters available. You don't need to request a dump.");
        require(msg.sender == currentRenter, "Only the current renter can request a dump.");

        // Require request be over dumpRate
        require(msg.value >= dumpRate, string(abi.encodePacked("Not enough ether provided. You must pay full price to request a dump. The dump price is currently ", Strings.toString(dumpRate / 1e18), " ETH.")));
        
        emit Log(string(abi.encodePacked("Dump has been requested.")));
    }

// Management Wallet Functions
    function mgtSetAvailability(bool mgtAvailable) public onlyMgt {
        available = mgtAvailable;
        currentRenter = address(0);
        string memory availabilityText = available ? "available" : "unavailable";
        emit Log(string(abi.encodePacked("Dumpster availability set to ", availabilityText, ".")));
    }

// Owner Functions
    // Commented out for Management wallet functionability
    //function makeDumpsterAvailable() public onlyOwner {
    //    available = true;
    //    currentRenter = address(0);
    //    emit Log(string(abi.encodePacked("Dumpster is now available.")));
    //}

    function setManagementWallet(address newWallet) public onlyOwner {
        address oldWallet = managementWallet;
        managementWallet = newWallet;
        emit Log(string(abi.encodePacked("Management wallet changed to ", managementWallet, "from", oldWallet, ".")));
    }
    
    function updateRentalRate(uint newRate) public onlyOwner {
        dailyRate = newRate * 1 ether;
        emit Log(string(abi.encodePacked("New daily rate is ", Strings.toString(dailyRate), " ETH.")));
    }

    function updateDumpRate(uint newDumpRate) public onlyOwner {
        dumpRate = newDumpRate * 1 ether;
        emit Log(string(abi.encodePacked("New dump rate is ", Strings.toString(dumpRate), " ETH.")));
    }

    function withdrawl(uint amount) public onlyOwner {
        require(address(this).balance > 0,"No funds to withdraw.");
        require((amount * 1 ether) < address(this).balance, "Not enough funds to withdraw requested amount.");

        (bool sent, bytes memory data) = owner.call{value: (amount * 1 ether)}("");
        require(sent, "Failed to send ether to owner.");
        emit Log(string(abi.encodePacked("Withdrawl of ", Strings.toString(amount), " ETH successful.")));
    }

    function transfer(address payable newOwner) public onlyOwner {
        address oldOwner = owner;
        owner = newOwner;
        emit Log(string(abi.encodePacked("Ownership successfully transfered from ", oldOwner, " to ", owner)));
    }

}
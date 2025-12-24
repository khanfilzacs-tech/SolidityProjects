// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DataExample {

    // Function using calldata
    function showNameCalldata(string calldata name) public pure returns (string memory) {
        return name; // Sirf read, change nahi kar sakte
    }

    // Function using memory
    function changeNameMemory(string memory name) public pure returns (string memory) {
        name = string.concat(name, " Khan"); // Data badal diya
        return name; // Badla hua name return karega
    }
}

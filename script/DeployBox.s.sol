// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BoxV1} from "../src/BoxV1.sol";
import {Script, console} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployBoxScript is Script {
    function run() external returns (address) {
        address proxy = deployBox(msg.sender);
        return proxy;
    }

    function deployBox(address owner) public returns (address) {
        vm.startBroadcast();
        BoxV1 boxV1 = new BoxV1();
        ERC1967Proxy proxy = new ERC1967Proxy(address(boxV1), "");
        BoxV1(address(proxy)).initialize(owner);
        vm.stopBroadcast();

        return address(proxy);
    }
}

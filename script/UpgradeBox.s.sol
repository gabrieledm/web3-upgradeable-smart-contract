// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";
import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

contract UpgradeBoxScript is Script {
    function run() external returns (address) {
        address mostRecentDeployedProxy = DevOpsTools.get_most_recent_deployment("ERC1967Proxy", block.chainid);

        vm.startBroadcast();
        BoxV2 boxV2 = new BoxV2();
        vm.stopBroadcast();

        address proxy = upgradeBox(msg.sender, mostRecentDeployedProxy, address(boxV2));

        return address(proxy);
    }

    function upgradeBox(address owner, address proxyAddress, address newImplementation) public returns (address) {
        vm.startBroadcast(owner);
        BoxV1 proxy = BoxV1(proxyAddress);
        proxy.upgradeToAndCall(address(newImplementation), "");
        vm.stopBroadcast();

        return address(proxy);
    }
}

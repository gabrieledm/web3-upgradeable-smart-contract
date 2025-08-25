// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {DeployBoxScript} from "../script/DeployBox.s.sol";
import {UpgradeBoxScript} from "../script/UpgradeBox.s.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";

contract DeployAndUpgradeTest is Test {
    uint256 private constant INITIAL_VERSION = 1;
    uint256 private constant UPGRADED_VERSION = 2;
    uint256 private constant VALUE = 7;

    address private owner;
    DeployBoxScript private deployer;
    UpgradeBoxScript private upgrader;

    address private proxy;

    function setUp() public {
        deployer = new DeployBoxScript();
        upgrader = new UpgradeBoxScript();
        // Right now, point to BoxV1
        proxy = deployer.run();
        owner = BoxV1(proxy).owner();
    }

    function test_boxWorks() public view {
        assertEq(INITIAL_VERSION, BoxV1(proxy).version());
    }

    function test_proxyStartsAsBoxV1() public {
        vm.expectRevert();
        BoxV2(proxy).setValue(VALUE);
    }

    function test_upgrades() public {
        BoxV2 boxV2 = new BoxV2();

        // Alternative way to set the Owner of the proxy
        //        vm.prank(owner);
        //        BoxV1(proxy).transferOwnership(msg.sender);

        // Here the proxy will point to BoxV2
        upgrader.upgradeBox(owner, proxy, address(boxV2));

        assertEq(UPGRADED_VERSION, BoxV2(proxy).version());

        BoxV2(proxy).setValue(VALUE);
        assertEq(VALUE, BoxV2(proxy).getValue());
    }
}

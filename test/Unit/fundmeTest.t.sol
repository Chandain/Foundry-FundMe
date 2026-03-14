//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/Fundme.sol";
import {DeployFundMe} from "../../script/DeployFundme.s.sol";

contract FundmeTest is Test {
    FundMe fundme;

    address USER = makeAddr("user");
    uint VALUE = 1 ether;

    function setUp() external {
        DeployFundMe deployFundme = new DeployFundMe();
        fundme = deployFundme.run();
        vm.deal(USER, VALUE);
    }

    function testexpectedMinimumUsd() public view {
        assertEq(fundme.MINIMUM_USD(), 5e18);
    }

    function testexpectedOwner() public view {
        assertEq(fundme.i_owner(), msg.sender);
    }

  function testPriceFeedVersionIsAccurate() public view {

        if (block.chainid == 11155111) {
            uint256 version = fundme.getVersion();
            assertEq(version, 4);
        } else if (block.chainid == 1) {
            uint256 version = fundme.getVersion();
            assertEq(version, 6);
        }
        else{
            uint256 version = fundme.getVersion();
            assertEq(version, 4);
        }
    }

    modifier funded(){
        vm.prank(USER);
        fundme.fund{value: VALUE}();
        _;      
    }

    function testAddressToFunded() public funded {

        uint amount = fundme.getAddressToAmountFunded(USER);

        assertEq(amount, VALUE);

    }

    function testAddressToArrayFunders() public {
        vm.prank(USER);

        fundme.fund{value: VALUE}();

        address funder = fundme.getFunder(0);

        assertEq(funder, USER);
    }

    function testOnlyOwnerCanWithdraw() public{
        vm.prank(USER);
        fundme.fund{value: VALUE}();

        vm.prank(USER);
        vm.expectRevert();
        fundme.withdraw();
    }

    function testOwner() public view {
        assertEq(fundme.getOwner(), msg.sender);
    }

    function testWithdrawWithOwner() public funded{
        uint ownerStartBalance = fundme.getOwner().balance;
        uint contractStartBalance = address(fundme).balance;

        vm.prank(fundme.getOwner());
        fundme.withdraw();

        uint ownerEndingBalance = fundme.getOwner().balance;
        uint contractEndingBalance = address(fundme).balance;

        assertEq(contractEndingBalance, 0);
        assertEq(ownerStartBalance + contractStartBalance, ownerEndingBalance);
    }

    function testWithdrawFromMultipleFunder() public funded{
        uint160 totalFunders = 10;
        uint160 startIndex = 1;

        for(uint160 x = startIndex; x < totalFunders; x++){
            hoax(address(x), VALUE);
            fundme.fund{value: VALUE}();
        }

        uint ownerStartBalance = fundme.getOwner().balance;
        uint contractStartBalance = address(fundme).balance;

        vm.startPrank(fundme.getOwner());
        fundme.withdraw();
        vm.stopPrank();

        assert(address(fundme).balance == 0);
        assert(ownerStartBalance + contractStartBalance == fundme.getOwner().balance);
    }
}

//SPDX-License-Identifier: MIT
pragma solidity ^ 0.8.24;
import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {FundFundMe,WithdrawFundMe} from "../../script/Interaction.s.sol";
import{DeployFundMe} from "../../script/DeployFundMe.s.sol";
contract InteractionsTest is Test
{
    FundMe fundMe;
    address USER = makeAddr("alice");
    uint constant SEND_VALUE = 10e18;
    uint constant INITIAL_BALANCE = 100 ether;
    uint constant GAS_PRICE = 1;

    function setUp() external{
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.prank(USER);
        vm.deal(USER,INITIAL_BALANCE);
    }
    function testUserCanFundInteraction()public{
        FundFundMe fFundMe = new FundFundMe();
        fFundMe.fundFundMe(address(fundMe));
        WithdrawFundMe wdrawFundMe = new WithdrawFundMe();
        wdrawFundMe.withdrawFundMe(address(fundMe));
        assert(address(fundMe).balance == 0); 
    }

}
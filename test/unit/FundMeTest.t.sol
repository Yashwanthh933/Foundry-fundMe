//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;
import {Test, console} from "forge-std/Test.sol";

import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test
{
        address USER = makeAddr("alice");
        uint constant SEND_VALUE = 10e18;
        uint constant INITIAL_BALANCE = 100 ether;
        uint constant GAS_PRICE = 1;
    FundMe fundMe;
    function setUp() external{
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER,INITIAL_BALANCE);
    }
    function testmsgSenderIsOwner() public view{
        assertEq(fundMe.getOwner(),msg.sender);
    }
    function testMinimumUSD()public view {
        assertEq(fundMe.MINIMUM_USD(),5e18);
    }

    function testGetVersionIsAccuate() public view
    {
        uint version = fundMe.getVersion();
        console.log(version);
        if(block.chainid==11155111)
        {
            assertEq(version,4);
        }
        else if(block.chainid == 1)
        {
            assertEq(version,6);
        }
        else if(block.chainid == 31337)
        {
            assertEq(version,9);
        }

        }
        function testFundFailsWithoutEnoughEth() external{
            vm.expectRevert();
            fundMe.fund();
        }
        function testFundDataStructure()public{
            vm.prank(USER);
            fundMe.fund{value:SEND_VALUE}();
            uint amountFunded = fundMe.getAddressAmountFunded(USER);
            assertEq(amountFunded,SEND_VALUE);
        }
        function testfundersToArrayOfFunders() external{
            vm.prank(USER);
            console.log(USER);
            fundMe.fund{value:SEND_VALUE}();
            address funder = fundMe.getFunder(0);
            console.log(funder);
            assertEq(funder,USER);
        }
        function testWithdrawFailsIfNotOwner()external view {
            assertEq(msg.sender,fundMe.getOwner());
        }
        function testOnlyCanWithdraw() external{
            vm.prank(USER);
            fundMe.fund{value:SEND_VALUE}();
            vm.expectRevert();
            console.log(USER);
            fundMe.withdraw();
        }
        function testWithdrawSingleOwner() external{
            uint startingFundMeBalance = address(fundMe).balance;
            uint startingOwnerBalance = fundMe.getOwner().balance;
            vm.txGasPrice(GAS_PRICE);
            uint initialGas = gasleft();
            vm.prank(fundMe.getOwner());
            fundMe.withdraw();
            uint remainingGas = gasleft();
            uint gasUsed = (initialGas - remainingGas)*tx.gasprice;
            console.log(initialGas);
            console.log(remainingGas);
            console.log(gasUsed);
            uint endingFundMeBalance = address(fundMe).balance;
            uint endingOwnerBalance = address(fundMe.getOwner()).balance;
            assertEq(endingFundMeBalance,0);
            assertEq(endingOwnerBalance,startingFundMeBalance + startingOwnerBalance);
        }
        function testWithdrawMultipleOwner() external 
        {
            uint160 numberOfFunders=10;
            for(uint160 i = 1;i<=numberOfFunders;i++)
            {
                hoax(address(i),SEND_VALUE);
                fundMe.fund{value:SEND_VALUE}();
            }
            uint startingFundMeBalance = address(fundMe).balance;
            uint startingOwnerBalance  = fundMe.getOwner().balance;

            vm.prank(fundMe.getOwner());
            fundMe.withdraw();
            uint endingFundMeBalance = address(fundMe).balance;
            uint endingOwnerBalance = fundMe.getOwner().balance;
            
            assertEq(endingFundMeBalance,0);
            assertEq(endingOwnerBalance,startingOwnerBalance+startingFundMeBalance);    
        }
    }
//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import{DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "src/FundMe.sol";
import{Script,console} from "forge-std/Script.sol";

contract FundFundMe is Script
{
    uint constant SEND_VALUE = 0.01 ether;

    function run() external
    {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("FundMe",block.chainid);
        vm.startBroadcast();
        fundFundMe(mostRecentDeployed);
        vm.stopBroadcast();


    }
    function fundFundMe(address mostRecentDeployed) public
    {
        FundMe(payable(mostRecentDeployed)).fund{value:SEND_VALUE}();
        console.log("Fund me funded %s",SEND_VALUE);
    }

}
contract WithdrawFundMe is Script{
    function run() external
    {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("FundMe",block.chainid);
        vm.startBroadcast();
        withdrawFundMe(mostRecentDeployed);
        vm.stopBroadcast();
    }
    function withdrawFundMe(address mostRecentDeployed) public
    {
        FundMe(payable(mostRecentDeployed)).withdraw();
    }
}
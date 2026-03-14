//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/Fundme.sol";
import {HelperConfig, NetworkConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {

    function run() public returns (FundMe) {
        HelperConfig helperConfig = new HelperConfig();

        address ethUsdPrice = helperConfig.activeNetworkConfig();
        

        vm.startBroadcast();
        FundMe fundme = new FundMe(ethUsdPrice);
        vm.stopBroadcast();
        return fundme;
    }
}

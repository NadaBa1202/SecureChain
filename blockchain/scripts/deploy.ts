import { network } from "hardhat";

const { ethers } = await network.create();

const contract = await ethers.deployContract("SecureChain");
await contract.waitForDeployment();

console.log("SecureChain deployed at:", await contract.getAddress());
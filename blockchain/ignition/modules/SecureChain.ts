import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("SecureChainModule", (m) => {
  const secureChain = m.contract("SecureChain");
  return { secureChain };
});
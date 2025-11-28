import { network } from "hardhat";

async function main() {
  // Hardhat 3 不再直接导出 ethers，需要通过 network.connect() 获取
  const { ethers } = await network.connect();

  const RedPacket = await ethers.getContractFactory("RedPacket");
  const redPacket = await RedPacket.deploy();
  await redPacket.waitForDeployment();
  console.log("RedPacket deployed to:", await redPacket.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

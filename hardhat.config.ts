import { defineConfig } from "hardhat/config";
import hardhatEthers from "@nomicfoundation/hardhat-ethers";
import * as dotenv from "dotenv";
dotenv.config();

export default defineConfig({
  plugins: [hardhatEthers],
  solidity: "0.8.21",
  paths: {
    // 合约源码放在当前项目下的 contracts 目录
    sources: "contracts",
  },
  networks: {
    sepolia: {
      type: "http",
      url: process.env.SEPOLIA_RPC_URL || "",
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : [],
    },
    // 如果用本地 Ganache：
    ganache: {
      type: "http",
      url: "http://127.0.0.1:7545",
      chainId: 1337, // 或 5777，按实际 Ganache 设置
    },
  },
});

import { createPublicClient, http, parseAbi } from "viem";
import { bscTestnet } from "viem/chains";
const rpc =
  import.meta.env.VITE_RPC_URL || "https://bsc-testnet-rpc.publicnode.com";
const c = createPublicClient({
  chain: bscTestnet,
  transport: http(rpc, { retryCount: 1, timeout: 9500 }),
  batch: { multicall: true },
});
const address = "0x2514895c72f50D8bd4B4F9b1110F0D6bD2c97526";
const abi = parseAbi([
  "function latestRoundData() view returns (uint80,int256,uint256,uint256,uint80)",
  "function getRoundData(uint80) view returns (uint80,int256,uint256,uint256,uint80)",
  "function decimals() view returns (uint8)",
]);
const read = (functionName, ...args) =>
  c.readContract({ abi, address, functionName, args });
export async function quotes() {
  const [latest, decimals] = await Promise.all([
    read("latestRoundData"),
    read("decimals"),
  ]);
  if (
    decimals !== 8 ||
    latest[1] < 100n ||
    latest[4] < latest[0] ||
    latest[3] * 1000n > BigInt(Date.now()) ||
    Date.now() - Number(latest[3]) * 1000 > 7200000
  )
    return [];
  const past = await Promise.all(
    Array.from({ length: 23 }, (_, i) =>
      read("getRoundData", latest[0] - BigInt(i + 1)).catch(() => null),
    ),
  );
  return [...past.reverse(), latest]
    .filter((r) => r && r[1] > 0n && r[3] > 0n)
    .map((r) => ({
      price: Number(r[1] / 100n) / 1e6,
      time: Number(r[3]) * 1000,
    }));
}

import { connectorsForWallets } from "@rainbow-me/rainbowkit";
import {
  metaMaskWallet,
  injectedWallet,
  coinbaseWallet,
  rainbowWallet,
  walletConnectWallet,
} from "@rainbow-me/rainbowkit/wallets";
import { createConfig, http } from "wagmi";
import { hardhat, sepolia } from "wagmi/chains";

const projectId = process.env.NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID;
const hasValidWalletConnectId = Boolean(projectId && projectId.trim().length > 10);

// Only load WalletConnect-backed connectors when a real WalletConnect Project ID is configured.
// On localhost/demo without a Project ID, rely on injected browser wallets + EIP-6963 auto-discovery
// (which detects MetaMask extension directly without opening background WalletConnect WebSockets).
const defaultWallets = hasValidWalletConnectId
  ? [metaMaskWallet, injectedWallet, coinbaseWallet, rainbowWallet, walletConnectWallet]
  : [injectedWallet];

const connectors = connectorsForWallets(
  [
    {
      groupName: "Ví Trình Duyệt (Browser Extension)",
      wallets: defaultWallets,
    },
  ],
  {
    appName: "Dynamic NFT Evolution",
    projectId: projectId || "00000000000000000000000000000000",
  }
);

export const config = createConfig({
  connectors,
  chains: [hardhat, sepolia],
  transports: {
    [hardhat.id]: http("http://127.0.0.1:8545"),
    [sepolia.id]: http(),
  },
  ssr: true,
});

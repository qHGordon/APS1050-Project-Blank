\# DeSci Publishing — Deployment Guide



A step-by-step guide to deploying and running the DeSci Publishing DApp on your local machine.



\---



\## Prerequisites



Before you start, make sure you have the following installed:



| Tool | Purpose | Download |

|------|---------|----------|

| A modern browser (Chrome / Firefox / Brave) | Running the DApp | — |

| MetaMask browser extension | Wallet \& signing transactions | https://metamask.io |

| Python 3 | Local HTTP server | https://python.org |



\---



\## Step 1 — Clone the Repository



```bash

git clone https://github.com/qHGordon/APS1050-Project-Blank-main.git

cd APS1050-Project-Blank-main

```



Or download the ZIP from GitHub and extract it.



\---



\## Step 2 — Set Up MetaMask



1\. Install the MetaMask browser extension from https://metamask.io

2\. Create a new wallet (save your seed phrase somewhere safe)

3\. Switch to the \*\*Sepolia Test Network\*\*:

&#x20;  - Click the network name at the top of MetaMask

&#x20;  - If Sepolia is not visible, go to \*\*Settings → Advanced → Show test networks → ON\*\*

&#x20;  - Select \*\*Sepolia Test Network\*\*



4\. Get free test ETH from a faucet (you need this to pay gas fees):

&#x20;  - https://sepoliafaucet.com

&#x20;  - https://faucet.sepolia.dev

&#x20;  - Paste your wallet address and request 0.5 ETH — it arrives in \~30 seconds



\---



\## Step 3 — Deploy the Smart Contract



1\. Open \*\*Remix IDE\*\* in your browser: https://remix.ethereum.org



2\. Create a new file called `DeSciPublishing.sol` and paste the contents of

&#x20;  `Blank/contracts/DeSciPublishing.sol` from this repository.



3\. \*\*Compile the contract:\*\*

&#x20;  - Click the \*\*Solidity Compiler\*\* icon in the left sidebar (looks like `<S>`)

&#x20;  - Set compiler version to `0.8.20`

&#x20;  - Click \*\*Compile DeSciPublishing.sol\*\*

&#x20;  - You should see a green checkmark ✅



4\. \*\*Deploy the contract:\*\*

&#x20;  - Click the \*\*Deploy \& Run Transactions\*\* icon in the left sidebar (looks like `▶`)

&#x20;  - Set \*\*Environment\*\* to `Injected Provider - MetaMask`

&#x20;  - MetaMask will pop up asking to connect — click \*\*Connect\*\*

&#x20;  - Confirm the network shown is \*\*Sepolia\*\* (not Mainnet!)

&#x20;  - Make sure \*\*Contract\*\* dropdown shows `DeSciPublishing`

&#x20;  - Click \*\*Deploy\*\*

&#x20;  - MetaMask will pop up — click \*\*Confirm\*\*

&#x20;  - Wait \~15 seconds for the transaction to be confirmed



5\. \*\*Copy the contract address:\*\*

&#x20;  - After deployment, find \*\*Deployed Contracts\*\* at the bottom of the left panel

&#x20;  - Click the copy icon next to the contract address (looks like `0x1234...abcd`)

&#x20;  - Save this address — you need it in the next step



\---



\## Step 4 — Configure the Frontend



Open `Blank/index.html` in any text editor and find this line near the top of

the `<script>` section (around line 420):



```javascript

const CONTRACT\_ADDRESS = "YOUR\_CONTRACT\_ADDRESS\_HERE"; // <-- Paste here

```



Replace `YOUR\_CONTRACT\_ADDRESS\_HERE` with the contract address you copied:



```javascript

const CONTRACT\_ADDRESS = "0xYourDeployedContractAddressHere"; // Sepolia Testnet

```



Save the file.



\---



\## Step 5 — Start the Local HTTP Server



MetaMask requires pages to be served over HTTP — opening `index.html` directly

as a file (`file://`) will not work.



Open a terminal, navigate to the `Blank` folder, and run:



```bash

\# macOS / Linux

cd path/to/APS1050-Project-Blank-main/Blank

python3 -m http.server 8080



\# Windows (Command Prompt or PowerShell)

cd path\\to\\APS1050-Project-Blank-main\\Blank

python -m http.server 8080

```



You should see:



```

Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...

```



> \*\*Tip (Windows):\*\* You can also open a terminal directly in the `Blank` folder

> by typing `cmd` in the File Explorer address bar and pressing Enter.



\---



\## Step 6 — Open the DApp



Open your browser and go to:



```

http://localhost:8080/index.html

```



Click \*\*Connect Wallet\*\*. If MetaMask is on the wrong network, the DApp will

automatically prompt you to switch to Sepolia — click \*\*Confirm\*\* in MetaMask.



Once connected, the status banner at the top will show:



```

TOTAL PAPERS: 0    NETWORK: Sepolia    YOUR ADDRESS: 0x...

```



\---



\## Step 7 — Test the DApp



\### Publish a Paper



1\. Click the \*\*Publish Paper\*\* tab

2\. Fill in:

&#x20;  - \*\*Paper Title\*\* — any title

&#x20;  - \*\*IPFS Hash\*\* — a CID from IPFS (see note below), or use this test value:

&#x20;    `QmX4zdB3rGs3oPiz7kME4MB2YnBKLFaXJVGMpyvSCbAdR9`

&#x20;  - \*\*Authors \& Revenue Shares\*\* — your wallet address with share `100`

&#x20;  - \*\*Cited Paper IDs\*\* — leave empty for the first paper

3\. Click \*\*Publish Paper\*\*

4\. Confirm the transaction in MetaMask

5\. Wait \~15 seconds — the paper will appear in Browse Papers



\### Tip a Paper



1\. Go to \*\*Browse Papers\*\*

2\. Enter an ETH amount (e.g. `0.001`) in the tip input on any paper card

3\. Click \*\*Send Tip\*\*

4\. Confirm in MetaMask



\### Cite a Paper



When publishing a second paper, enter `1` in the \*\*Cited Paper IDs\*\* field.

After the transaction confirms, the first paper's \*\*Citations\*\* count will

increment to `1`.



\---



\## Uploading a Real PDF to IPFS (Optional)



To link a real PDF instead of a test hash:



1\. Go to https://www.pinata.cloud and create a free account

2\. Click \*\*Upload\*\* → \*\*File\*\* → select your PDF

3\. Copy the \*\*CID\*\* shown after upload (starts with `Qm...` or `bafy...`)

4\. Paste the CID into the \*\*IPFS Hash\*\* field when publishing



Anyone can then view your paper at:

```

https://ipfs.io/ipfs/<your-CID>

```



\---



\## Project Structure



```

APS1050-Project-Blank-main/

├── Blank/

│   ├── contracts/

│   │   ├── Greeter.sol            # Original seed DApp (for reference)

│   │   └── DeSciPublishing.sol    # Modified smart contract

│   ├── artifacts/                 # Compiled ABI and bytecode

│   ├── index.html                 # Frontend DApp

│   └── README.md                  # Remix workspace readme

├── Executive\_Summary.docx         # Project executive summary

├── Executive\_Summary.txt          # Plain text version

└── DEPLOYMENT.md                  # This file

```



\---



\## Troubleshooting



\*\*"MetaMask not detected"\*\*

> You are opening `index.html` as a `file://` URL. Start the Python server

> (Step 5) and access via `http://localhost:8080/index.html`.



\*\*"Wrong Network" error\*\*

> MetaMask is not on Sepolia. Click Connect Wallet — the DApp will automatically

> request a network switch. Approve it in MetaMask.



\*\*"Failed to load papers: BAD\_DATA"\*\*

> The contract address in `index.html` does not match the network MetaMask is

> connected to. Confirm the address in Step 4 matches what Remix shows under

> Deployed Contracts on Sepolia.



\*\*Transaction stuck / never confirms\*\*

> Open MetaMask → Activity → find the pending transaction → click \*\*Speed Up\*\*

> to resubmit with higher gas.



\*\*Python not found on Windows\*\*

> Download Python from https://python.org. During installation, check

> \*\*"Add Python to PATH"\*\*.



\---



\## Contract Information



| Field | Value |

|-------|-------|

| Network | Ethereum Sepolia Testnet |

| Chain ID | 11155111 |

| Contract Address | 0x0d7ba03b45cB1098E85a9C0C78f0b23eDDFb3Eea |

| Solidity Version | ^0.8.20 |

| Deployed via | Remix IDE |



\---



\## Seed DApp Attribution



Based on \*\*\[solidity-nextjs-starter](https://github.com/tomhirst/solidity-nextjs-starter)\*\*

by Tom Hirst. The original Greeter contract is preserved at `Blank/contracts/Greeter.sol`.


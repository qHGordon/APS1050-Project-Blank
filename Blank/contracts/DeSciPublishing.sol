// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// ============================================================
//  DeSci Publishing — Decentralized Science Publishing Platform
//
//  Seed DApp: solidity-nextjs-starter by Tom Hirst
//  Source:    https://github.com/tomhirst/solidity-nextjs-starter
//
//  The seed DApp is a simple "Greeter" contract that stores and
//  retrieves a single string. This contract transforms it into
//  a full decentralized academic publishing platform with 6
//  major modifications listed below.
//
//  MODIFICATION 1: Paper data structure + publishing system
//    - Replaced single string storage with a rich Paper struct
//    - New function: publishPaper() (replaces setGreeting)
//    - New function: getPaper()     (replaces greet)
//
//  MODIFICATION 2: Multi-author with revenue sharing
//    - Added address payable[] authors + uint256[] shares
//    - Auto-split logic in tipPaper() distributes ETH by share %
//
//  MODIFICATION 3: On-chain citation tracking
//    - publishPaper() accepts _citedPaperIds parameter
//    - Automatically increments citationCount on referenced papers
//    - New event: PaperCited
//
//  MODIFICATION 4: ETH tipping with automatic distribution
//    - New payable function: tipPaper()
//    - Accepts ETH and distributes to authors by share ratio
//    - Tracks cumulative tips per paper (totalTips)
//
//  MODIFICATION 5: IPFS decentralized storage integration
//    - Papers store an ipfsHash linking to off-chain PDF storage
//    - Enables decentralized, censorship-resistant document access
//
//  MODIFICATION 6: Event-driven architecture for frontend
//    - PaperPublished, PaperTipped, PaperCited events
//    - Enables real-time UI updates and transaction history
//    - paperCount public counter for frontend enumeration
// ============================================================

contract DeSciPublishing {

    // ── Data Structure ──────────────────────────────────────
    // [MOD 1] Replaces the seed DApp's simple `string greeting`
    // with a rich struct that holds all metadata for one paper.
    struct Paper {
        uint256 id;                // Unique auto-increment ID
        string  title;             // Paper title
        string  ipfsHash;          // [MOD 5] IPFS CID for the PDF
        address payable[] authors; // [MOD 2] Multiple author wallets
        uint256[] shares;          // [MOD 2] Revenue share per author (must sum to 100)
        uint256 citationCount;     // [MOD 3] How many times this paper has been cited
        uint256 totalTips;         // [MOD 4] Cumulative ETH tips received
    }

    // ── State Variables ─────────────────────────────────────
    // [MOD 1] Replaces `string private greeting` with a mapping
    mapping(uint256 => Paper) public papers;
    uint256 public paperCount; // [MOD 6] Public counter for frontend enumeration

    // ── Events ──────────────────────────────────────────────
    // [MOD 6] Event-driven architecture — none existed in seed DApp
    event PaperPublished(uint256 indexed id, string title);
    event PaperTipped(uint256 indexed id, uint256 amount);
    event PaperCited(uint256 indexed citedId, uint256 citingId);

    // ── Core Function: Publish Paper ────────────────────────
    // [MOD 1] Replaces setGreeting(string) with a full publishing system
    // [MOD 2] Supports multiple authors with revenue shares
    // [MOD 3] Accepts cited paper IDs and auto-updates citation counts
    // [MOD 5] Stores IPFS hash for decentralized PDF access
    function publishPaper(
        string memory _title,
        string memory _ipfsHash,
        address payable[] memory _authors,
        uint256[] memory _shares,
        uint256[] memory _citedPaperIds
    ) public {
        // Validate: authors count must match shares count
        require(_authors.length == _shares.length, "Authors and shares length mismatch");
        require(_authors.length > 0, "At least one author required");

        // Validate: shares must total exactly 100%
        uint256 totalShare = 0;
        for (uint i = 0; i < _shares.length; i++) {
            totalShare += _shares[i];
        }
        require(totalShare == 100, "Shares must total exactly 100");

        // Create new paper with auto-increment ID
        paperCount++;
        uint256 newPaperId = paperCount;

        papers[newPaperId] = Paper({
            id: newPaperId,
            title: _title,
            ipfsHash: _ipfsHash,
            authors: _authors,
            shares: _shares,
            citationCount: 0,
            totalTips: 0
        });

        // [MOD 3] Process citations — increment cited papers' counts
        for (uint i = 0; i < _citedPaperIds.length; i++) {
            uint256 citedId = _citedPaperIds[i];
            if (citedId > 0 && citedId < newPaperId) {
                papers[citedId].citationCount++;
                emit PaperCited(citedId, newPaperId);
            }
        }

        emit PaperPublished(newPaperId, _title);
    }

    // ── Core Function: Tip Paper ────────────────────────────
    // [MOD 4] Entirely new — no payment existed in seed DApp
    // Accepts ETH and auto-distributes to authors by share ratio
    function tipPaper(uint256 _paperId) public payable {
        require(_paperId > 0 && _paperId <= paperCount, "Paper does not exist");
        require(msg.value > 0, "Tip amount must be greater than 0");

        Paper storage p = papers[_paperId];
        p.totalTips += msg.value;

        // [MOD 2] Auto-split payment to all co-authors
        for (uint i = 0; i < p.authors.length; i++) {
            uint256 amountToAuthor = (msg.value * p.shares[i]) / 100;
            p.authors[i].transfer(amountToAuthor);
        }

        emit PaperTipped(_paperId, msg.value);
    }

    // ── Read Function: Get Paper ────────────────────────────
    // [MOD 1] Replaces greet() — returns full paper data
    // [MOD 6] Designed for frontend enumeration via paperCount
    function getPaper(uint256 _paperId) public view returns (
        uint256 id,
        string memory title,
        string memory ipfsHash,
        address payable[] memory authors,
        uint256[] memory shares,
        uint256 citationCount,
        uint256 totalTips
    ) {
        Paper memory p = papers[_paperId];
        return (p.id, p.title, p.ipfsHash, p.authors, p.shares, p.citationCount, p.totalTips);
    }
}

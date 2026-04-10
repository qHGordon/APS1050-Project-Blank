// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20; // 声明使用的编译器版本

contract DeSciPublishing {
    
    // 1. 定义一篇“论文”的数据结构 (相当于数据库里的一行)
    struct Paper {
        uint256 id;               // 论文的唯一 ID
        string title;             // 论文标题
        string ipfsHash;          // PDF文件存储在去中心化网络(IPFS)上的哈希值
        address payable[] authors;// 【重大改进2】支持多作者！这是一个可以接收 ETH 的钱包地址数组
        uint256[] shares;         // 每个作者对应的分润比例 (例如 [60, 40] 代表 60% 和 40%)
        uint256 citationCount;    // 【重大改进4】被引用的总次数
        uint256 totalTips;        // 累计收到的打赏金额
    }

    // 2. 核心数据库：将 ID 映射到具体的 Paper 结构体
    // 就像 Python 里的字典：papers[1] 就能查到 ID 为 1 的论文所有信息
    mapping(uint256 => Paper) public papers;
    
    // 3. 全局计数器：用来生成自增的论文 ID
    uint256 public paperCount;

    // 定义事件
    event PaperPublished(uint256 indexed id, string title);
    event PaperTipped(uint256 indexed id, uint256 amount);
    event PaperCited(uint256 indexed citedId, uint256 citingId); // 当论文被引用时广播

    // 【重大改进1 & 3】发布论文，并强制绑定参考文献
    // memory 关键字表示这些参数只在函数运行期间临时存在内存里
    function publishPaper(
        string memory _title,
        string memory _ipfsHash,
        address payable[] memory _authors,
        uint256[] memory _shares,
        uint256[] memory _citedPaperIds  // 传入引用的老论文 ID 数组，例如 [1, 3]
    ) public {
        // 安全校验 1：作者数量必须和分配比例的数量一致
        require(_authors.length == _shares.length, "Authors and shares length mismatch");
        
        // 安全校验 2：分润比例加起来必须严格等于 100%
        uint256 totalShare = 0;
        for(uint i = 0; i < _shares.length; i++) {
            totalShare += _shares[i];
        }
        require(totalShare == 100, "Shares must total exactly 100");

        // 生成新 ID 并存入“数据库”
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

        // 核心循环：遍历所有被引用的文献，给它们的被引次数 +1
        for(uint i = 0; i < _citedPaperIds.length; i++) {
            uint256 citedId = _citedPaperIds[i];
            // 确保引用的论文是真实存在的（ID 大于 0 且小于当前新论文的 ID）
            if(citedId > 0 && citedId < newPaperId) {
                papers[citedId].citationCount++;
                emit PaperCited(citedId, newPaperId); 
            }
        }
        // 广播发布成功事件
        emit PaperPublished(newPaperId, _title);
    }
    // 【重大改进5】打赏机制。关键字 'payable' 意味着这个函数可以接收真实的 ETH！
    function tipPaper(uint256 _paperId) public payable {
        // 确保论文存在，且打赏金额大于 0 (msg.value 是以太坊内置变量，代表用户连带发过来的 ETH 数量)
        require(_paperId > 0 && _paperId <= paperCount, "Paper does not exist");
        require(msg.value > 0, "Tip amount must be greater than 0");

        // 从映射中读取这篇论文 (storage 关键字代表我们要直接修改链上的原数据)
        Paper storage p = papers[_paperId];
        p.totalTips += msg.value; // 更新累计赞赏总额

        // 【自动分账魔法】：根据当初设定的比例，把钱切分并发送
        for(uint i = 0; i < p.authors.length; i++) {
            // 计算这个作者该拿多少钱：打赏总额 * 该作者的百分比 / 100
            uint256 amountToAuthor = (msg.value * p.shares[i]) / 100;
            
            // .transfer() 是底层转账函数，直接把 ETH 塞进对方的地址里
            p.authors[i].transfer(amountToAuthor); 
        }

        emit PaperTipped(_paperId, msg.value);
    }
    // 附加功能：方便前端完整读取一篇论文的所有数据（包含数组）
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
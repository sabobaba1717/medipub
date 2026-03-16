
MediPub is a decentralized medical journal publication platform built on the Stacks blockchain using Clarity smart contracts. This system provides immutable publication of medical research results, ensuring data integrity, transparency, and permanent accessibility for the scientific community.

## Features

### Core Functionality
- **Immutable Publication**: Medical papers are permanently recorded on the blockchain
- **Research Registration**: Researchers can register and build reputation
- **Peer Review System**: Decentralized peer review with reviewer tracking
- **Citation Management**: Track citations and paper relationships
- **Version Control**: Manage paper revisions with complete history
- **Access Control**: Public access with proper attribution tracking

### Security & Integrity
- **Blockchain-based**: All data stored immutably on Stacks blockchain
- **Author Verification**: Cryptographic verification of paper authors
- **Timestamp Verification**: Immutable publication timestamps
- **Hash Validation**: Content integrity through cryptographic hashes

## Smart Contract Architecture

### Medical Journal Contract (`medical-journal.clar`)
The main contract handles:
- Paper publication and storage
- Author registration and management
- Peer review processes
- Citation tracking
- Access control and permissions

## Data Structures

### Paper Structure
```clarity
{
    id: uint,
    title: string-ascii,
    authors: (list 10 principal),
    content-hash: (buff 32),
    publication-date: uint,
    category: string-ascii,
    keywords: (list 20 string-ascii),
    doi: string-ascii,
    status: string-ascii,
    peer-reviews: (list 10 uint),
    citations: uint,
    version: uint
}
```

### Author Structure
```clarity
{
    principal: principal,
    name: string-ascii,
    institution: string-ascii,
    specialization: string-ascii,
    publications: uint,
    h-index: uint,
    registration-date: uint,
    verified: bool
}
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Stacks CLI](https://github.com/blockstack/stacks-blockchain) (optional)

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd medipub
```

2. Install dependencies
```bash
npm install
```

3. Check contracts
```bash
clarinet check
```

4. Run tests
```bash
clarinet test
```

### Usage Examples

#### Publishing a Paper
```clarity
(contract-call? .medical-journal publish-paper
    "Breakthrough in Cancer Treatment"
    (list tx-sender)
    0x1234567890abcdef...  ;; content hash
    "oncology"
    (list "cancer" "treatment" "immunotherapy")
    "10.1000/example.doi"
)
```

#### Registering as Author
```clarity
(contract-call? .medical-journal register-author
    "Dr. Jane Smith"
    "Harvard Medical School"
    "Cardiology"
)
```

#### Submitting Peer Review
```clarity
(contract-call? .medical-journal submit-review
    u1  ;; paper ID
    u8  ;; rating (1-10)
    "Excellent methodology and novel findings"
)
```

## Contract Functions

### Public Functions
- `publish-paper`: Submit a new medical paper
- `register-author`: Register as a verified author
- `submit-review`: Submit peer review for a paper
- `cite-paper`: Record citation between papers
- `update-paper-status`: Change paper status (pending/published/rejected)

### Read-Only Functions
- `get-paper`: Retrieve paper details by ID
- `get-author`: Get author information
- `get-papers-by-author`: List papers by specific author
- `get-papers-by-category`: Filter papers by medical category
- `search-papers`: Search papers by keywords
- `get-citation-count`: Get citation metrics

## Development

### Project Structure
```
medipub/
├── contracts/
│   └── medical-journal.clar
├── tests/
│   └── medical-journal_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

### Testing
Run the test suite:
```bash
clarinet test
```

### Deployment
Deploy to testnet:
```bash
clarinet integrate
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests to ensure everything works
5. Submit a pull request

## Use Cases

### Academic Institutions
- Publish research findings with immutable timestamps
- Track institutional research output
- Manage collaboration between departments

### Pharmaceutical Companies
- Document clinical trial results
- Ensure regulatory compliance
- Track drug development milestones

### Independent Researchers
- Publish findings without traditional journal gatekeepers
- Build verifiable publication history
- Access global research network

### Medical Practitioners
- Access latest research findings
- Contribute case studies
- Participate in peer review processes

## Benefits

### For Researchers
- **Immediate Publication**: No waiting for traditional journal approval
- **Global Access**: Research available to anyone, anywhere
- **Permanent Record**: Publications cannot be censored or lost
- **Reputation Building**: Transparent metrics and peer validation

### For the Medical Community
- **Open Access**: All research freely available
- **Quality Assurance**: Peer review system maintains standards
- **Searchable Database**: Advanced search and filtering capabilities
- **Citation Tracking**: Automatic citation metrics and relationships

### For Society
- **Accelerated Discovery**: Faster dissemination of medical breakthroughs
- **Transparency**: All research data publicly verifiable
- **Reduced Costs**: No subscription fees for access
- **Global Collaboration**: Borderless research community

## Security Considerations

- All paper content should be stored off-chain (IPFS) with only hashes on-chain
- Author identity verification through cryptographic signatures
- Peer review anonymity while maintaining reviewer reputation
- Protection against spam and low-quality submissions

## Roadmap

- [ ] Phase 1: Basic paper publication and author registration
- [ ] Phase 2: Peer review system implementation
- [ ] Phase 3: Citation tracking and metrics
- [ ] Phase 4: Advanced search and filtering
- [ ] Phase 5: Integration with IPFS for content storage
- [ ] Phase 6: Mobile app for researchers

## License

MIT License - see LICENSE file for details

## Contact

For questions, issues, or contributions, please open an issue on GitHub or contact the development team.

---

*MediPub: Democratizing Medical Research Publication Through Blockchain Technology*
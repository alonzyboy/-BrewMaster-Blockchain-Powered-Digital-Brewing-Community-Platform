# BrewMaster 🍺

**A Blockchain-Based Digital Brewing Community Platform**

BrewMaster is a decentralized platform built on the Stacks blockchain that revolutionizes the homebrewing and craft brewing community. Share recipes, log batch results, and earn BrewMaster Craft Tokens (BMT) while building a comprehensive database of brewing knowledge and connecting with fellow brewers worldwide.

## 🌟 Key Features

### 🏆 Token Rewards System
- **BMT Token**: Native token with 6 decimals and 43M max supply
- **Batch Logging**: 2.1 BMT for successful batch completions
- **Recipe Sharing**: 2.8 BMT for contributing new brewing recipes
- **Milestone Achievements**: 9.1 BMT for reaching major brewing accomplishments

### 📝 Recipe Database
Create and discover brewing recipes with comprehensive details:
- Multiple brew types (beer, wine, mead, cider, kombucha)
- Target ABV and batch size specifications
- Detailed ingredient lists and fermentation timelines
- Community ratings and difficulty assessments
- Usage tracking through batch count statistics

### 👤 Brewer Profiles & Progression
- **Dynamic Profiles**: Track your brewing journey and specialization
- **Brewing Statistics**: Monitor batches logged, recipes shared, and total volume produced
- **Level System**: Progress from novice to master brewer (1-5 levels)
- **Style Specialization**: Focus on specific brewing styles and techniques

### 📊 Comprehensive Batch Logging
Record detailed brewing sessions with:
- Actual vs. target ABV tracking
- Temperature and duration monitoring
- Final volume and yield calculations
- Detailed tasting notes (up to 80 characters)
- Success/failure tracking for learning optimization

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet interaction
- Basic brewing knowledge (recommended)

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/brewmaster.git
cd brewmaster

# Install Clarinet (if not already installed)
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
```

### Development Setup

```bash
# Initialize Clarinet project
clarinet new brewmaster
cd brewmaster

# Add the contract
cp path/to/brewmaster.clar contracts/

# Check syntax
clarinet check

# Run tests
clarinet test

# Deploy locally
clarinet console
```

## 📖 Smart Contract Functions

### Core Token Functions
- `get-name()` - Returns "BrewMaster Craft Token"
- `get-symbol()` - Returns "BMT"
- `get-decimals()` - Returns 6
- `get-balance(user)` - Check user token balance

### Community Functions

#### Recipe Management
```clarity
(add-brew-recipe recipe-name brew-type abv-target batch-size ingredients fermentation-time)
```
Add a new brewing recipe to earn 2.8 BMT tokens. Specify all essential brewing parameters.

#### Batch Logging
```clarity
(log-batch recipe-id actual-abv brew-duration temperature final-volume tasting-notes successful)
```
Log completed brewing sessions to earn 2.1 BMT (successful) or 0.7 BMT (unsuccessful).

#### Review System
```clarity
(write-review recipe-id rating review-text difficulty)
(vote-helpful recipe-id reviewer)
```
Rate recipes and vote on helpful reviews to build community knowledge.

#### Profile Management
```clarity
(update-username new-username)
(update-brew-style new-brew-style)
(claim-milestone milestone)
```

### Read-Only Functions
- `get-brewer-profile(brewer)` - Retrieve user profile
- `get-brew-recipe(recipe-id)` - Get recipe details
- `get-batch-log(batch-id)` - View batch information
- `get-recipe-review(recipe-id reviewer)` - Read reviews
- `get-milestone(brewer milestone)` - Check milestone status

## 🏅 Milestone System

### Available Milestones
- **master-65**: Complete 65 successful batches (9.1 BMT reward)
- **creator-12**: Share 12 original brewing recipes (9.1 BMT reward)

### Progression Levels
1. **Level 1** - Novice brewer starting the journey
2. **Level 2** - Developing brewing skills and consistency
3. **Level 3** - Experienced brewer with solid technique
4. **Level 4** - Advanced brewer with specialized knowledge
5. **Level 5** - Master brewer with exceptional expertise

## 🍻 Supported Brew Types

### Traditional Styles
- **Beer**: Ales, lagers, stouts, IPAs, and specialty beers
- **Wine**: Grape wines, fruit wines, and dessert wines
- **Mead**: Traditional honey wines and melomel variations
- **Cider**: Apple ciders, perry, and flavored variations

### Modern Fermentations
- **Kombucha**: Tea-based fermented beverages with probiotics
- **Custom**: Experimental and hybrid brewing styles

## 🛠️ Technical Architecture

### Data Structures

#### Brewer Profiles
```clarity
{
  username: string-ascii 24,
  brew-style: string-ascii 12,
  batches-logged: uint,
  recipes-shared: uint,
  total-volume: uint,
  brewer-level: uint,
  join-date: uint
}
```

#### Brew Recipes
```clarity
{
  recipe-name: string-ascii 28,
  brew-type: string-ascii 12,
  abv-target: uint,
  batch-size: uint,
  ingredients: string-ascii 40,
  fermentation-time: uint,
  creator: principal,
  batch-count: uint,
  average-rating: uint
}
```

#### Batch Logs
```clarity
{
  recipe-id: uint,
  brewer: principal,
  actual-abv: uint,
  brew-duration: uint,
  temperature: uint,
  final-volume: uint,
  tasting-notes: string-ascii 80,
  batch-date: uint,
  successful: bool
}
```

### Brewing Parameters

#### ABV Tracking
- Target and actual alcohol by volume (percentage × 10 for precision)
- Comparison analytics for recipe optimization
- Success rate correlation with ABV accuracy

#### Temperature Control
- Celsius temperature logging (10-40°C range validation)
- Critical parameter for fermentation success
- Pattern analysis for temperature-sensitive styles

#### Volume Calculations
- Batch size planning and yield tracking
- Total volume statistics for brewer progression
- Efficiency metrics for process improvement

## 🔧 Error Codes

| Code | Description |
|------|-------------|
| u100 | Owner only operation |
| u101 | Resource not found |
| u102 | Resource already exists |
| u103 | Unauthorized operation |
| u104 | Invalid input parameters |

## 🍺 Brewing Applications

### Homebrewing
- **Recipe Development**: Create and test new formulations
- **Batch Tracking**: Monitor fermentation progress and outcomes
- **Community Learning**: Share experiences and learn from others
- **Quality Improvement**: Analyze successful vs. failed batches

### Commercial Brewing
- **Recipe Scaling**: Scale homebrew recipes to commercial production
- **Quality Control**: Track consistency across multiple batches
- **Innovation Documentation**: Record experimental brewing processes
- **Staff Training**: Use community knowledge for education

### Brewing Education
- **Student Projects**: Document learning progress with real data
- **Curriculum Development**: Build lesson plans from successful recipes
- **Peer Learning**: Connect students with experienced brewers
- **Achievement Recognition**: Validate skills through blockchain credentials

## 🤝 Contributing

We welcome contributions from brewers, developers, and blockchain enthusiasts!

### How to Contribute
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive tests for new features
- Update documentation for API changes
- Ensure all tests pass before submitting PR
- Include brewing context in feature descriptions

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌍 Community

Join our growing community of blockchain-powered brewers:

- **Discord**: [Join our server](https://discord.gg/brewmaster)
- **Twitter**: [@BrewMasterDAO](https://twitter.com/brewmasterdao)
- **Telegram**: [BrewMaster Community](https://t.me/brewmaster)
- **Reddit**: [r/BrewMasterDAO](https://reddit.com/r/brewmasterdao)

## 🚧 Roadmap

### Phase 1 (Current)
- ✅ Core smart contract functionality
- ✅ Token reward system
- ✅ Recipe sharing and batch logging
- ✅ Community review system

### Phase 2 (Q4 2024)
- 🔄 Web application with brewing calculators
- 🔄 Mobile app for brew day logging
- 🔄 Recipe scaling tools
- 🔄 Advanced analytics dashboard

### Phase 3 (Q1 2025)
- 📋 NFT achievements for rare brewing accomplishments
- 📋 DAO governance for community decisions
- 📋 Integration with brewing equipment APIs
- 📋 Professional brewing certification pathways
- 📋 Marketplace for ingredients and equipment

### Phase 4 (Q2 2025)
- 📋 AI-powered recipe optimization
- 📋 Predictive brewing analytics
- 📋 Integration with commercial brewing software
- 📋 Supply chain tracking for ingredients
- 📋 Quality assurance automation

## 🎯 Use Cases

### For Homebrewers
- **Recipe Development**: Systematic approach to creating new brews
- **Batch Optimization**: Learn from successes and failures
- **Community Connection**: Share knowledge with fellow brewers
- **Progress Tracking**: Monitor improvement over time

### for Craft Breweries
- **Quality Control**: Maintain consistency across batches
- **Innovation Documentation**: Record experimental processes
- **Staff Training**: Use community recipes for education
- **Customer Engagement**: Share brewing stories and processes

### For Brewing Educators
- **Curriculum Development**: Build courses from real brewing data
- **Student Assessment**: Track learning progress objectively
- **Industry Connection**: Bridge education with professional brewing
- **Research Documentation**: Record brewing experiments and results

## 📊 Brewing Analytics

### Success Metrics
- **Batch Success Rate**: Percentage of successful vs. failed batches
- **ABV Accuracy**: How close actual ABV matches target
- **Recipe Popularity**: Most used and highest-rated recipes
- **Community Engagement**: Reviews, votes, and recipe adoption

### Quality Indicators
- **Temperature Control**: Consistency in fermentation temperatures
- **Volume Efficiency**: Yield percentage vs. expected output
- **Fermentation Time**: Actual vs. planned fermentation duration
- **Tasting Score Correlation**: Relationship between process and taste

## ⚠️ Disclaimer

BrewMaster is experimental software designed for educational and community purposes. Always follow local laws and regulations regarding alcohol production. Consult professional brewers for commercial applications. Use at your own risk and verify smart contract interactions before signing transactions.

**Responsible brewing includes responsible consumption.**

---

**Brew Better, Brew Together! 🍻**

*Built with ❤️ for the global brewing community*

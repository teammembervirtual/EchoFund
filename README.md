 EchoFund Smart Contract

EchoFund is a decentralized crowdfunding platform built on the Stacks blockchain using Clarity smart contracts. It enables musicians and audio engineers to fund equipment purchases and studio time through community contributions, while providing contributors with exclusive content or revenue share rewards.

 Overview

EchoFund revolutionizes music equipment financing by connecting artists directly with fans who want to support their creative endeavors. Artists propose projects with specific funding goals and deadlines, fans contribute STX tokens, and upon successful funding, contributors receive exclusive rewards while artists gain access to the capital they need.

 Features

 For Artists
 Create Projects: Propose equipment or studio time projects with detailed descriptions and funding goals
 Set Deadlines: Define project timelines to create urgency and manage expectations
 Withdraw Funds: Claim raised funds after successfully meeting project goals
 Track Performance: Monitor total funds raised and project history

 For Contributors
 Support Artists: Contribute STX tokens to projects you believe in
 Claim Rewards: Receive exclusive content or revenue shares after projects complete
 Track Contributions: View all your contributions and reward status
 Flexible Participation: Contribute any amount to multiple projects

 Smart Contract Functions

 Public Functions

 createproject
Creates a new crowdfunding project.
 Parameters: title, description, goalamount, deadline
 Returns: Project ID on success
 Requirements: Goal amount must be positive, deadline must be in the future

 contribute
Contributes STX tokens to an active project.
 Parameters: projectid, amount
 Returns: Success confirmation
 Requirements: Project must be active, amount must be positive, deadline not passed

 claimreward
Claims rewards after a project successfully completes.
 Parameters: projectid
 Returns: Success confirmation
 Requirements: Deadline passed, goal met, reward not already claimed

 withdrawfunds
Withdraws raised funds (artist only).
 Parameters: projectid
 Returns: Success confirmation
 Requirements: Caller must be project artist, deadline passed, goal met

 ReadOnly Functions

 getproject
Retrieves project details by ID.

 getcontribution
Retrieves contribution details for a specific contributor.

 getartistinfo
Retrieves artist statistics including total raised and project count.

 getprojectcount
Returns the total number of projects created.

 getcontractbalance
Returns the total STX balance held by the contract.

 Error Codes

 u400: Invalid amount (must be positive)
 u401: Unauthorized (caller not authorized for this action)
 u402: Insufficient funds (goal not met)
 u403: Project closed (deadline passed or project inactive)
 u404: Project not found
 u409: Reward already claimed
 u410: Goal not met

 Data Structures

 Projects Map
Stores project information including artist, title, description, funding goal, current amount, deadline, and status.

 Contributions Map
Tracks individual contributions with amount, timestamp, and reward claim status.

 Artist Info Map
Maintains artist statistics for total funds raised and project count.

 Usage Example

1. Artist creates a project: Call createproject with equipment details and $5,000 goal
2. Fans contribute: Multiple contributors call contribute with their STX amounts
3. Project reaches goal: Once $5,000 is raised before deadline, project succeeds
4. Contributors claim rewards: Call claimreward to receive exclusive content access
5. Artist withdraws funds: Call withdrawfunds to receive the raised STX

 Security Considerations

 All fund transfers use STX transfer primitives with proper error handling
 Artist verification ensures only project creators can withdraw funds
 Contribution tracking prevents duplicate reward claims
 Deadline enforcement prevents contributions after project closure
 Goal verification ensures funds only transfer when targets are met

 Deployment

Deploy this contract to the Stacks blockchain using Clarinet:

bash
clarinet contract deploy

Development Setup
1. Install Clarinet
2. Clone the repository
3. Run clarinet check to validate contracts
4. Submit pull requests with comprehensive tests

 📄 License

This project is licensed under the MIT License.
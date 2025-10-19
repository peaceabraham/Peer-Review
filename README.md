Peer Review Smart Contract

Overview

The Peer Review Smart Contract is a decentralized system designed to manage academic or research paper reviews on the Stacks blockchain. It enables authors to submit papers, reviewers to submit reviews, and the contract to automatically track and reward reviewer reputation based on their contributions.

This system ensures transparency, immutability, and fair reputation management for participants in a peer review ecosystem.

⚙️ Core Features
📝 1. Paper Submission

Authors can submit papers with a title and content hash.

Each paper receives a unique paper-id.

The contract records the paper’s author, submission time, and review count.

Function:

(submit-paper (title (string-ascii 256)) (content-hash (string-ascii 64)))


Returns: (ok paper-id) on success.

Validations:

Title and content-hash cannot be empty.

Automatically increments the paper counter.

🔍 2. Review Submission

Reviewers can submit reviews for existing papers.

Each review includes a numeric score (1–10), textual comments, and is timestamped.

Reviewers can only review a paper once.

The paper’s review count and the reviewer’s reputation are automatically updated.

Function:

(submit-review (paper-id uint) (score uint) (comments (string-ascii 1024)))


Returns: (ok review-id) on success.

Validations:

Paper must exist.

Score must be between 1 and 10.

Comments must not be empty.

Prevents duplicate reviews from the same reviewer.

🌟 3. Reviewer Reputation System

Reputation is based on the sum of all review scores submitted by a reviewer. Each new review increases:

total-reviews by 1

reputation-score by the given score

Private Function:

(update-reviewer-reputation (reviewer principal) (score uint))


Stored in:

(reviewer-reputation)

📚 Data Structures
Map	Description	Key	Value
papers	Stores submitted papers	{ paper-id }	{ author, title, content-hash, submission-time, review-count }
reviews	Stores individual reviews	{ review-id }	{ paper-id, reviewer, score, comments, review-time }
reviewer-reputation	Tracks reviewer performance	{ reviewer }	{ total-reviews, reputation-score }
paper-reviewers	Prevents duplicate reviews per paper	{ paper-id, reviewer }	{ reviewed: bool }
🧩 Read-Only Functions
Function	Description
(get-paper paper-id)	Retrieves details of a paper
(get-review review-id)	Retrieves details of a review
(get-reviewer-reputation reviewer)	Returns total reviews and reputation score
(get-average-reputation reviewer)	Returns average reputation score if available
(get-total-papers)	Returns total number of submitted papers
(get-total-reviews)	Returns total number of submitted reviews
🚫 Error Codes
Code	Meaning	Description
u400	Invalid input	Title, hash, or score validation failed
u401	Unauthorized	Caller lacks required permission (if extended)
u404	Not found	Paper or review doesn’t exist
u409	Conflict	Reviewer already reviewed this paper
🧠 Design Considerations

Immutable Records: Once a paper or review is submitted, data cannot be altered.

Transparency: All reviews and reputations are publicly verifiable on-chain.

Fairness: Reviewers earn reputation proportional to their contributions.

Extendability: The contract can be extended with reward tokens or DAO-based moderation.

🧪 Example Flow

Author submits a paper:

(contract-call? .peer-review submit-paper "Blockchain Security" "Qm123hash")


Reviewer submits a review:

(contract-call? .peer-review submit-review u1 u9 "Excellent research and analysis.")


Query reputation:

(contract-call? .peer-review get-average-reputation tx-sender)

✅ Deployment Notes

Ensure contract variables next-paper-id and next-review-id initialize at u1.

Can be deployed and tested using Clarinet.

Future upgrades may include token rewards or review validation through DAO voting.

🧾 License

This project is open-sourced under the MIT License — free for use, modification, and distribution with attribution.
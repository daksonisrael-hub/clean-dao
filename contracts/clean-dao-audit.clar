;; CleanDAO Anti-Corruption Audit System
;; A decentralized autonomous organization for crowdsourcing audit reports
;; Enables transparent reporting, community validation, and reward distribution

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_REPORT (err u101))
(define-constant ERR_INSUFFICIENT_STAKE (err u102))
(define-constant ERR_REPORT_NOT_FOUND (err u103))
(define-constant ERR_ALREADY_VOTED (err u104))
(define-constant ERR_VOTING_PERIOD_ENDED (err u105))
(define-constant ERR_INSUFFICIENT_FUNDS (err u106))
(define-constant ERR_INVALID_AMOUNT (err u107))
(define-constant ERR_REPORT_NOT_VALIDATED (err u108))
(define-constant ERR_UNAUTHORIZED_WITHDRAWAL (err u109))
(define-constant ERR_INVALID_STATUS (err u110))

(define-constant MIN_STAKE_AMOUNT u1000000) ;; 1 STX in microSTX
(define-constant VOTING_PERIOD u1008) ;; ~1 week in blocks
(define-constant VALIDATION_THRESHOLD u3) ;; Minimum votes needed
(define-constant REWARD_PERCENTAGE u20) ;; 20% of stake pool as reward

;; Data Variables
(define-data-var next-report-id uint u1)
(define-data-var total-stake-pool uint u0)
(define-data-var dao-treasury uint u0)
(define-data-var governance-token-supply uint u1000000)

;; Data Maps
(define-map audit-reports 
  { report-id: uint }
  {
    reporter: principal,
    target-entity: (string-ascii 256),
    report-title: (string-ascii 128),
    report-content: (string-ascii 1024),
    evidence-hash: (string-ascii 64),
    stake-amount: uint,
    block-height: uint,
    status: (string-ascii 20),
    validation-score: int,
    vote-count: uint,
    reward-claimed: bool
  }
)

(define-map report-votes
  { report-id: uint, voter: principal }
  {
    vote: bool, ;; true for valid, false for invalid
    stake-amount: uint,
    block-height: uint
  }
)

(define-map user-profiles
  { user: principal }
  {
    total-reports: uint,
    successful-reports: uint,
    total-stake: uint,
    reputation-score: uint,
    governance-tokens: uint,
    last-activity: uint
  }
)

(define-map validator-stakes
  { validator: principal }
  {
    total-staked: uint,
    active-stakes: uint,
    reward-earned: uint,
    validation-count: uint
  }
)

(define-map report-categories
  { category-id: uint }
  {
    category-name: (string-ascii 64),
    min-stake-required: uint,
    active: bool
  }
)

;; Private Functions

(define-private (calculate-reputation-bonus (user principal))
  (let 
    (
      (profile (default-to 
        { total-reports: u0, successful-reports: u0, total-stake: u0, reputation-score: u0, governance-tokens: u0, last-activity: u0 }
        (map-get? user-profiles { user: user })
      ))
    )
    (if (> (get total-reports profile) u0)
      (* (/ (get successful-reports profile) (get total-reports profile)) u100)
      u0
    )
  )
)

(define-private (update-user-profile (user principal) (reports-increment uint) (success-increment uint) (stake-change uint))
  (let
    (
      (current-profile (default-to 
        { total-reports: u0, successful-reports: u0, total-stake: u0, reputation-score: u0, governance-tokens: u0, last-activity: u0 }
        (map-get? user-profiles { user: user })
      ))
    )
    (map-set user-profiles
      { user: user }
      {
        total-reports: (+ (get total-reports current-profile) reports-increment),
        successful-reports: (+ (get successful-reports current-profile) success-increment),
        total-stake: (+ (get total-stake current-profile) stake-change),
        reputation-score: (calculate-reputation-bonus user),
        governance-tokens: (get governance-tokens current-profile),
        last-activity: stacks-block-height
      }
    )
  )
)

(define-private (is-valid-report-status (status (string-ascii 20)))
  (or 
    (is-eq status "pending")
    (or 
      (is-eq status "validated")
      (or 
        (is-eq status "rejected")
        (is-eq status "disputed")
      )
    )
  )
)

(define-private (calculate-reward-amount (stake-amount uint) (validation-score int))
  (if (> validation-score 0)
    (/ (* stake-amount REWARD_PERCENTAGE) u100)
    u0
  )
)

(define-private (distribute-governance-tokens (recipient principal) (amount uint))
  (let
    (
      (current-profile (default-to 
        { total-reports: u0, successful-reports: u0, total-stake: u0, reputation-score: u0, governance-tokens: u0, last-activity: u0 }
        (map-get? user-profiles { user: recipient })
      ))
    )
    (map-set user-profiles
      { user: recipient }
      (merge current-profile { governance-tokens: (+ (get governance-tokens current-profile) amount) })
    )
  )
)

;; Public Functions

;; Initialize contract with default categories
(define-public (initialize-categories)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set report-categories { category-id: u1 } { category-name: "Financial Fraud", min-stake-required: MIN_STAKE_AMOUNT, active: true })
    (map-set report-categories { category-id: u2 } { category-name: "Procurement Corruption", min-stake-required: (* MIN_STAKE_AMOUNT u2), active: true })
    (map-set report-categories { category-id: u3 } { category-name: "Regulatory Violations", min-stake-required: MIN_STAKE_AMOUNT, active: true })
    (ok true)
  )
)

;; Submit a new audit report
(define-public (submit-audit-report 
  (target-entity (string-ascii 256))
  (report-title (string-ascii 128))
  (report-content (string-ascii 1024))
  (evidence-hash (string-ascii 64))
  (stake-amount uint)
)
  (let
    (
      (report-id (var-get next-report-id))
      (reporter tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len target-entity) u0) ERR_INVALID_REPORT)
    (asserts! (> (len report-title) u0) ERR_INVALID_REPORT)
    (asserts! (> (len report-content) u10) ERR_INVALID_REPORT)
    (asserts! (>= stake-amount MIN_STAKE_AMOUNT) ERR_INSUFFICIENT_STAKE)
    
    ;; Transfer stake to contract
    (try! (stx-transfer? stake-amount reporter (as-contract tx-sender)))
    
    ;; Create audit report
    (map-set audit-reports
      { report-id: report-id }
      {
        reporter: reporter,
        target-entity: target-entity,
        report-title: report-title,
        report-content: report-content,
        evidence-hash: evidence-hash,
        stake-amount: stake-amount,
        block-height: stacks-block-height,
        status: "pending",
        validation-score: 0,
        vote-count: u0,
        reward-claimed: false
      }
    )
    
    ;; Update state
    (var-set next-report-id (+ report-id u1))
    (var-set total-stake-pool (+ (var-get total-stake-pool) stake-amount))
    
    ;; Update user profile
    (update-user-profile reporter u1 u0 stake-amount)
    
    ;; Issue governance tokens
    (distribute-governance-tokens reporter (/ stake-amount u1000))
    
    (ok report-id)
  )
)

;; Vote on an audit report (validation)
(define-public (vote-on-report (report-id uint) (vote bool) (validator-stake uint))
  (let
    (
      (report (unwrap! (map-get? audit-reports { report-id: report-id }) ERR_REPORT_NOT_FOUND))
      (voter tx-sender)
      (voting-deadline (+ (get block-height report) VOTING_PERIOD))
    )
    ;; Validate voting conditions
    (asserts! (< stacks-block-height voting-deadline) ERR_VOTING_PERIOD_ENDED)
    (asserts! (is-none (map-get? report-votes { report-id: report-id, voter: voter })) ERR_ALREADY_VOTED)
    (asserts! (>= validator-stake MIN_STAKE_AMOUNT) ERR_INSUFFICIENT_STAKE)
    (asserts! (is-eq (get status report) "pending") ERR_INVALID_STATUS)
    
    ;; Transfer validator stake
    (try! (stx-transfer? validator-stake voter (as-contract tx-sender)))
    
    ;; Record vote
    (map-set report-votes
      { report-id: report-id, voter: voter }
      {
        vote: vote,
        stake-amount: validator-stake,
        block-height: stacks-block-height
      }
    )
    
    ;; Update report validation score
    (let
      (
        (current-score (get validation-score report))
        (new-score (if vote (+ current-score 1) (- current-score 1)))
        (new-vote-count (+ (get vote-count report) u1))
      )
      (map-set audit-reports
        { report-id: report-id }
        (merge report {
          validation-score: new-score,
          vote-count: new-vote-count
        })
      )
      
      ;; Update validator stats
      (let
        (
          (validator-stats (default-to
            { total-staked: u0, active-stakes: u0, reward-earned: u0, validation-count: u0 }
            (map-get? validator-stakes { validator: voter })
          ))
        )
        (map-set validator-stakes
          { validator: voter }
          {
            total-staked: (+ (get total-staked validator-stats) validator-stake),
            active-stakes: (+ (get active-stakes validator-stats) u1),
            reward-earned: (get reward-earned validator-stats),
            validation-count: (+ (get validation-count validator-stats) u1)
          }
        )
      )
    )
    
    ;; Issue governance tokens to validator
    (distribute-governance-tokens voter (/ validator-stake u2000))
    
    (ok true)
  )
)

;; Finalize report validation after voting period
(define-public (finalize-report-validation (report-id uint))
  (let
    (
      (report (unwrap! (map-get? audit-reports { report-id: report-id }) ERR_REPORT_NOT_FOUND))
      (voting-deadline (+ (get block-height report) VOTING_PERIOD))
      (validation-score (get validation-score report))
      (vote-count (get vote-count report))
    )
    ;; Validate conditions
    (asserts! (>= stacks-block-height voting-deadline) ERR_VOTING_PERIOD_ENDED)
    (asserts! (is-eq (get status report) "pending") ERR_INVALID_STATUS)
    (asserts! (>= vote-count VALIDATION_THRESHOLD) ERR_INSUFFICIENT_FUNDS)
    
    ;; Determine final status
    (let
      (
        (final-status (if (> validation-score 0) "validated" "rejected"))
        (is-validated (is-eq final-status "validated"))
      )
      ;; Update report status
      (map-set audit-reports
        { report-id: report-id }
        (merge report { status: final-status })
      )
      
      ;; Update reporter profile
      (if is-validated
        (update-user-profile (get reporter report) u0 u1 u0)
        true
      )
      
      ;; Distribute additional governance tokens for successful reports
      (if is-validated
        (distribute-governance-tokens (get reporter report) u100)
        true
      )
      
      (ok final-status)
    )
  )
)

;; Claim rewards for validated reports
(define-public (claim-report-reward (report-id uint))
  (let
    (
      (report (unwrap! (map-get? audit-reports { report-id: report-id }) ERR_REPORT_NOT_FOUND))
      (claimer tx-sender)
    )
    ;; Validate claim conditions
    (asserts! (is-eq claimer (get reporter report)) ERR_UNAUTHORIZED_WITHDRAWAL)
    (asserts! (is-eq (get status report) "validated") ERR_REPORT_NOT_VALIDATED)
    (asserts! (not (get reward-claimed report)) ERR_UNAUTHORIZED_WITHDRAWAL)
    
    ;; Calculate reward
    (let
      (
        (reward-amount (calculate-reward-amount (get stake-amount report) (get validation-score report)))
        (total-payout (+ (get stake-amount report) reward-amount))
      )
      ;; Transfer reward and original stake back
      (try! (as-contract (stx-transfer? total-payout tx-sender claimer)))
      
      ;; Mark reward as claimed
      (map-set audit-reports
        { report-id: report-id }
        (merge report { reward-claimed: true })
      )
      
      ;; Update treasury
      (var-set dao-treasury (+ (var-get dao-treasury) (/ reward-amount u10)))
      
      (ok reward-amount)
    )
  )
)

;; Read-only functions

;; Get report details
(define-read-only (get-audit-report (report-id uint))
  (map-get? audit-reports { report-id: report-id })
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Get validator statistics
(define-read-only (get-validator-stats (validator principal))
  (map-get? validator-stakes { validator: validator })
)

;; Get vote details
(define-read-only (get-vote-details (report-id uint) (voter principal))
  (map-get? report-votes { report-id: report-id, voter: voter })
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  {
    total-reports: (- (var-get next-report-id) u1),
    total-stake-pool: (var-get total-stake-pool),
    dao-treasury: (var-get dao-treasury),
    governance-token-supply: (var-get governance-token-supply)
  }
)

;; Get category information
(define-read-only (get-report-category (category-id uint))
  (map-get? report-categories { category-id: category-id })
)

;; Emergency functions (contract owner only)
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok true)
  )
)

(define-public (update-parameters (new-min-stake uint) (new-voting-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> new-min-stake u0) ERR_INVALID_AMOUNT)
    (asserts! (> new-voting-period u0) ERR_INVALID_AMOUNT)
    (ok true)
  )
)


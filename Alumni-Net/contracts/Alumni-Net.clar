;; AlumniNet - University alumni networks delegate credit to recent graduates
;; Enhanced credit delegation system for university alumni networks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-alumni (err u101))
(define-constant err-not-graduate (err u102))
(define-constant err-insufficient-credit (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-milestone-not-found (err u108))
(define-constant err-already-endorsed (err u109))
(define-constant err-invalid-rating (err u110))
(define-constant err-pool-not-found (err u111))

;; Data Variables
(define-data-var total-alumni uint u0)
(define-data-var total-graduates uint u0)
(define-data-var total-credit-delegated uint u0)
(define-data-var milestone-nonce uint u0)
(define-data-var pool-nonce uint u0)

;; Data Maps
(define-map alumni 
  principal 
  {
    credit-balance: uint,
    total-delegated: uint,
    registered-at: uint,
    verified: bool,
    reputation-score: uint,
    endorsement-count: uint
  }
)

(define-map graduates 
  principal 
  {
    credit-received: uint,
    registered-at: uint,
    graduation-year: uint,
    verified: bool,
    reputation-score: uint,
    milestone-count: uint
  }
)

(define-map delegations
  {alumni: principal, graduate: principal}
  {
    amount: uint,
    delegated-at: uint,
    active: bool
  }
)

;; Milestone tracking for graduates
(define-map milestones
  uint
  {
    graduate: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    credit-reward: uint,
    completed: bool,
    verified-by: (optional principal),
    created-at: uint
  }
)

;; Endorsements
(define-map endorsements
  {endorser: principal, endorsed: principal}
  {
    rating: uint,
    comment: (string-ascii 200),
    endorsed-at: uint
  }
)

;; Community pools for collective funding
(define-map credit-pools
  uint
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    total-credits: uint,
    target-amount: uint,
    created-by: principal,
    active: bool,
    beneficiary-count: uint
  }
)

(define-map pool-contributions
  {pool-id: uint, contributor: principal}
  uint
)

;; University verification map
(define-map verified-universities
  (string-ascii 100)
  bool
)

;; Read-only functions
(define-read-only (get-alumni-info (alumni-address principal))
  (map-get? alumni alumni-address)
)

(define-read-only (get-graduate-info (graduate-address principal))
  (map-get? graduates graduate-address)
)

(define-read-only (get-delegation (alumni-address principal) (graduate-address principal))
  (map-get? delegations {alumni: alumni-address, graduate: graduate-address})
)

(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones milestone-id)
)

(define-read-only (get-endorsement (endorser principal) (endorsed principal))
  (map-get? endorsements {endorser: endorser, endorsed: endorsed})
)

(define-read-only (get-pool (pool-id uint))
  (map-get? credit-pools pool-id)
)

(define-read-only (get-pool-contribution (pool-id uint) (contributor principal))
  (map-get? pool-contributions {pool-id: pool-id, contributor: contributor})
)

(define-read-only (get-total-alumni)
  (var-get total-alumni)
)

(define-read-only (get-total-graduates)
  (var-get total-graduates)
)

(define-read-only (get-total-credit-delegated)
  (var-get total-credit-delegated)
)

(define-read-only (is-university-verified (university (string-ascii 100)))
  (default-to false (map-get? verified-universities university))
)

;; Public functions

;; Register as alumni with initial credit
(define-public (register-alumni (initial-credit uint))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (> initial-credit u0) err-invalid-amount)
    (asserts! (is-none (map-get? alumni caller)) err-already-registered)
    
    (map-set alumni caller {
      credit-balance: initial-credit,
      total-delegated: u0,
      registered-at: stacks-block-height,
      verified: false,
      reputation-score: u50,
      endorsement-count: u0
    })
    
    (var-set total-alumni (+ (var-get total-alumni) u1))
    (ok true)
  )
)

;; Register as a graduate
(define-public (register-graduate (graduation-year uint))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (> graduation-year u2000) err-invalid-amount)
    (asserts! (is-none (map-get? graduates caller)) err-already-registered)
    
    (map-set graduates caller {
      credit-received: u0,
      registered-at: stacks-block-height,
      graduation-year: graduation-year,
      verified: false,
      reputation-score: u50,
      milestone-count: u0
    })
    
    (var-set total-graduates (+ (var-get total-graduates) u1))
    (ok true)
  )
)

;; Alumni delegates credit to a graduate
(define-public (delegate-credit (graduate-address principal) (amount uint))
  (let
    (
      (caller tx-sender)
      (alumni-data (unwrap! (map-get? alumni caller) err-not-alumni))
      (graduate-data (unwrap! (map-get? graduates graduate-address) err-not-graduate))
      (current-balance (get credit-balance alumni-data))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= current-balance amount) err-insufficient-credit)
    
    ;; Update alumni credit balance and reputation
    (map-set alumni caller {
      credit-balance: (- current-balance amount),
      total-delegated: (+ (get total-delegated alumni-data) amount),
      registered-at: (get registered-at alumni-data),
      verified: (get verified alumni-data),
      reputation-score: (+ (get reputation-score alumni-data) u1),
      endorsement-count: (get endorsement-count alumni-data)
    })
    
    ;; Update graduate credit received and reputation
    (map-set graduates graduate-address {
      credit-received: (+ (get credit-received graduate-data) amount),
      registered-at: (get registered-at graduate-data),
      graduation-year: (get graduation-year graduate-data),
      verified: (get verified graduate-data),
      reputation-score: (+ (get reputation-score graduate-data) u2),
      milestone-count: (get milestone-count graduate-data)
    })
    
    ;; Record delegation
    (map-set delegations 
      {alumni: caller, graduate: graduate-address}
      {
        amount: amount,
        delegated-at: stacks-block-height,
        active: true
      }
    )
    
    (var-set total-credit-delegated (+ (var-get total-credit-delegated) amount))
    (ok true)
  )
)

;; Alumni can add more credit to their balance
(define-public (add-credit (amount uint))
  (let
    (
      (caller tx-sender)
      (alumni-data (unwrap! (map-get? alumni caller) err-not-alumni))
    )
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set alumni caller {
      credit-balance: (+ (get credit-balance alumni-data) amount),
      total-delegated: (get total-delegated alumni-data),
      registered-at: (get registered-at alumni-data),
      verified: (get verified alumni-data),
      reputation-score: (get reputation-score alumni-data),
      endorsement-count: (get endorsement-count alumni-data)
    })
    
    (ok true)
  )
)

;; Create a milestone for a graduate
(define-public (create-milestone (title (string-ascii 100)) (description (string-ascii 500)) (credit-reward uint))
  (let
    (
      (caller tx-sender)
      (graduate-data (unwrap! (map-get? graduates caller) err-not-graduate))
      (milestone-id (var-get milestone-nonce))
    )
    (asserts! (> credit-reward u0) err-invalid-amount)
    
    (map-set milestones milestone-id {
      graduate: caller,
      title: title,
      description: description,
      credit-reward: credit-reward,
      completed: false,
      verified-by: none,
      created-at: stacks-block-height
    })
    
    (var-set milestone-nonce (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Alumni verifies and rewards a milestone
(define-public (verify-milestone (milestone-id uint))
  (let
    (
      (caller tx-sender)
      (alumni-data (unwrap! (map-get? alumni caller) err-not-alumni))
      (milestone-data (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
      (graduate-address (get graduate milestone-data))
      (reward (get credit-reward milestone-data))
      (graduate-data (unwrap! (map-get? graduates graduate-address) err-not-graduate))
    )
    (asserts! (>= (get credit-balance alumni-data) reward) err-insufficient-credit)
    (asserts! (not (get completed milestone-data)) err-already-verified)
    
    ;; Deduct credit from alumni
    (map-set alumni caller {
      credit-balance: (- (get credit-balance alumni-data) reward),
      total-delegated: (+ (get total-delegated alumni-data) reward),
      registered-at: (get registered-at alumni-data),
      verified: (get verified alumni-data),
      reputation-score: (+ (get reputation-score alumni-data) u3),
      endorsement-count: (get endorsement-count alumni-data)
    })
    
    ;; Award credit to graduate
    (map-set graduates graduate-address {
      credit-received: (+ (get credit-received graduate-data) reward),
      registered-at: (get registered-at graduate-data),
      graduation-year: (get graduation-year graduate-data),
      verified: (get verified graduate-data),
      reputation-score: (+ (get reputation-score graduate-data) u5),
      milestone-count: (+ (get milestone-count graduate-data) u1)
    })
    
    ;; Mark milestone as completed
    (map-set milestones milestone-id (merge milestone-data {
      completed: true,
      verified-by: (some caller)
    }))
    
    (ok true)
  )
)

;; Endorse another member
(define-public (endorse-member (endorsed principal) (rating uint) (comment (string-ascii 200)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (is-none (map-get? endorsements {endorser: caller, endorsed: endorsed})) err-already-endorsed)
    
    ;; Record endorsement
    (map-set endorsements {endorser: caller, endorsed: endorsed} {
      rating: rating,
      comment: comment,
      endorsed-at: stacks-block-height
    })
    
    ;; Update endorsement count if endorsed is alumni
    (match (map-get? alumni endorsed)
      alumni-data (map-set alumni endorsed {
        credit-balance: (get credit-balance alumni-data),
        total-delegated: (get total-delegated alumni-data),
        registered-at: (get registered-at alumni-data),
        verified: (get verified alumni-data),
        reputation-score: (+ (get reputation-score alumni-data) rating),
        endorsement-count: (+ (get endorsement-count alumni-data) u1)
      })
      true
    )
    
    ;; Update reputation if endorsed is graduate
    (match (map-get? graduates endorsed)
      graduate-data (map-set graduates endorsed {
        credit-received: (get credit-received graduate-data),
        registered-at: (get registered-at graduate-data),
        graduation-year: (get graduation-year graduate-data),
        verified: (get verified graduate-data),
        reputation-score: (+ (get reputation-score graduate-data) rating),
        milestone-count: (get milestone-count graduate-data)
      })
      true
    )
    
    (ok true)
  )
)

;; Create a community credit pool
(define-public (create-credit-pool (name (string-ascii 100)) (description (string-ascii 500)) (target-amount uint))
  (let
    (
      (caller tx-sender)
      (pool-id (var-get pool-nonce))
    )
    (asserts! (> target-amount u0) err-invalid-amount)
    
    (map-set credit-pools pool-id {
      name: name,
      description: description,
      total-credits: u0,
      target-amount: target-amount,
      created-by: caller,
      active: true,
      beneficiary-count: u0
    })
    
    (var-set pool-nonce (+ pool-id u1))
    (ok pool-id)
  )
)

;; Contribute to a credit pool
(define-public (contribute-to-pool (pool-id uint) (amount uint))
  (let
    (
      (caller tx-sender)
      (alumni-data (unwrap! (map-get? alumni caller) err-not-alumni))
      (pool-data (unwrap! (map-get? credit-pools pool-id) err-pool-not-found))
      (current-contribution (default-to u0 (map-get? pool-contributions {pool-id: pool-id, contributor: caller})))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (get credit-balance alumni-data) amount) err-insufficient-credit)
    (asserts! (get active pool-data) err-pool-not-found)
    
    ;; Deduct from alumni balance
    (map-set alumni caller {
      credit-balance: (- (get credit-balance alumni-data) amount),
      total-delegated: (+ (get total-delegated alumni-data) amount),
      registered-at: (get registered-at alumni-data),
      verified: (get verified alumni-data),
      reputation-score: (+ (get reputation-score alumni-data) u2),
      endorsement-count: (get endorsement-count alumni-data)
    })
    
    ;; Update pool
    (map-set credit-pools pool-id (merge pool-data {
      total-credits: (+ (get total-credits pool-data) amount)
    }))
    
    ;; Record contribution
    (map-set pool-contributions {pool-id: pool-id, contributor: caller} (+ current-contribution amount))
    
    (ok true)
  )
)

;; Distribute pool credits to a graduate
(define-public (distribute-pool-credits (pool-id uint) (graduate-address principal) (amount uint))
  (let
    (
      (caller tx-sender)
      (pool-data (unwrap! (map-get? credit-pools pool-id) err-pool-not-found))
      (graduate-data (unwrap! (map-get? graduates graduate-address) err-not-graduate))
    )
    (asserts! (is-eq caller (get created-by pool-data)) err-owner-only)
    (asserts! (>= (get total-credits pool-data) amount) err-insufficient-credit)
    
    ;; Update pool
    (map-set credit-pools pool-id (merge pool-data {
      total-credits: (- (get total-credits pool-data) amount),
      beneficiary-count: (+ (get beneficiary-count pool-data) u1)
    }))
    
    ;; Award to graduate
    (map-set graduates graduate-address {
      credit-received: (+ (get credit-received graduate-data) amount),
      registered-at: (get registered-at graduate-data),
      graduation-year: (get graduation-year graduate-data),
      verified: (get verified graduate-data),
      reputation-score: (+ (get reputation-score graduate-data) u3),
      milestone-count: (get milestone-count graduate-data)
    })
    
    (ok true)
  )
)

;; Contract owner verifies alumni or graduate
(define-public (verify-member (member-address principal) (is-alumni-member bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (if is-alumni-member
      (match (map-get? alumni member-address)
        alumni-data (begin
          (map-set alumni member-address (merge alumni-data {verified: true}))
          (ok true)
        )
        err-not-alumni
      )
      (match (map-get? graduates member-address)
        graduate-data (begin
          (map-set graduates member-address (merge graduate-data {verified: true}))
          (ok true)
        )
        err-not-graduate
      )
    )
  )
)

;; Add verified university
(define-public (add-verified-university (university (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set verified-universities university true)
    (ok true)
  )
)
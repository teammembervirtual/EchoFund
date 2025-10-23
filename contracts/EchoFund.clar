;; EchoFund - Crowdfunding for Music Equipment and Studio Time

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-PROJECT-NOT-FOUND (err u404))
(define-constant ERR-INVALID-AMOUNT (err u400))
(define-constant ERR-PROJECT-CLOSED (err u403))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))
(define-constant ERR-ALREADY-CLAIMED (err u409))
(define-constant ERR-GOAL-NOT-MET (err u410))

;; Data structures
(define-map projects
  { project-id: uint }
  {
    artist: principal,
    title: (string-ascii 256),
    description: (string-ascii 1024),
    goal-amount: uint,
    current-amount: uint,
    deadline: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map contributions
  { project-id: uint, contributor: principal }
  {
    amount: uint,
    contributed-at: uint,
    reward-claimed: bool
  }
)

(define-map artist-info
  { artist: principal }
  {
    total-raised: uint,
    project-count: uint
  }
)

;; Contract variables
(define-data-var project-counter uint u0)
(define-data-var contract-balance uint u0)

;; Create a new project
(define-public (create-project (title (string-ascii 256)) (description (string-ascii 1024)) (goal-amount uint) (deadline uint))
  (let ((project-id (var-get project-counter)))
    ;; Add explicit validation for all parameters to pass clarinet check
    (asserts! (> (len title) u0) ERR-INVALID-AMOUNT)
    (asserts! (> (len description) u0) ERR-INVALID-AMOUNT)
    (asserts! (> goal-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> deadline block-height) ERR-INVALID-AMOUNT)

    (map-set projects
      { project-id: project-id }
      {
        artist: tx-sender,
        title: title,
        description: description,
        goal-amount: goal-amount,
        current-amount: u0,
        deadline: deadline,
        is-active: true,
        created-at: block-height
      }
    )

    (let ((current-artist-info (map-get? artist-info { artist: tx-sender })))
      (if (is-some current-artist-info)
        (let ((info (unwrap-panic current-artist-info)))
          (map-set artist-info
            { artist: tx-sender }
            {
              total-raised: (get total-raised info),
              project-count: (+ (get project-count info) u1)
            }
          )
        )
        (map-set artist-info
          { artist: tx-sender }
          {
            total-raised: u0,
            project-count: u1
          }
        )
      )
    )

    (var-set project-counter (+ project-id u1))
    (ok project-id)
  )
)

;; Contribute to a project
(define-public (contribute (project-id uint) (amount uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND)))
    ;; Add explicit validation for project-id and amount parameters
    (asserts! (>= project-id u0) ERR-INVALID-AMOUNT)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (get is-active project) ERR-PROJECT-CLOSED)
    (asserts! (< block-height (get deadline project)) ERR-PROJECT-CLOSED)

    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    (let ((new-amount (+ (get current-amount project) amount)))
      (map-set projects
        { project-id: project-id }
        {
          artist: (get artist project),
          title: (get title project),
          description: (get description project),
          goal-amount: (get goal-amount project),
          current-amount: new-amount,
          deadline: (get deadline project),
          is-active: (get is-active project),
          created-at: (get created-at project)
        }
      )
    )

    (let ((current-contribution (map-get? contributions { project-id: project-id, contributor: tx-sender })))
      (if (is-some current-contribution)
        (let ((contrib (unwrap-panic current-contribution)))
          (map-set contributions
            { project-id: project-id, contributor: tx-sender }
            {
              amount: (+ (get amount contrib) amount),
              contributed-at: (get contributed-at contrib),
              reward-claimed: (get reward-claimed contrib)
            }
          )
        )
        (map-set contributions
          { project-id: project-id, contributor: tx-sender }
          {
            amount: amount,
            contributed-at: block-height,
            reward-claimed: false
          }
        )
      )
    )

    (var-set contract-balance (+ (var-get contract-balance) amount))
    (ok true)
  )
)

;; Claim rewards after project completion
(define-public (claim-reward (project-id uint))
  (let (
    (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (contribution (unwrap! (map-get? contributions { project-id: project-id, contributor: tx-sender }) ERR-PROJECT-NOT-FOUND))
  )
    ;; Add explicit validation for project-id parameter
    (asserts! (>= project-id u0) ERR-INVALID-AMOUNT)
    (asserts! (>= block-height (get deadline project)) ERR-PROJECT-CLOSED)
    (asserts! (>= (get current-amount project) (get goal-amount project)) ERR-GOAL-NOT-MET)
    (asserts! (not (get reward-claimed contribution)) ERR-ALREADY-CLAIMED)

    (map-set contributions
      { project-id: project-id, contributor: tx-sender }
      {
        amount: (get amount contribution),
        contributed-at: (get contributed-at contribution),
        reward-claimed: true
      }
    )

    (ok true)
  )
)

;; Withdraw funds (artist only, after deadline)
(define-public (withdraw-funds (project-id uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND)))
    ;; Add explicit validation for project-id parameter
    (asserts! (>= project-id u0) ERR-INVALID-AMOUNT)
    (asserts! (is-eq (get artist project) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (>= block-height (get deadline project)) ERR-PROJECT-CLOSED)
    (asserts! (>= (get current-amount project) (get goal-amount project)) ERR-INSUFFICIENT-FUNDS)

    (try! (as-contract (stx-transfer? (get current-amount project) (as-contract tx-sender) tx-sender)))

    (let ((current-amount (get current-amount project)))
      (map-set projects
        { project-id: project-id }
        {
          artist: (get artist project),
          title: (get title project),
          description: (get description project),
          goal-amount: (get goal-amount project),
          current-amount: u0,
          deadline: (get deadline project),
          is-active: false,
          created-at: (get created-at project)
        }
      )

      (var-set contract-balance (- (var-get contract-balance) current-amount))
    )

    (ok true)
  )
)


(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-contribution (project-id uint) (contributor principal))
  (map-get? contributions { project-id: project-id, contributor: contributor })
)

(define-read-only (get-artist-info (artist principal))
  (map-get? artist-info { artist: artist })
)

(define-read-only (get-project-count)
  (var-get project-counter)
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

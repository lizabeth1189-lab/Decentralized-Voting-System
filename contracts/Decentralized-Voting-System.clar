(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-poll-not-found (err u101))
(define-constant err-poll-ended (err u102))
(define-constant err-poll-not-started (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-invalid-option (err u105))
(define-constant err-poll-still-active (err u106))
(define-constant err-unauthorized (err u107))

(define-data-var poll-nonce uint u0)

(define-map polls
  { poll-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    start-block: uint,
    end-block: uint,
    option-count: uint,
    total-votes: uint,
    is-active: bool
  }
)

(define-map poll-options
  { poll-id: uint, option-id: uint }
  {
    description: (string-ascii 200),
    vote-count: uint
  }
)

(define-map votes
  { poll-id: uint, voter: principal }
  {
    option-id: uint,
    voted-at: uint
  }
)

(define-map voter-history
  { voter: principal, index: uint }
  { poll-id: uint }
)

(define-map voter-poll-count
  { voter: principal }
  { count: uint }
)

(define-read-only (get-poll (poll-id uint))
  (map-get? polls { poll-id: poll-id })
)

(define-read-only (get-poll-option (poll-id uint) (option-id uint))
  (map-get? poll-options { poll-id: poll-id, option-id: option-id })
)

(define-read-only (get-vote (poll-id uint) (voter principal))
  (map-get? votes { poll-id: poll-id, voter: voter })
)

(define-read-only (has-voted (poll-id uint) (voter principal))
  (is-some (map-get? votes { poll-id: poll-id, voter: voter }))
)

(define-read-only (get-current-block)
  stacks-block-height
)

(define-read-only (is-poll-active (poll-id uint))
  (match (map-get? polls { poll-id: poll-id })
    poll-data
      (and 
        (get is-active poll-data)
        (>= stacks-block-height (get start-block poll-data))
        (< stacks-block-height (get end-block poll-data))
      )
    false
  )
)

(define-read-only (get-poll-results (poll-id uint))
  (match (map-get? polls { poll-id: poll-id })
    poll-data
      (ok {
        poll-id: poll-id,
        title: (get title poll-data),
        total-votes: (get total-votes poll-data),
        option-count: (get option-count poll-data),
        is-ended: (>= stacks-block-height (get end-block poll-data))
      })
    (err err-poll-not-found)
  )
)

(define-read-only (get-voter-poll-count (voter principal))
  (default-to { count: u0 } (map-get? voter-poll-count { voter: voter }))
)

(define-public (create-poll 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration uint)
  (option1 (string-ascii 200))
  (option2 (string-ascii 200))
  (option3 (optional (string-ascii 200)))
  (option4 (optional (string-ascii 200)))
)
  (let
    (
      (poll-id (var-get poll-nonce))
      (start-block stacks-block-height)
      (end-block (+ stacks-block-height duration))
      (opt3-exists (is-some option3))
      (opt4-exists (is-some option4))
      (option-count (+ u2 (if opt3-exists u1 u0) (if opt4-exists u1 u0)))
    )
    (map-set polls
      { poll-id: poll-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        start-block: start-block,
        end-block: end-block,
        option-count: option-count,
        total-votes: u0,
        is-active: true
      }
    )
    (map-set poll-options { poll-id: poll-id, option-id: u1 } { description: option1, vote-count: u0 })
    (map-set poll-options { poll-id: poll-id, option-id: u2 } { description: option2, vote-count: u0 })
    (if opt3-exists
      (map-set poll-options { poll-id: poll-id, option-id: u3 } { description: (unwrap-panic option3), vote-count: u0 })
      true
    )
    (if opt4-exists
      (map-set poll-options { poll-id: poll-id, option-id: u4 } { description: (unwrap-panic option4), vote-count: u0 })
      true
    )
    (var-set poll-nonce (+ poll-id u1))
    (ok poll-id)
  )
)

(define-public (cast-vote (poll-id uint) (option-id uint))
  (let
    (
      (poll-data (unwrap! (map-get? polls { poll-id: poll-id }) err-poll-not-found))
      (option-data (unwrap! (map-get? poll-options { poll-id: poll-id, option-id: option-id }) err-invalid-option))
      (voter-count-data (get-voter-poll-count tx-sender))
    )
    (asserts! (get is-active poll-data) err-poll-ended)
    (asserts! (>= stacks-block-height (get start-block poll-data)) err-poll-not-started)
    (asserts! (< stacks-block-height (get end-block poll-data)) err-poll-ended)
    (asserts! (is-none (map-get? votes { poll-id: poll-id, voter: tx-sender })) err-already-voted)
    (asserts! (<= option-id (get option-count poll-data)) err-invalid-option)
    
    (map-set votes
      { poll-id: poll-id, voter: tx-sender }
      { option-id: option-id, voted-at: stacks-block-height }
    )
    
    (map-set poll-options
      { poll-id: poll-id, option-id: option-id }
      { 
        description: (get description option-data),
        vote-count: (+ (get vote-count option-data) u1)
      }
    )
    
    (map-set polls
      { poll-id: poll-id }
      (merge poll-data { total-votes: (+ (get total-votes poll-data) u1) })
    )
    
    (map-set voter-history
      { voter: tx-sender, index: (get count voter-count-data) }
      { poll-id: poll-id }
    )
    
    (map-set voter-poll-count
      { voter: tx-sender }
      { count: (+ (get count voter-count-data) u1) }
    )
    
    (ok true)
  )
)

(define-public (end-poll (poll-id uint))
  (let
    (
      (poll-data (unwrap! (map-get? polls { poll-id: poll-id }) err-poll-not-found))
    )
    (asserts! (is-eq tx-sender (get creator poll-data)) err-unauthorized)
    (asserts! (get is-active poll-data) err-poll-ended)
    (asserts! (>= stacks-block-height (get end-block poll-data)) err-poll-still-active)
    
    (map-set polls
      { poll-id: poll-id }
      (merge poll-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (cancel-poll (poll-id uint))
  (let
    (
      (poll-data (unwrap! (map-get? polls { poll-id: poll-id }) err-poll-not-found))
    )
    (asserts! (is-eq tx-sender (get creator poll-data)) err-unauthorized)
    (asserts! (get is-active poll-data) err-poll-ended)
    
    (map-set polls
      { poll-id: poll-id }
      (merge poll-data { is-active: false })
    )
    (ok true)
  )
)


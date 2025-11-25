;; GasWise - Gas Optimizer Smart Contract
;; A decentralized gas price oracle and optimization service for the Stacks blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-price (err u101))
(define-constant err-invalid-congestion (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-not-found (err u105))

;; Data Variables
(define-data-var base-fee uint u1000) ;; Base fee in microSTX
(define-data-var congestion-multiplier uint u150) ;; 1.5x multiplier (150%)
(define-data-var oracle-count uint u0)

;; Data Maps
(define-map gas-prices
  { block-height: uint }
  {
    low-priority: uint,
    medium-priority: uint,
    high-priority: uint,
    congestion-level: uint,
    timestamp: uint
  }
)

(define-map oracles
  { oracle: principal }
  { active: bool, reports-submitted: uint }
)

(define-map user-preferences
  { user: principal }
  {
    max-gas-price: uint,
    auto-optimize: bool,
    preferred-priority: (string-ascii 10)
  }
)

(define-map transaction-queue
  { tx-id: (buff 32) }
  {
    sender: principal,
    suggested-fee: uint,
    priority: (string-ascii 10),
    timestamp: uint,
    executed: bool
  }
)

;; Read-only functions

(define-read-only (get-current-gas-prices)
  (let ((current-height stacks-block-height))
    (default-to
      {
        low-priority: (var-get base-fee),
        medium-priority: (* (var-get base-fee) u2),
        high-priority: (* (var-get base-fee) u3),
        congestion-level: u50,
        timestamp: u0
      }
      (map-get? gas-prices { block-height: current-height })
    )
  )
)

(define-read-only (get-optimal-fee (priority (string-ascii 10)))
  (let ((prices (get-current-gas-prices)))
    (if (is-eq priority "low")
      (ok (get low-priority prices))
      (if (is-eq priority "medium")
        (ok (get medium-priority prices))
        (if (is-eq priority "high")
          (ok (get high-priority prices))
          (ok (get medium-priority prices))
        )
      )
    )
  )
)

(define-read-only (get-user-preferences (user principal))
  (default-to
    {
      max-gas-price: u10000000,
      auto-optimize: false,
      preferred-priority: "medium"
    }
    (map-get? user-preferences { user: user })
  )
)

(define-read-only (estimate-transaction-cost (priority (string-ascii 10)) (complexity uint))
  (let ((base-price (unwrap! (get-optimal-fee priority) (err u0))))
    (ok (* base-price complexity))
  )
)

(define-read-only (get-congestion-level)
  (ok (get congestion-level (get-current-gas-prices)))
)

(define-read-only (is-oracle (address principal))
  (match (map-get? oracles { oracle: address })
    oracle-data (ok (get active oracle-data))
    (ok false)
  )
)

;; Public functions

(define-public (register-oracle)
  (let ((existing-oracle (map-get? oracles { oracle: tx-sender })))
    (asserts! (is-none existing-oracle) err-already-registered)
    (map-set oracles
      { oracle: tx-sender }
      { active: true, reports-submitted: u0 }
    )
    (var-set oracle-count (+ (var-get oracle-count) u1))
    (ok true)
  )
)

(define-public (submit-gas-report 
    (low uint) 
    (medium uint) 
    (high uint) 
    (congestion uint))
  (let ((oracle-data (unwrap! (map-get? oracles { oracle: tx-sender }) err-unauthorized)))
    (asserts! (get active oracle-data) err-unauthorized)
    (asserts! (and (> low u0) (> medium low) (> high medium)) err-invalid-price)
    (asserts! (<= congestion u100) err-invalid-congestion)
    
    (map-set gas-prices
      { block-height: stacks-block-height }
      {
        low-priority: low,
        medium-priority: medium,
        high-priority: high,
        congestion-level: congestion,
        timestamp: stacks-block-height
      }
    )
    
    (map-set oracles
      { oracle: tx-sender }
      { 
        active: true, 
        reports-submitted: (+ (get reports-submitted oracle-data) u1)
      }
    )
    (ok true)
  )
)

(define-public (set-user-preferences 
    (max-gas uint) 
    (auto-opt bool) 
    (priority (string-ascii 10)))
  (begin
    (map-set user-preferences
      { user: tx-sender }
      {
        max-gas-price: max-gas,
        auto-optimize: auto-opt,
        preferred-priority: priority
      }
    )
    (ok true)
  )
)

(define-public (queue-transaction 
    (tx-id (buff 32)) 
    (priority (string-ascii 10)))
  (let ((suggested-fee (unwrap! (get-optimal-fee priority) err-invalid-price)))
    (map-set transaction-queue
      { tx-id: tx-id }
      {
        sender: tx-sender,
        suggested-fee: suggested-fee,
        priority: priority,
        timestamp: stacks-block-height,
        executed: false
      }
    )
    (ok suggested-fee)
  )
)

(define-public (mark-transaction-executed (tx-id (buff 32)))
  (let ((tx-data (unwrap! (map-get? transaction-queue { tx-id: tx-id }) err-not-found)))
    (asserts! (is-eq (get sender tx-data) tx-sender) err-unauthorized)
    (map-set transaction-queue
      { tx-id: tx-id }
      (merge tx-data { executed: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (update-base-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-fee u0) err-invalid-price)
    (var-set base-fee new-fee)
    (ok true)
  )
)

(define-public (update-congestion-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-multiplier u100) err-invalid-price)
    (var-set congestion-multiplier new-multiplier)
    (ok true)
  )
)

(define-public (deactivate-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let ((oracle-data (unwrap! (map-get? oracles { oracle: oracle }) err-not-found)))
      (map-set oracles
        { oracle: oracle }
        (merge oracle-data { active: false })
      )
      (ok true)
    )
  )
)
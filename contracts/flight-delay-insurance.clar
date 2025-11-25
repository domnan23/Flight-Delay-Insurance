(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-policy-expired (err u103))
(define-constant err-claim-already-processed (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-invalid-flight-status (err u106))
(define-constant err-policy-not-active (err u107))
(define-constant err-unauthorized (err u108))
(define-constant err-contract-paused (err u109))

(define-data-var next-policy-id uint u1)
(define-data-var total-premiums uint u0)
(define-data-var total-payouts uint u0)
(define-data-var oracle-address principal tx-sender)
(define-data-var is-paused bool false)

(define-map policies uint {
    holder: principal,
    flight-number: (string-ascii 10),
    departure-date: uint,
    premium-paid: uint,
    coverage-amount: uint,
    status: (string-ascii 20),
    created-at: uint,
    expires-at: uint
})

(define-map flight-status {flight-number: (string-ascii 10), departure-date: uint} {
    delay-minutes: uint,
    status: (string-ascii 20),
    updated-at: uint
})

(define-map policy-claims uint {
    policy-id: uint,
    claim-amount: uint,
    processed: bool,
    processed-at: uint
})

(define-read-only (get-policy (policy-id uint))
    (map-get? policies policy-id)
)

(define-read-only (get-flight-status (flight-number (string-ascii 10)) (departure-date uint))
    (map-get? flight-status {flight-number: flight-number, departure-date: departure-date})
)

(define-read-only (get-policy-claim (policy-id uint))
    (map-get? policy-claims policy-id)
)

(define-read-only (get-next-policy-id)
    (var-get next-policy-id)
)

(define-read-only (get-contract-stats)
    {
        total-premiums: (var-get total-premiums),
        total-payouts: (var-get total-payouts),
        active-policies: (var-get next-policy-id)
    }
)

(define-read-only (get-paused)
    (var-get is-paused)
)

(define-public (set-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set is-paused paused)
        (ok paused)
    )
)

(define-private (calculate-payout (delay-minutes uint) (coverage-amount uint))
    (if (>= delay-minutes u120)
        coverage-amount
        (if (>= delay-minutes u60)
            (/ (* coverage-amount u50) u100)
            u0
        )
    )
)

(define-public (create-policy (flight-number (string-ascii 10)) (departure-date uint) (coverage-amount uint))
    (let (
        (policy-id (var-get next-policy-id))
        (premium (/ (* coverage-amount u10) u100))
        (expires-at (+ stacks-block-height u1440))
    )
        (asserts! (not (var-get is-paused)) err-contract-paused)
        (asserts! (> coverage-amount u0) err-invalid-amount)
        (asserts! (> departure-date stacks-block-height) err-policy-expired)
        (try! (stx-transfer? premium tx-sender (as-contract tx-sender)))
        
        (map-set policies policy-id {
            holder: tx-sender,
            flight-number: flight-number,
            departure-date: departure-date,
            premium-paid: premium,
            coverage-amount: coverage-amount,
            status: "active",
            created-at: stacks-block-height,
            expires-at: expires-at
        })
        
        (var-set next-policy-id (+ policy-id u1))
        (var-set total-premiums (+ (var-get total-premiums) premium))
        
        (ok policy-id)
    )
)

(define-public (update-flight-status (flight-number (string-ascii 10)) (departure-date uint) (delay-minutes uint) (flight-status-value (string-ascii 20)))
    (begin
        (asserts! (is-eq tx-sender (var-get oracle-address)) err-unauthorized)
        
        (map-set flight-status {flight-number: flight-number, departure-date: departure-date} {
            delay-minutes: delay-minutes,
            status: flight-status-value,
            updated-at: stacks-block-height
        })
        
        (ok true)
    )
)

(define-public (process-claim (policy-id uint))
    (let (
        (policy-data (unwrap! (get-policy policy-id) err-not-found))
        (flight-data (unwrap! (get-flight-status (get flight-number policy-data) (get departure-date policy-data)) err-not-found))
        (existing-claim (get-policy-claim policy-id))
        (payout-amount (calculate-payout (get delay-minutes flight-data) (get coverage-amount policy-data)))
    )
        (asserts! (not (var-get is-paused)) err-contract-paused)
        (asserts! (is-eq (get status policy-data) "active") err-policy-not-active)
        (asserts! (< stacks-block-height (get expires-at policy-data)) err-policy-expired)
        (asserts! (is-none existing-claim) err-claim-already-processed)
        (asserts! (> payout-amount u0) err-invalid-amount)
        
        (try! (as-contract (stx-transfer? payout-amount tx-sender (get holder policy-data))))
        
        (map-set policy-claims policy-id {
            policy-id: policy-id,
            claim-amount: payout-amount,
            processed: true,
            processed-at: stacks-block-height
        })
        
        (map-set policies policy-id 
            (merge policy-data { status: "claimed" })
        )
        
        (var-set total-payouts (+ (var-get total-payouts) payout-amount))
        
        (ok payout-amount)
    )
)

(define-public (cancel-policy (policy-id uint))
    (let (
        (policy-data (unwrap! (get-policy policy-id) err-not-found))
        (refund-amount (/ (get premium-paid policy-data) u2))
    )
        (asserts! (not (var-get is-paused)) err-contract-paused)
        (asserts! (is-eq tx-sender (get holder policy-data)) err-unauthorized)
        (asserts! (is-eq (get status policy-data) "active") err-policy-not-active)
        (asserts! (> (get departure-date policy-data) stacks-block-height) err-policy-expired)
        
        (try! (as-contract (stx-transfer? refund-amount tx-sender (get holder policy-data))))
        
        (map-set policies policy-id 
            (merge policy-data { status: "cancelled" })
        )
        
        (ok refund-amount)
    )
)

(define-public (set-oracle-address (new-oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set oracle-address new-oracle)
        (ok true)
    )
)

(define-public (withdraw-funds (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (var-get is-paused)) err-contract-paused)
        (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
        (ok amount)
    )
)

(define-read-only (get-oracle-address)
    (var-get oracle-address)
)

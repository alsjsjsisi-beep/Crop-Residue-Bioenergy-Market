;; Delivery Escrow Contract
;; Manages escrow and dispute resolution tied to weighbridge data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-not-found (err u301))
(define-constant err-unauthorized (err u302))
(define-constant err-already-exists (err u303))
(define-constant err-invalid-status (err u304))
(define-constant err-insufficient-funds (err u305))
(define-constant err-already-confirmed (err u306))
(define-constant err-dispute-active (err u307))
(define-constant err-invalid-data (err u308))

;; Status codes
(define-constant status-pending u0)
(define-constant status-in-transit u1)
(define-constant status-delivered u2)
(define-constant status-confirmed u3)
(define-constant status-disputed u4)
(define-constant status-resolved u5)
(define-constant status-cancelled u6)

;; Data Variables
(define-data-var escrow-id-nonce uint u0)
(define-data-var platform-fee-percentage uint u2)

;; Data Maps
(define-map escrows
  uint
  {
    lot-id: uint,
    buyer: principal,
    seller: principal,
    amount: uint,
    status: uint,
    created-at: uint,
    delivered-at: (optional uint),
    confirmed-at: (optional uint),
    weighbridge-hash: (optional (buff 32)),
    actual-weight: (optional uint),
    dispute-reason: (optional (string-ascii 256)),
    dispute-resolver: (optional principal)
  }
)

(define-map escrow-funds
  uint
  uint
)

(define-map user-escrows
  { user: principal, escrow-id: uint }
  bool
)

(define-map dispute-votes
  { escrow-id: uint, voter: principal }
  bool
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percentage)) u100)
)

(define-private (is-escrow-party (escrow-id uint) (user principal))
  (match (map-get? escrows escrow-id)
    escrow-data
      (or
        (is-eq user (get buyer escrow-data))
        (is-eq user (get seller escrow-data))
      )
    false
  )
)

;; Read-Only Functions
(define-read-only (get-escrow-details (escrow-id uint))
  (map-get? escrows escrow-id)
)

(define-read-only (get-escrow-status (escrow-id uint))
  (match (map-get? escrows escrow-id)
    escrow-data (ok (get status escrow-data))
    err-not-found
  )
)

(define-read-only (get-weighbridge-data (escrow-id uint))
  (match (map-get? escrows escrow-id)
    escrow-data (ok {
      hash: (get weighbridge-hash escrow-data),
      actual-weight: (get actual-weight escrow-data)
    })
    err-not-found
  )
)

(define-read-only (get-escrow-funds (escrow-id uint))
  (ok (map-get? escrow-funds escrow-id))
)

(define-read-only (get-total-escrows)
  (ok (var-get escrow-id-nonce))
)

(define-read-only (get-platform-fee-percentage)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (calculate-fee (amount uint))
  (ok (calculate-platform-fee amount))
)

;; Public Functions
(define-public (create-escrow
  (lot-id uint)
  (seller principal)
  (amount uint)
)
  (let
    (
      (new-escrow-id (+ (var-get escrow-id-nonce) u1))
      (platform-fee (calculate-platform-fee amount))
      (total-amount (+ amount platform-fee))
    )
    (asserts! (> amount u0) err-invalid-data)
    (asserts! (not (is-eq tx-sender seller)) err-unauthorized)
    
    (try! (stx-transfer? total-amount tx-sender (as-contract tx-sender)))
    
    (map-set escrows new-escrow-id {
      lot-id: lot-id,
      buyer: tx-sender,
      seller: seller,
      amount: amount,
      status: status-pending,
      created-at: stacks-block-height,
      delivered-at: none,
      confirmed-at: none,
      weighbridge-hash: none,
      actual-weight: none,
      dispute-reason: none,
      dispute-resolver: none
    })
    
    (map-set escrow-funds new-escrow-id total-amount)
    (map-set user-escrows { user: tx-sender, escrow-id: new-escrow-id } true)
    (map-set user-escrows { user: seller, escrow-id: new-escrow-id } true)
    
    (var-set escrow-id-nonce new-escrow-id)
    
    (ok new-escrow-id)
  )
)

(define-public (mark-in-transit (escrow-id uint))
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get seller escrow)) err-unauthorized)
    (asserts! (is-eq (get status escrow) status-pending) err-invalid-status)
    
    (map-set escrows escrow-id (merge escrow {
      status: status-in-transit
    }))
    
    (ok true)
  )
)

(define-public (submit-weighbridge-data
  (escrow-id uint)
  (weight-hash (buff 32))
  (actual-weight uint)
)
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get seller escrow)) err-unauthorized)
    (asserts! (is-eq (get status escrow) status-in-transit) err-invalid-status)
    (asserts! (> actual-weight u0) err-invalid-data)
    
    (map-set escrows escrow-id (merge escrow {
      status: status-delivered,
      delivered-at: (some stacks-block-height),
      weighbridge-hash: (some weight-hash),
      actual-weight: (some actual-weight)
    }))
    
    (ok true)
  )
)

(define-public (confirm-delivery (escrow-id uint))
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
      (funds (unwrap! (map-get? escrow-funds escrow-id) err-not-found))
      (platform-fee (calculate-platform-fee (get amount escrow)))
      (seller-amount (get amount escrow))
    )
    (asserts! (is-eq tx-sender (get buyer escrow)) err-unauthorized)
    (asserts! (is-eq (get status escrow) status-delivered) err-invalid-status)
    
    (try! (as-contract (stx-transfer? seller-amount tx-sender (get seller escrow))))
    (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
    
    (map-set escrows escrow-id (merge escrow {
      status: status-confirmed,
      confirmed-at: (some stacks-block-height)
    }))
    
    (map-delete escrow-funds escrow-id)
    
    (ok true)
  )
)

(define-public (initiate-dispute
  (escrow-id uint)
  (reason (string-ascii 256))
)
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
    )
    (asserts! (is-escrow-party escrow-id tx-sender) err-unauthorized)
    (asserts! 
      (or
        (is-eq (get status escrow) status-delivered)
        (is-eq (get status escrow) status-in-transit)
      )
      err-invalid-status
    )
    
    (map-set escrows escrow-id (merge escrow {
      status: status-disputed,
      dispute-reason: (some reason)
    }))
    
    (ok true)
  )
)

(define-public (resolve-dispute
  (escrow-id uint)
  (buyer-percentage uint)
)
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
      (funds (unwrap! (map-get? escrow-funds escrow-id) err-not-found))
      (amount (get amount escrow))
      (platform-fee (calculate-platform-fee amount))
      (buyer-amount (/ (* amount buyer-percentage) u100))
      (seller-amount (- amount buyer-amount))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-eq (get status escrow) status-disputed) err-invalid-status)
    (asserts! (<= buyer-percentage u100) err-invalid-data)
    
    (if (> buyer-amount u0)
      (try! (as-contract (stx-transfer? buyer-amount tx-sender (get buyer escrow))))
      true
    )
    
    (if (> seller-amount u0)
      (try! (as-contract (stx-transfer? seller-amount tx-sender (get seller escrow))))
      true
    )
    
    (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
    
    (map-set escrows escrow-id (merge escrow {
      status: status-resolved,
      dispute-resolver: (some tx-sender)
    }))
    
    (map-delete escrow-funds escrow-id)
    
    (ok true)
  )
)

(define-public (cancel-escrow (escrow-id uint))
  (let
    (
      (escrow (unwrap! (map-get? escrows escrow-id) err-not-found))
      (funds (unwrap! (map-get? escrow-funds escrow-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get buyer escrow)) err-unauthorized)
    (asserts! (is-eq (get status escrow) status-pending) err-invalid-status)
    
    (try! (as-contract (stx-transfer? funds tx-sender (get buyer escrow))))
    
    (map-set escrows escrow-id (merge escrow {
      status: status-cancelled
    }))
    
    (map-delete escrow-funds escrow-id)
    
    (ok true)
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (<= new-fee u10) err-invalid-data)
    
    (var-set platform-fee-percentage new-fee)
    
    (ok true)
  )
)

;; title: delivery-escrow
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


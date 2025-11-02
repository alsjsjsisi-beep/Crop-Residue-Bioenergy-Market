;; Residue Lot NFT Contract
;; Tokenizes baled agricultural residues with quality and composition data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-listed (err u103))
(define-constant err-not-listed (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-invalid-data (err u106))

;; Data Variables
(define-data-var lot-id-nonce uint u0)

;; Data Maps
(define-map lots
  uint
  {
    owner: principal,
    moisture-percentage: uint,
    bale-type: (string-ascii 50),
    bale-count: uint,
    avg-bale-weight: uint,
    total-weight: uint,
    attestation-id: (optional uint),
    created-at: uint
  }
)

(define-map lot-listings
  uint
  {
    price: uint,
    seller: principal,
    listed-at: uint
  }
)

(define-map owner-lots
  { owner: principal, lot-id: uint }
  bool
)

;; NFT Definition
(define-non-fungible-token residue-lot uint)

;; Private Functions
(define-private (is-lot-owner (lot-id uint) (user principal))
  (match (nft-get-owner? residue-lot lot-id)
    owner (is-eq owner user)
    false
  )
)

;; Read-Only Functions
(define-read-only (get-lot-data (lot-id uint))
  (map-get? lots lot-id)
)

(define-read-only (get-owner (lot-id uint))
  (ok (nft-get-owner? residue-lot lot-id))
)

(define-read-only (get-listing-price (lot-id uint))
  (ok (map-get? lot-listings lot-id))
)

(define-read-only (get-total-lots)
  (ok (var-get lot-id-nonce))
)

(define-read-only (is-listed (lot-id uint))
  (is-some (map-get? lot-listings lot-id))
)

(define-read-only (get-lot-owner (lot-id uint))
  (nft-get-owner? residue-lot lot-id)
)

;; Public Functions
(define-public (mint-lot 
  (moisture uint)
  (bale-type (string-ascii 50))
  (bale-count uint)
  (avg-weight uint)
  (total-weight uint)
)
  (let
    (
      (new-lot-id (+ (var-get lot-id-nonce) u1))
    )
    (asserts! (> moisture u0) err-invalid-data)
    (asserts! (<= moisture u100) err-invalid-data)
    (asserts! (> bale-count u0) err-invalid-data)
    (asserts! (> avg-weight u0) err-invalid-data)
    (asserts! (> total-weight u0) err-invalid-data)
    
    (try! (nft-mint? residue-lot new-lot-id tx-sender))
    
    (map-set lots new-lot-id {
      owner: tx-sender,
      moisture-percentage: moisture,
      bale-type: bale-type,
      bale-count: bale-count,
      avg-bale-weight: avg-weight,
      total-weight: total-weight,
      attestation-id: none,
      created-at: stacks-block-height
    })
    
    (map-set owner-lots { owner: tx-sender, lot-id: new-lot-id } true)
    (var-set lot-id-nonce new-lot-id)
    
    (ok new-lot-id)
  )
)

(define-public (transfer-lot (lot-id uint) (recipient principal))
  (begin
    (asserts! (is-lot-owner lot-id tx-sender) err-unauthorized)
    (asserts! (not (is-listed lot-id)) err-already-listed)
    
    (try! (nft-transfer? residue-lot lot-id tx-sender recipient))
    
    (map-delete owner-lots { owner: tx-sender, lot-id: lot-id })
    (map-set owner-lots { owner: recipient, lot-id: lot-id } true)
    
    (match (map-get? lots lot-id)
      lot-data (begin
        (map-set lots lot-id (merge lot-data { owner: recipient }))
        (ok true)
      )
      err-not-found
    )
  )
)

(define-public (list-for-sale (lot-id uint) (price uint))
  (let
    (
      (lot-owner (unwrap! (nft-get-owner? residue-lot lot-id) err-not-found))
    )
    (asserts! (is-eq tx-sender lot-owner) err-unauthorized)
    (asserts! (> price u0) err-invalid-price)
    (asserts! (not (is-listed lot-id)) err-already-listed)
    
    (map-set lot-listings lot-id {
      price: price,
      seller: tx-sender,
      listed-at: stacks-block-height
    })
    
    (ok true)
  )
)

(define-public (unlist-lot (lot-id uint))
  (let
    (
      (listing (unwrap! (map-get? lot-listings lot-id) err-not-listed))
    )
    (asserts! (is-eq tx-sender (get seller listing)) err-unauthorized)
    
    (map-delete lot-listings lot-id)
    (ok true)
  )
)

(define-public (update-lot-data 
  (lot-id uint)
  (moisture uint)
  (bale-count uint)
  (avg-weight uint)
  (total-weight uint)
)
  (let
    (
      (lot-data (unwrap! (map-get? lots lot-id) err-not-found))
    )
    (asserts! (is-lot-owner lot-id tx-sender) err-unauthorized)
    (asserts! (> moisture u0) err-invalid-data)
    (asserts! (<= moisture u100) err-invalid-data)
    (asserts! (> bale-count u0) err-invalid-data)
    (asserts! (> avg-weight u0) err-invalid-data)
    (asserts! (> total-weight u0) err-invalid-data)
    
    (map-set lots lot-id (merge lot-data {
      moisture-percentage: moisture,
      bale-count: bale-count,
      avg-bale-weight: avg-weight,
      total-weight: total-weight
    }))
    
    (ok true)
  )
)

(define-public (attach-attestation (lot-id uint) (attestation-id uint))
  (let
    (
      (lot-data (unwrap! (map-get? lots lot-id) err-not-found))
    )
    (asserts! (is-lot-owner lot-id tx-sender) err-unauthorized)
    
    (map-set lots lot-id (merge lot-data {
      attestation-id: (some attestation-id)
    }))
    
    (ok true)
  )
)

(define-public (purchase-lot (lot-id uint))
  (let
    (
      (listing (unwrap! (map-get? lot-listings lot-id) err-not-listed))
      (price (get price listing))
      (seller (get seller listing))
    )
    (asserts! (not (is-eq tx-sender seller)) err-unauthorized)
    
    (try! (stx-transfer? price tx-sender seller))
    (try! (nft-transfer? residue-lot lot-id seller tx-sender))
    
    (map-delete lot-listings lot-id)
    (map-delete owner-lots { owner: seller, lot-id: lot-id })
    (map-set owner-lots { owner: tx-sender, lot-id: lot-id } true)
    
    (match (map-get? lots lot-id)
      lot-data (begin
        (map-set lots lot-id (merge lot-data { owner: tx-sender }))
        (ok true)
      )
      err-not-found
    )
  )
)

;; title: residue-lot-nft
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


;; BloodX - Blockchain Blood Bank Smart Contract
;; A decentralized blood donation incentive platform that tokenizes donations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-invalid-blood-type (err u104))
(define-constant err-donation-too-soon (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-insufficient-tokens (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-not-registered (err u109))
(define-constant err-invalid-donation-id (err u110))

;; Token constants
(define-constant base-donation-reward u100)
(define-constant rare-blood-bonus u50)
(define-constant frequent-donor-bonus u25)
(define-constant min-donation-interval u56) ;; 56 days in block height approximation

;; Blood type constants
(define-constant blood-type-a-pos u1)
(define-constant blood-type-a-neg u2)
(define-constant blood-type-b-pos u3)
(define-constant blood-type-b-neg u4)
(define-constant blood-type-ab-pos u5)
(define-constant blood-type-ab-neg u6)
(define-constant blood-type-o-pos u7)
(define-constant blood-type-o-neg u8)

;; Data Variables
(define-data-var next-donation-id uint u1)
(define-data-var total-donations uint u0)
(define-data-var total-tokens-issued uint u0)
(define-data-var redemption-rate uint u10) ;; tokens per unit of benefit

;; Data Maps

;; Donor registration and profile
(define-map donors
  principal
  {
    name: (string-ascii 50),
    blood-type: uint,
    donation-count: uint,
    total-tokens: uint,
    last-donation-block: uint,
    registered-at: uint,
    active: bool
  }
)

;; Blood bank registration
(define-map blood-banks
  principal
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    verified: bool,
    total-collections: uint,
    registered-at: uint,
    active: bool
  }
)

;; Individual donation records
(define-map donations
  uint
  {
    donor: principal,
    blood-bank: principal,
    blood-type: uint,
    amount-ml: uint,
    tokens-awarded: uint,
    donation-block: uint,
    verified: bool
  }
)

;; Blood inventory tracking by blood bank and type
(define-map inventory
  { bank: principal, blood-type: uint }
  { units: uint, last-updated: uint }
)

;; Token balances (for redemption tracking)
(define-map token-balances
  principal
  uint
)

;; Donor donation history (mapping donation IDs to donors)
(define-map donor-donations
  { donor: principal, index: uint }
  uint
)

;; Read-only functions

(define-read-only (get-donor (donor-address principal))
  (map-get? donors donor-address)
)

(define-read-only (get-blood-bank (bank-address principal))
  (map-get? blood-banks bank-address)
)

(define-read-only (get-donation (donation-id uint))
  (map-get? donations donation-id)
)

(define-read-only (get-inventory (bank-address principal) (blood-type uint))
  (map-get? inventory { bank: bank-address, blood-type: blood-type })
)

(define-read-only (get-token-balance (account principal))
  (default-to u0 (map-get? token-balances account))
)

(define-read-only (get-total-donations)
  (var-get total-donations)
)

(define-read-only (get-total-tokens-issued)
  (var-get total-tokens-issued)
)

(define-read-only (get-redemption-rate)
  (var-get redemption-rate)
)

(define-read-only (is-donor-registered (donor-address principal))
  (is-some (map-get? donors donor-address))
)

(define-read-only (is-blood-bank-verified (bank-address principal))
  (match (map-get? blood-banks bank-address)
    bank-info (get verified bank-info)
    false
  )
)

(define-read-only (is-valid-blood-type (blood-type uint))
  (and (>= blood-type u1) (<= blood-type u8))
)

(define-read-only (is-rare-blood-type (blood-type uint))
  (or (is-eq blood-type blood-type-o-neg)
      (is-eq blood-type blood-type-ab-neg)
      (is-eq blood-type blood-type-b-neg)
      (is-eq blood-type blood-type-a-neg))
)

(define-read-only (can-donate (donor-address principal))
  (match (map-get? donors donor-address)
    donor-info
      (let
        (
          (last-block (get last-donation-block donor-info))
        )
        (if (is-eq last-block u0)
          true
          (>= (- stacks-block-height last-block) min-donation-interval)
        )
      )
    false
  )
)

(define-read-only (calculate-donation-reward (blood-type uint) (donation-count uint))
  (let
    (
      (base-reward base-donation-reward)
      (rare-bonus (if (is-rare-blood-type blood-type) rare-blood-bonus u0))
      (frequency-bonus (if (is-eq (mod donation-count u5) u0) frequent-donor-bonus u0))
    )
    (+ base-reward rare-bonus frequency-bonus)
  )
)

;; Public functions

;; Register as a blood donor
(define-public (register-donor (name (string-ascii 50)) (blood-type uint))
  (let
    (
      (donor-address tx-sender)
    )
    (asserts! (is-valid-blood-type blood-type) err-invalid-blood-type)
    (asserts! (is-none (map-get? donors donor-address)) err-already-exists)
    (ok (map-set donors donor-address {
      name: name,
      blood-type: blood-type,
      donation-count: u0,
      total-tokens: u0,
      last-donation-block: u0,
      registered-at: stacks-block-height,
      active: true
    }))
  )
)

;; Register as a blood bank
(define-public (register-blood-bank (name (string-ascii 100)) (location (string-ascii 200)))
  (let
    (
      (bank-address tx-sender)
    )
    (asserts! (is-none (map-get? blood-banks bank-address)) err-already-exists)
    (ok (map-set blood-banks bank-address {
      name: name,
      location: location,
      verified: false,
      total-collections: u0,
      registered-at: stacks-block-height,
      active: true
    }))
  )
)

;; Verify a blood bank (owner only)
(define-public (verify-blood-bank (bank-address principal))
  (let
    (
      (bank-info (unwrap! (map-get? blood-banks bank-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set blood-banks bank-address (merge bank-info { verified: true })))
  )
)

;; Record a blood donation
(define-public (record-donation (donor-address principal) (amount-ml uint))
  (let
    (
      (bank-address tx-sender)
      (bank-info (unwrap! (map-get? blood-banks bank-address) err-not-found))
      (donor-info (unwrap! (map-get? donors donor-address) err-not-registered))
      (donation-id (var-get next-donation-id))
      (new-donation-count (+ (get donation-count donor-info) u1))
      (reward-tokens (calculate-donation-reward (get blood-type donor-info) new-donation-count))
    )
    ;; Validate blood bank is verified
    (asserts! (get verified bank-info) err-not-verified)
    ;; Validate donation amount
    (asserts! (> amount-ml u0) err-invalid-amount)
    ;; Check donation eligibility
    (asserts! (can-donate donor-address) err-donation-too-soon)
    
    ;; Record the donation
    (map-set donations donation-id {
      donor: donor-address,
      blood-bank: bank-address,
      blood-type: (get blood-type donor-info),
      amount-ml: amount-ml,
      tokens-awarded: reward-tokens,
      donation-block: stacks-block-height,
      verified: true
    })
    
    ;; Update donor information
    (map-set donors donor-address (merge donor-info {
      donation-count: new-donation-count,
      total-tokens: (+ (get total-tokens donor-info) reward-tokens),
      last-donation-block: stacks-block-height
    }))
    
    ;; Update blood bank statistics
    (map-set blood-banks bank-address (merge bank-info {
      total-collections: (+ (get total-collections bank-info) u1)
    }))
    
    ;; Update token balance
    (map-set token-balances donor-address 
      (+ (get-token-balance donor-address) reward-tokens))
    
    ;; Update inventory
    (let
      (
        (blood-type (get blood-type donor-info))
        (current-inventory (default-to { units: u0, last-updated: u0 }
          (map-get? inventory { bank: bank-address, blood-type: blood-type })))
      )
      (map-set inventory 
        { bank: bank-address, blood-type: blood-type }
        { 
          units: (+ (get units current-inventory) (/ amount-ml u450)),
          last-updated: stacks-block-height 
        })
    )
    
    ;; Update donor donation history
    (map-set donor-donations 
      { donor: donor-address, index: (- new-donation-count u1) }
      donation-id)
    
    ;; Update global statistics
    (var-set next-donation-id (+ donation-id u1))
    (var-set total-donations (+ (var-get total-donations) u1))
    (var-set total-tokens-issued (+ (var-get total-tokens-issued) reward-tokens))
    
    (ok donation-id)
  )
)

;; Transfer tokens to another user
(define-public (transfer-tokens (recipient principal) (amount uint))
  (let
    (
      (sender-balance (get-token-balance tx-sender))
      (recipient-balance (get-token-balance recipient))
    )
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set token-balances tx-sender (- sender-balance amount))
    (map-set token-balances recipient (+ recipient-balance amount))
    
    (ok true)
  )
)

;; Redeem tokens for benefits
(define-public (redeem-tokens (amount uint))
  (let
    (
      (sender-balance (get-token-balance tx-sender))
    )
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set token-balances tx-sender (- sender-balance amount))
    
    (ok true)
  )
)

;; Update inventory (blood bank only)
(define-public (update-inventory (blood-type uint) (units uint))
  (let
    (
      (bank-address tx-sender)
      (bank-info (unwrap! (map-get? blood-banks bank-address) err-not-found))
    )
    (asserts! (get verified bank-info) err-not-verified)
    (asserts! (is-valid-blood-type blood-type) err-invalid-blood-type)
    
    (ok (map-set inventory 
      { bank: bank-address, blood-type: blood-type }
      { units: units, last-updated: stacks-block-height }))
  )
)

;; Deactivate donor account
(define-public (deactivate-donor)
  (let
    (
      (donor-info (unwrap! (map-get? donors tx-sender) err-not-found))
    )
    (ok (map-set donors tx-sender (merge donor-info { active: false })))
  )
)

;; Reactivate donor account
(define-public (reactivate-donor)
  (let
    (
      (donor-info (unwrap! (map-get? donors tx-sender) err-not-found))
    )
    (ok (map-set donors tx-sender (merge donor-info { active: true })))
  )
)

;; Update redemption rate (owner only)
(define-public (set-redemption-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-amount)
    (ok (var-set redemption-rate new-rate))
  )
)

;; Emergency pause blood bank (owner only)
(define-public (pause-blood-bank (bank-address principal))
  (let
    (
      (bank-info (unwrap! (map-get? blood-banks bank-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set blood-banks bank-address (merge bank-info { active: false })))
  )
)

;; Unpause blood bank (owner only)
(define-public (unpause-blood-bank (bank-address principal))
  (let
    (
      (bank-info (unwrap! (map-get? blood-banks bank-address) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set blood-banks bank-address (merge bank-info { active: true })))
  )
)

;; title: blood-bank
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


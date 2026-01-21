;; Contract Helper - High-level abstraction support contract
;; Provides storage and utility functions for testing library abstractions

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-PRINCIPAL (err u103))

(define-map user-balances principal uint)
(define-map contract-metadata 
  { key: (string-ascii 64) }
  { value: (string-ascii 256) }
)

(define-data-var total-supply uint u0)
(define-data-var contract-owner principal tx-sender)

;; Read-only functions for testing abstractions
(define-read-only (get-balance (owner principal))
  (default-to u0 (map-get? user-balances owner))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-metadata (key (string-ascii 64)))
  (map-get? contract-metadata { key: key })
)

(define-read-only (get-contract-owner)
  (ok (var-get contract-owner))
)

;; Public functions for testing contract interactions
(define-public (mint-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (let ((current-balance (get-balance recipient)))
      (map-set user-balances recipient (+ current-balance amount))
      (var-set total-supply (+ (var-get total-supply) amount))
      (ok true)
    )
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (let ((sender-balance (get-balance sender)))
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (map-set user-balances sender (- sender-balance amount))
    (map-set user-balances recipient (+ (get-balance recipient) amount))
    (ok true)
  )
)

(define-public (burn-tokens (amount uint) (owner principal))
  (let ((current-balance (get-balance owner)))
    (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (map-set user-balances owner (- current-balance amount))
    (var-set total-supply (- (var-get total-supply) amount))
    (ok true)
  )
)

(define-public (set-metadata (key (string-ascii 64)) (value (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (map-set contract-metadata { key: key } { value: value })
    (ok true)
  )
)

(define-public (update-owner (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)
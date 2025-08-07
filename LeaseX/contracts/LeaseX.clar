;; LeaseX Agreement Smart Contract
;; Define error constants
(define-constant ERR-ACCESS-DENIED (err u300))
(define-constant ERR-PROPERTY-OCCUPIED (err u301))
(define-constant ERR-ACCOUNT-DEFICIT (err u302))
(define-constant ERR-LEASE-EXPIRED (err u303))
(define-constant ERR-RENT-NOT-DUE (err u304))

;; Define data maps
(define-map rental-agreements 
  { property-id: uint }
  {
    landlord: principal,
    tenant: (optional principal),
    monthly-rent: uint,
    deposit-rate: uint,
    lease-period: uint,
    move-in-block: (optional uint),
    agreement-status: (string-ascii 20)
  }
)

(define-map tenant-accounts principal uint)

;; Initialize property counter
(define-data-var property-counter uint u0)

;; Define functions
(define-public (list-property (monthly-rent uint) (deposit-rate uint) (lease-period uint))
  (let ((property-id (+ (var-get property-counter) u1)))
    (map-set rental-agreements 
      { property-id: property-id }
      {
        landlord: tx-sender,
        tenant: none,
        monthly-rent: monthly-rent,
        deposit-rate: deposit-rate,
        lease-period: lease-period,
        move-in-block: none,
        agreement-status: "AVAILABLE"
      }
    )
    (var-set property-counter property-id)
    (ok property-id)
  )
)

(define-public (rent-property (property-id uint))
  (let (
    (agreement (unwrap! (map-get? rental-agreements { property-id: property-id }) ERR-LEASE-EXPIRED))
    (tenant-account (default-to u0 (map-get? tenant-accounts tx-sender)))
  )
    (asserts! (is-none (get tenant agreement)) ERR-PROPERTY-OCCUPIED)
    (asserts! (>= tenant-account (get monthly-rent agreement)) ERR-ACCOUNT-DEFICIT)
    
    (map-set rental-agreements { property-id: property-id }
      (merge agreement { 
        tenant: (some tx-sender),
        move-in-block: (some stacks-block-height),
        agreement-status: "OCCUPIED"
      })
    )
    (map-set tenant-accounts tx-sender (- tenant-account (get monthly-rent agreement)))
    (map-set tenant-accounts (get landlord agreement) (+ (default-to u0 (map-get? tenant-accounts (get landlord agreement))) (get monthly-rent agreement)))
    (ok true)
  )
)

(define-public (settle-lease (property-id uint))
  (let (
    (agreement (unwrap! (map-get? rental-agreements { property-id: property-id }) ERR-LEASE-EXPIRED))
    (landlord-account (default-to u0 (map-get? tenant-accounts tx-sender)))
    (final-payment (+ (get monthly-rent agreement) (/ (* (get monthly-rent agreement) (get deposit-rate agreement)) u100)))
  )
    (asserts! (is-eq (get landlord agreement) tx-sender) ERR-ACCESS-DENIED)
    (asserts! (is-eq (get agreement-status agreement) "OCCUPIED") ERR-LEASE-EXPIRED)
    (asserts! (>= (- stacks-block-height (unwrap! (get move-in-block agreement) ERR-LEASE-EXPIRED)) (get lease-period agreement)) ERR-RENT-NOT-DUE)
    (asserts! (>= landlord-account final-payment) ERR-ACCOUNT-DEFICIT)
    
    (map-set tenant-accounts tx-sender (- landlord-account final-payment))
    (map-set tenant-accounts (unwrap! (get tenant agreement) ERR-LEASE-EXPIRED) (+ (default-to u0 (map-get? tenant-accounts (unwrap! (get tenant agreement) ERR-LEASE-EXPIRED))) final-payment))
    (map-set rental-agreements { property-id: property-id } (merge agreement { agreement-status: "SETTLED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-rental-agreement (property-id uint))
  (map-get? rental-agreements { property-id: property-id })
)

(define-read-only (get-account-balance (user principal))
  (default-to u0 (map-get? tenant-accounts user))
)
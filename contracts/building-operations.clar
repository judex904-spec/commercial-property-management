(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))

(define-map tenant-services
  { tenant-id: (string-ascii 50) }
  {
    tenant-name: principal,
    unit-number: (string-ascii 20),
    lease-start: uint,
    lease-end: uint,
    service-requests: (list 10 (string-ascii 50)),
    status: (string-ascii 20)
  }
)

(define-map maintenance-coordination
  { maintenance-id: (string-ascii 50) }
  {
    requester: principal,
    unit-affected: (string-ascii 20),
    issue-type: (string-ascii 100),
    priority: uint,
    assigned-vendor: (optional principal),
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map financial-records
  { record-id: (string-ascii 50) }
  {
    transaction-type: (string-ascii 50),
    tenant-id: (string-ascii 50),
    amount: uint,
    description: (string-ascii 200),
    timestamp: uint,
    category: (string-ascii 50)
  }
)

(define-map operational-reports
  { report-id: (string-ascii 50) }
  {
    report-period: (string-ascii 50),
    occupancy-rate: uint,
    revenue-total: uint,
    expenses-total: uint,
    maintenance-count: uint,
    generated-by: principal,
    created-at: uint
  }
)

(define-public (register-tenant
  (tenant-id (string-ascii 50))
  (unit-number (string-ascii 20))
  (lease-start uint)
  (lease-end uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set tenant-services
      { tenant-id: tenant-id }
      {
        tenant-name: tx-sender,
        unit-number: unit-number,
        lease-start: lease-start,
        lease-end: lease-end,
        service-requests: (list),
        status: "active"
      }
    ))
  )
)

(define-public (create-maintenance-request
  (maintenance-id (string-ascii 50))
  (unit-affected (string-ascii 20))
  (issue-type (string-ascii 100))
  (priority uint))
  (begin
    (asserts! (<= priority u5) err-unauthorized)
    (ok (map-set maintenance-coordination
      { maintenance-id: maintenance-id }
      {
        requester: tx-sender,
        unit-affected: unit-affected,
        issue-type: issue-type,
        priority: priority,
        assigned-vendor: none,
        status: "pending",
        created-at: stacks-block-height,
        completed-at: none
      }
    ))
  )
)

(define-public (assign-maintenance-vendor
  (maintenance-id (string-ascii 50))
  (vendor principal))
  (let ((maintenance (unwrap! (map-get? maintenance-coordination { maintenance-id: maintenance-id }) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set maintenance-coordination
      { maintenance-id: maintenance-id }
      (merge maintenance {
        assigned-vendor: (some vendor),
        status: "assigned"
      })
    ))
  )
)

(define-public (complete-maintenance
  (maintenance-id (string-ascii 50)))
  (let ((maintenance (unwrap! (map-get? maintenance-coordination { maintenance-id: maintenance-id }) err-not-found)))
    (asserts! 
      (or 
        (is-eq tx-sender contract-owner)
        (is-eq (some tx-sender) (get assigned-vendor maintenance))
      )
      err-unauthorized
    )
    (ok (map-set maintenance-coordination
      { maintenance-id: maintenance-id }
      (merge maintenance {
        status: "completed",
        completed-at: (some stacks-block-height)
      })
    ))
  )
)

(define-public (record-financial-transaction
  (record-id (string-ascii 50))
  (transaction-type (string-ascii 50))
  (tenant-id (string-ascii 50))
  (amount uint)
  (description (string-ascii 200))
  (category (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set financial-records
      { record-id: record-id }
      {
        transaction-type: transaction-type,
        tenant-id: tenant-id,
        amount: amount,
        description: description,
        timestamp: stacks-block-height,
        category: category
      }
    ))
  )
)

(define-public (generate-operational-report
  (report-id (string-ascii 50))
  (report-period (string-ascii 50))
  (occupancy-rate uint)
  (revenue-total uint)
  (expenses-total uint)
  (maintenance-count uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= occupancy-rate u100) err-unauthorized)
    (ok (map-set operational-reports
      { report-id: report-id }
      {
        report-period: report-period,
        occupancy-rate: occupancy-rate,
        revenue-total: revenue-total,
        expenses-total: expenses-total,
        maintenance-count: maintenance-count,
        generated-by: tx-sender,
        created-at: stacks-block-height
      }
    ))
  )
)

(define-read-only (get-tenant-info (tenant-id (string-ascii 50)))
  (ok (map-get? tenant-services { tenant-id: tenant-id }))
)

(define-read-only (get-maintenance-request (maintenance-id (string-ascii 50)))
  (ok (map-get? maintenance-coordination { maintenance-id: maintenance-id }))
)

(define-read-only (get-financial-record (record-id (string-ascii 50)))
  (ok (map-get? financial-records { record-id: record-id }))
)

(define-read-only (get-operational-report (report-id (string-ascii 50)))
  (ok (map-get? operational-reports { report-id: report-id }))
)


;; title: building-operations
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


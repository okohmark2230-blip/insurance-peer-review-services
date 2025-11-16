(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_NOT_FOUND (err u2))
(define-constant ERR_INVALID_STATUS (err u3))

(define-map claims
  { id: uint }
  { file-hash: (string-ascii 128), reviewer: principal, status: (string-ascii 16), created-at: uint }
)

(define-map assessments
  { claim-id: uint }
  { liability-rating: uint, settlement-amount: uint, expert-approved: bool, assessment-date: uint }
)

(define-map expert-testimony
  { claim-id: uint, expert: principal }
  { testimony-hash: (string-ascii 256), testimony-date: uint }
)

(define-read-only (get-claim (id uint))
  (map-get? claims { id: id })
)

(define-read-only (get-assessment (claim-id uint))
  (map-get? assessments { claim-id: claim-id })
)

(define-read-only (get-testimony (claim-id uint) (expert principal))
  (map-get? expert-testimony { claim-id: claim-id, expert: expert })
)

(define-public (submit-claim (id uint) (file-hash (string-ascii 128)))
  (begin
    (map-insert claims
      { id: id }
      { file-hash: file-hash, reviewer: tx-sender, status: "pending", created-at: block-height }
    )
    (ok id)
  )
)

(define-public (assess-liability (claim-id uint) (rating uint))
  (let
    ((claim (unwrap! (map-get? claims { id: claim-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get reviewer claim)) ERR_UNAUTHORIZED)
    (map-insert assessments
      { claim-id: claim-id }
      { liability-rating: rating, settlement-amount: (* rating u1000), expert-approved: false, assessment-date: block-height }
    )
    (ok true)
  )
)

(define-public (recommend-settlement (claim-id uint) (amount uint))
  (let
    ((assessment (unwrap! (map-get? assessments { claim-id: claim-id }) ERR_NOT_FOUND)))
    (map-set assessments
      { claim-id: claim-id }
      { liability-rating: (get liability-rating assessment), settlement-amount: amount, expert-approved: false, assessment-date: (get assessment-date assessment) }
    )
    (ok true)
  )
)

(define-public (submit-expert-testimony (claim-id uint) (testimony-hash (string-ascii 256)))
  (begin
    (map-insert expert-testimony
      { claim-id: claim-id, expert: tx-sender }
      { testimony-hash: testimony-hash, testimony-date: block-height }
    )
    (ok true)
  )
)

(define-public (approve-assessment (claim-id uint))
  (let
    ((assessment (unwrap! (map-get? assessments { claim-id: claim-id }) ERR_NOT_FOUND)))
    (map-set assessments
      { claim-id: claim-id }
      { liability-rating: (get liability-rating assessment), settlement-amount: (get settlement-amount assessment), expert-approved: true, assessment-date: (get assessment-date assessment) }
    )
    (ok true)
  )
)

(define-public (update-claim-status (claim-id uint) (new-status (string-ascii 16)))
  (let
    ((claim (unwrap! (map-get? claims { id: claim-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get reviewer claim)) ERR_UNAUTHORIZED)
    (map-set claims
      { id: claim-id }
      { file-hash: (get file-hash claim), reviewer: (get reviewer claim), status: new-status, created-at: (get created-at claim) }
    )
    (ok true)
  )
)


;; title: claim-review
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


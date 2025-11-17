(define-constant CONTRACT_OWNER tx-sender)

(define-data-var total-feedback uint u0)
(define-data-var platform-active bool true)

(define-map feedback-records
    { principal: principal, id: uint }
    { rating: uint, timestamp: uint, status: (string-ascii 20) }
)

(define-map customer-insights
    { customer-id: principal }
    { total-feedback-count: uint, avg-rating: uint }
)

(define-public (submit-feedback (rating uint) (feedback-id uint))
    (begin
        (asserts! (var-get platform-active) (err u1))
        (asserts! (and (>= rating u1) (<= rating u5)) (err u2))
        (map-set feedback-records
            { principal: tx-sender, id: feedback-id }
            { rating: rating, timestamp: u1, status: "submitted" }
        )
        (var-set total-feedback (+ (var-get total-feedback) u1))
        (ok true)
    )
)

(define-read-only (get-feedback (customer principal) (feedback-id uint))
    (map-get? feedback-records { principal: customer, id: feedback-id })
)

(define-read-only (get-total-feedback)
    (var-get total-feedback)
)

(define-public (toggle-platform-status)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) (err u3))
        (var-set platform-active (not (var-get platform-active)))
        (ok true)
    )
)


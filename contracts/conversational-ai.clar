
(define-map users
  { user-id: principal }
  { name: (string-ascii 50), account-balance: uint, queries-count: uint, created-date: uint }
)

(define-map chat-sessions
  { session-id: uint }
  { user: principal, topic: (string-ascii 40), transaction-type: (string-ascii 20), status: (string-ascii 20) }
)

(define-map transaction-requests
  { request-id: uint }
  { user: principal, amount: uint, recipient: principal, intent: (string-ascii 50), approved: bool }
)

(define-map user-preferences
  { user-id: principal }
  { language: (string-ascii 20), notification-enabled: bool, response-timeout: uint }
)

(define-data-var session-counter uint u0)
(define-data-var request-counter uint u0)

(define-public (register-user (user-id principal) (name (string-ascii 50)) (initial-balance uint))
  (begin
    (map-insert users { user-id: user-id } { name: name, account-balance: initial-balance, queries-count: u0, created-date: u0 })
    (map-insert user-preferences { user-id: user-id } { language: "en", notification-enabled: true, response-timeout: u30 })
    (ok true)
  )
)

(define-public (start-chat-session (user principal) (topic (string-ascii 40)) (transaction-type (string-ascii 20)))
  (begin
    (let ((session-id (var-get session-counter)))
      (map-insert chat-sessions { session-id: session-id } { user: user, topic: topic, transaction-type: transaction-type, status: "active" })
      (var-set session-counter (+ session-id u1))
      (ok session-id)
    )
  )
)

(define-public (submit-transaction-request (user principal) (amount uint) (recipient principal) (intent (string-ascii 50)))
  (begin
    (let ((request-id (var-get request-counter)))
      (map-insert transaction-requests { request-id: request-id } { user: user, amount: amount, recipient: recipient, intent: intent, approved: false })
      (var-set request-counter (+ request-id u1))
      (ok request-id)
    )
  )
)

(define-public (approve-transaction (request-id uint))
  (match (map-get? transaction-requests { request-id: request-id })
    req (begin
      (map-set transaction-requests { request-id: request-id } (merge req { approved: true }))
      (ok true)
    )
    (err u1)
  )
)

(define-public (end-chat-session (session-id uint))
  (match (map-get? chat-sessions { session-id: session-id })
    session (begin
      (map-set chat-sessions { session-id: session-id } (merge session { status: "closed" }))
      (ok true)
    )
    (err u1)
  )
)

(define-read-only (get-user (user-id principal))
  (map-get? users { user-id: user-id })
)

(define-read-only (get-chat-session (session-id uint))
  (map-get? chat-sessions { session-id: session-id })
)

(define-read-only (get-transaction-request (request-id uint))
  (map-get? transaction-requests { request-id: request-id })
)

(define-read-only (get-user-preferences (user-id principal))
  (map-get? user-preferences { user-id: user-id })
)


;; title: GameDevelopment
;; version: 1.0.0
;; summary: Multi-signature wallet for game funding
;; description: A multi-signature wallet smart contract requiring both developer and publisher approval for fund disbursement

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-proposal-not-found (err u102))
(define-constant err-already-approved (err u103))
(define-constant err-proposal-not-approved (err u104))
(define-constant err-proposal-already-executed (err u105))
(define-constant err-insufficient-balance (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-role-already-assigned (err u108))
(define-constant err-transfer-failed (err u109))

;; data vars
(define-data-var developer principal tx-sender)
(define-data-var publisher principal tx-sender)
(define-data-var proposal-count uint u0)

;; data maps
(define-map proposals
    uint
    {
        proposer: principal,
        recipient: principal,
        amount: uint,
        description: (string-ascii 256),
        developer-approved: bool,
        publisher-approved: bool,
        executed: bool,
        created-at: uint
    }
)

(define-map deposits
    principal
    uint
)

;; private functions
(define-private (is-developer (caller principal))
    (is-eq caller (var-get developer))
)

(define-private (is-publisher (caller principal))
    (is-eq caller (var-get publisher))
)

(define-private (is-authorized (caller principal))
    (or (is-developer caller) (is-publisher caller))
)

;; read only functions
(define-read-only (get-developer)
    (ok (var-get developer))
)

(define-read-only (get-publisher)
    (ok (var-get publisher))
)

(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

(define-read-only (get-contract-balance)
    (ok (stx-get-balance (as-contract tx-sender)))
)

(define-read-only (get-deposit (account principal))
    (ok (default-to u0 (map-get? deposits account)))
)

(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

(define-read-only (is-proposal-approved (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok (and (get developer-approved proposal)
                         (get publisher-approved proposal)))
        (ok false)
    )
)

;; public functions
(define-public (set-developer (new-developer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-eq new-developer (var-get publisher))) err-role-already-assigned)
        (ok (var-set developer new-developer))
    )
)

(define-public (set-publisher (new-publisher principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-eq new-publisher (var-get developer))) err-role-already-assigned)
        (ok (var-set publisher new-publisher))
    )
)

(define-public (deposit (amount uint))
    (let
        (
            (current-deposit (default-to u0 (map-get? deposits tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (map-set deposits tx-sender (+ current-deposit amount))
        (ok true)
    )
)

(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (contract-balance (stx-get-balance (as-contract tx-sender)))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= contract-balance amount) err-insufficient-balance)
        (map-set proposals proposal-id {
            proposer: tx-sender,
            recipient: recipient,
            amount: amount,
            description: description,
            developer-approved: false,
            publisher-approved: false,
            executed: false,
            created-at: block-height
        })
        (var-set proposal-count proposal-id)
        (ok proposal-id)
    )
)

(define-public (approve-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)

        (if (is-developer tx-sender)
            (begin
                (asserts! (not (get developer-approved proposal)) err-already-approved)
                (map-set proposals proposal-id
                    (merge proposal { developer-approved: true })
                )
                (ok true)
            )
            (if (is-publisher tx-sender)
                (begin
                    (asserts! (not (get publisher-approved proposal)) err-already-approved)
                    (map-set proposals proposal-id
                        (merge proposal { publisher-approved: true })
                    )
                    (ok true)
                )
                err-not-authorized
            )
        )
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (contract-balance (stx-get-balance (as-contract tx-sender)))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (get developer-approved proposal) err-proposal-not-approved)
        (asserts! (get publisher-approved proposal) err-proposal-not-approved)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (>= contract-balance (get amount proposal)) err-insufficient-balance)

        (match (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal)))
            success (begin
                (map-set proposals proposal-id
                    (merge proposal { executed: true })
                )
                (ok true)
            )
            error err-transfer-failed
        )
    )
)

(define-public (emergency-withdraw)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (let
            (
                (balance (stx-get-balance (as-contract tx-sender)))
            )
            (asserts! (> balance u0) err-insufficient-balance)
            (match (as-contract (stx-transfer? balance tx-sender contract-owner))
                success (ok balance)
                error err-transfer-failed
            )
        )
    )
)

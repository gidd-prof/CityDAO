;; title: CityDAO
;; version: 1.0.0
;; summary: Urban planning coordination with community infrastructure voting
;; description: A decentralized autonomous organization for managing city infrastructure
;; proposals and enabling community-driven decision making through on-chain voting.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-voting-closed (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-proposal-active (err u105))
(define-constant err-insufficient-votes (err u106))

;; Minimum votes required for a proposal to be valid
(define-constant min-votes-required u10)

;; Voting period in blocks (approximately 1 week at 10 min/block)
(define-constant voting-period u1008)

;; data vars
(define-data-var proposal-count uint u0)

;; data maps
;; Stores proposal details
(define-map proposals
    { proposal-id: uint }
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        start-block: uint,
        end-block: uint,
        yes-votes: uint,
        no-votes: uint,
        executed: bool,
        approved: bool
    }
)

;; Tracks who voted on which proposal
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool }
)

;; Tracks community members and their voting power
(define-map members
    { member: principal }
    { voting-power: uint, joined-at: uint }
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

;; Get vote for a specific voter on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get member information
(define-read-only (get-member (member principal))
    (map-get? members { member: member })
)

;; Get current proposal count
(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

;; Check if voting is still active for a proposal
(define-read-only (is-voting-active (proposal-id uint))
    (match (get-proposal proposal-id)
        proposal (ok (< stacks-block-height (get end-block proposal)))
        (err err-not-found)
    )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (get-proposal proposal-id)
        proposal (ok {
            yes-votes: (get yes-votes proposal),
            no-votes: (get no-votes proposal),
            total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
            approved: (get approved proposal),
            executed: (get executed proposal)
        })
        (err err-not-found)
    )
)

;; public functions

;; Register as a community member
(define-public (register-member)
    (let
        (
            (caller tx-sender)
        )
        (ok (map-set members
            { member: caller }
            { voting-power: u1, joined-at: stacks-block-height }
        ))
    )
)

;; Create a new infrastructure proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50))
)
    (let
        (
            (new-proposal-id (+ (var-get proposal-count) u1))
            (caller tx-sender)
        )
        ;; Ensure caller is a registered member
        (asserts! (is-some (get-member caller)) err-unauthorized)

        ;; Create the proposal
        (map-set proposals
            { proposal-id: new-proposal-id }
            {
                proposer: caller,
                title: title,
                description: description,
                category: category,
                start-block: stacks-block-height,
                end-block: (+ stacks-block-height voting-period),
                yes-votes: u0,
                no-votes: u0,
                executed: false,
                approved: false
            }
        )

        ;; Increment proposal count
        (var-set proposal-count new-proposal-id)
        (ok new-proposal-id)
    )
)

;; Cast a vote on a proposal
(define-public (cast-vote (proposal-id uint) (vote-yes bool))
    (let
        (
            (caller tx-sender)
            (proposal (unwrap! (get-proposal proposal-id) err-not-found))
            (member-data (unwrap! (get-member caller) err-unauthorized))
            (voting-power (get voting-power member-data))
        )
        ;; Check if voting is still active
        (asserts! (< stacks-block-height (get end-block proposal)) err-voting-closed)

        ;; Check if already voted
        (asserts! (is-none (get-vote proposal-id caller)) err-already-voted)

        ;; Record the vote
        (map-set votes
            { proposal-id: proposal-id, voter: caller }
            { vote: vote-yes }
        )

        ;; Update vote count in proposal
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                yes-votes: (if vote-yes
                    (+ (get yes-votes proposal) voting-power)
                    (get yes-votes proposal)
                ),
                no-votes: (if vote-yes
                    (get no-votes proposal)
                    (+ (get no-votes proposal) voting-power)
                )
            })
        )

        (ok true)
    )
)

;; Execute proposal after voting period ends
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (get-proposal proposal-id) err-not-found))
            (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
        )
        ;; Check if voting period has ended
        (asserts! (>= stacks-block-height (get end-block proposal)) err-proposal-active)

        ;; Check if not already executed
        (asserts! (not (get executed proposal)) err-proposal-active)

        ;; Check if minimum votes reached
        (asserts! (>= total-votes min-votes-required) err-insufficient-votes)

        ;; Determine if proposal is approved (more yes than no votes)
        (let
            (
                (is-approved (> (get yes-votes proposal) (get no-votes proposal)))
            )
            ;; Update proposal status
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal {
                    executed: true,
                    approved: is-approved
                })
            )

            (ok is-approved)
        )
    )
)

;; Update member voting power (only contract owner)
(define-public (update-voting-power (member principal) (new-power uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (get-member member)) err-not-found)

        (ok (map-set members
            { member: member }
            (merge (unwrap-panic (get-member member)) { voting-power: new-power })
        ))
    )
)

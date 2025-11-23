;; title: GrainFlow
;; version: 1.0.0
;; summary: A smart contract for tokenizing grain and cereal crop batches
;; description: Tokenizes grain batches with on-chain records to verify origin and agricultural quality

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-batch-not-found (err u102))
(define-constant err-batch-already-exists (err u103))
(define-constant err-invalid-quality-score (err u104))
(define-constant err-batch-already-transferred (err u105))

;; data vars
;;
(define-data-var batch-id-nonce uint u0)

;; data maps
;;
;; Map to store grain batch information
(define-map grain-batches
    { batch-id: uint }
    {
        owner: principal,
        grain-type: (string-ascii 50),
        origin: (string-ascii 100),
        harvest-date: uint,
        quantity-kg: uint,
        quality-score: uint,
        organic-certified: bool,
        created-at: uint,
        last-updated: uint
    }
)

;; Map to track batch verification status
(define-map batch-verifications
    { batch-id: uint }
    {
        verified-by: principal,
        verification-date: uint,
        notes: (string-ascii 256)
    }
)

;; Map to track batch transfer history
(define-map batch-transfers
    { batch-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        transfer-date: uint,
        price-ustx: uint
    }
)

;; Map to track transfer count per batch
(define-map batch-transfer-count
    { batch-id: uint }
    { count: uint }
)

;; public functions
;;

;; Create a new grain batch token
(define-public (create-batch
    (grain-type (string-ascii 50))
    (origin (string-ascii 100))
    (harvest-date uint)
    (quantity-kg uint)
    (quality-score uint)
    (organic-certified bool))
    (let
        (
            (new-batch-id (+ (var-get batch-id-nonce) u1))
        )
        ;; Validate quality score (0-100)
        (asserts! (<= quality-score u100) err-invalid-quality-score)

        ;; Create the batch
        (map-set grain-batches
            { batch-id: new-batch-id }
            {
                owner: tx-sender,
                grain-type: grain-type,
                origin: origin,
                harvest-date: harvest-date,
                quantity-kg: quantity-kg,
                quality-score: quality-score,
                organic-certified: organic-certified,
                created-at: stacks-block-height,
                last-updated: stacks-block-height
            }
        )

        ;; Initialize transfer count
        (map-set batch-transfer-count
            { batch-id: new-batch-id }
            { count: u0 }
        )

        ;; Increment nonce
        (var-set batch-id-nonce new-batch-id)

        (ok new-batch-id)
    )
)

;; Transfer batch ownership
(define-public (transfer-batch (batch-id uint) (recipient principal) (price-ustx uint))
    (let
        (
            (batch (unwrap! (map-get? grain-batches { batch-id: batch-id }) err-batch-not-found))
            (transfer-count-data (unwrap! (map-get? batch-transfer-count { batch-id: batch-id }) err-batch-not-found))
            (current-transfer-count (get count transfer-count-data))
        )
        ;; Check if sender is the current owner
        (asserts! (is-eq tx-sender (get owner batch)) err-not-authorized)

        ;; Record transfer in history
        (map-set batch-transfers
            { batch-id: batch-id, transfer-index: current-transfer-count }
            {
                from: tx-sender,
                to: recipient,
                transfer-date: stacks-block-height,
                price-ustx: price-ustx
            }
        )

        ;; Update transfer count
        (map-set batch-transfer-count
            { batch-id: batch-id }
            { count: (+ current-transfer-count u1) }
        )

        ;; Update batch owner
        (map-set grain-batches
            { batch-id: batch-id }
            (merge batch {
                owner: recipient,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Verify batch quality (contract owner or authorized verifier)
(define-public (verify-batch (batch-id uint) (notes (string-ascii 256)))
    (let
        (
            (batch (unwrap! (map-get? grain-batches { batch-id: batch-id }) err-batch-not-found))
        )
        ;; Only contract owner can verify for now
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Record verification
        (map-set batch-verifications
            { batch-id: batch-id }
            {
                verified-by: tx-sender,
                verification-date: stacks-block-height,
                notes: notes
            }
        )

        (ok true)
    )
)

;; Update batch quality score (only current owner)
(define-public (update-quality-score (batch-id uint) (new-quality-score uint))
    (let
        (
            (batch (unwrap! (map-get? grain-batches { batch-id: batch-id }) err-batch-not-found))
        )
        ;; Validate quality score
        (asserts! (<= new-quality-score u100) err-invalid-quality-score)

        ;; Check if sender is the current owner
        (asserts! (is-eq tx-sender (get owner batch)) err-not-authorized)

        ;; Update quality score
        (map-set grain-batches
            { batch-id: batch-id }
            (merge batch {
                quality-score: new-quality-score,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get batch information
(define-read-only (get-batch (batch-id uint))
    (ok (map-get? grain-batches { batch-id: batch-id }))
)

;; Get batch verification info
(define-read-only (get-batch-verification (batch-id uint))
    (ok (map-get? batch-verifications { batch-id: batch-id }))
)

;; Get batch transfer history entry
(define-read-only (get-batch-transfer (batch-id uint) (transfer-index uint))
    (ok (map-get? batch-transfers { batch-id: batch-id, transfer-index: transfer-index }))
)

;; Get total number of transfers for a batch
(define-read-only (get-transfer-count (batch-id uint))
    (ok (map-get? batch-transfer-count { batch-id: batch-id }))
)

;; Check if user owns a specific batch
(define-read-only (is-batch-owner (batch-id uint) (user principal))
    (match (map-get? grain-batches { batch-id: batch-id })
        batch (ok (is-eq user (get owner batch)))
        (ok false)
    )
)

;; Get current batch ID nonce
(define-read-only (get-current-batch-id)
    (ok (var-get batch-id-nonce))
)

;; Check if batch is organic certified
(define-read-only (is-organic-certified (batch-id uint))
    (match (map-get? grain-batches { batch-id: batch-id })
        batch (ok (get organic-certified batch))
        (ok false)
    )
)

;; Get batch quality score
(define-read-only (get-quality-score (batch-id uint))
    (match (map-get? grain-batches { batch-id: batch-id })
        batch (ok (some (get quality-score batch)))
        (ok none)
    )
)

;; private functions
;;

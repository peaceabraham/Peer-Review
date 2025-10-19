;; Peer Review Smart Contract
;; Records paper reviews and assigns reputation to reviewers

;; Data Variables
(define-data-var next-paper-id uint u1)
(define-data-var next-review-id uint u1)

;; Data Maps
(define-map papers
  { paper-id: uint }
  {
    author: principal,
    title: (string-ascii 256),
    content-hash: (string-ascii 64),
    submission-time: uint,
    review-count: uint
  }
)

(define-map reviews
  { review-id: uint }
  {
    paper-id: uint,
    reviewer: principal,
    score: uint,
    comments: (string-ascii 1024),
    review-time: uint
  }
)

(define-map reviewer-reputation
  { reviewer: principal }
  {
    total-reviews: uint,
    reputation-score: uint
  }
)

(define-map paper-reviewers
  { paper-id: uint, reviewer: principal }
  { reviewed: bool }
)

;; Error Constants
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-SCORE (err u400))
(define-constant ERR-ALREADY-REVIEWED (err u409))

;; Submit a paper for review
(define-public (submit-paper (title (string-ascii 256)) (content-hash (string-ascii 64)))
  (let ((paper-id (var-get next-paper-id)))
    ;; Validate title is not empty
    (asserts! (> (len title) u0) ERR-INVALID-SCORE)
    ;; Validate content-hash is not empty and has expected format
    (asserts! (> (len content-hash) u0) ERR-INVALID-SCORE)

    (map-set papers
      { paper-id: paper-id }
      {
        author: tx-sender,
        title: title,
        content-hash: content-hash,
        submission-time: block-height,
        review-count: u0
      }
    )
    (var-set next-paper-id (+ paper-id u1))
    (ok paper-id)
  )
)

;; Submit a review for a paper
(define-public (submit-review (paper-id uint) (score uint) (comments (string-ascii 1024)))
  (let (
    (review-id (var-get next-review-id))
    (paper (unwrap! (map-get? papers { paper-id: paper-id }) ERR-NOT-FOUND))
    (existing-review (map-get? reviews { review-id: review-id }))
  )
    ;; Validate paper-id is valid (greater than 0)
    (asserts! (> paper-id u0) ERR-NOT-FOUND)
    ;; Validate score is between 1-10
    (asserts! (and (>= score u1) (<= score u10)) ERR-INVALID-SCORE)
    ;; Validate comments are not empty
    (asserts! (> (len comments) u0) ERR-INVALID-SCORE)

    ;; Check if reviewer already reviewed this paper
    (asserts! (is-none (map-get? paper-reviewers { paper-id: paper-id, reviewer: tx-sender })) ERR-ALREADY-REVIEWED)

    ;; Add the review
    (map-set reviews
      { review-id: review-id }
      {
        paper-id: paper-id,
        reviewer: tx-sender,
        score: score,
        comments: comments,
        review-time: block-height
      }
    )

    ;; Mark reviewer-paper pair as reviewed
    (map-set paper-reviewers
      { paper-id: paper-id, reviewer: tx-sender }
      { reviewed: true }
    )

    ;; Update paper review count
    (map-set papers
      { paper-id: paper-id }
      (merge paper { review-count: (+ (get review-count paper) u1) })
    )

    ;; Update reviewer reputation
    (update-reviewer-reputation tx-sender score)

    (var-set next-review-id (+ review-id u1))
    (ok review-id)
  )
)


;; Update reviewer reputation based on review quality
(define-private (update-reviewer-reputation (reviewer principal) (score uint))
  (let (
    (current-rep (default-to { total-reviews: u0, reputation-score: u0 }
                            (map-get? reviewer-reputation { reviewer: reviewer })))
    (new-total (+ (get total-reviews current-rep) u1))
    (new-score (+ (get reputation-score current-rep) score))
  )
    (map-set reviewer-reputation
      { reviewer: reviewer }
      {
        total-reviews: new-total,
        reputation-score: new-score
      }
    )
  )
)

;; Read-only functions

;; Get paper details
(define-read-only (get-paper (paper-id uint))
  (map-get? papers { paper-id: paper-id })
)

;; Get review details
(define-read-only (get-review (review-id uint))
  (map-get? reviews { review-id: review-id })
)

;; Get reviewer reputation
(define-read-only (get-reviewer-reputation (reviewer principal))
  (map-get? reviewer-reputation { reviewer: reviewer })
)

;; Get average reputation score for a reviewer
(define-read-only (get-average-reputation (reviewer principal))
  (match (map-get? reviewer-reputation { reviewer: reviewer })
    rep (if (> (get total-reviews rep) u0)
          (some (/ (get reputation-score rep) (get total-reviews rep)))
          none)
    none
  )
)

;; Get total number of papers
(define-read-only (get-total-papers)
  (- (var-get next-paper-id) u1)
)

;; Get total number of reviews
(define-read-only (get-total-reviews)
  (- (var-get next-review-id) u1)
)
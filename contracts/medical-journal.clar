;; MediPub - Blockchain Medical Journal Smart Contract
;; Immutable publication of medical research results

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-paper-not-published (err u106))
(define-constant err-self-review (err u107))
(define-constant err-review-exists (err u108))

;; Data Variables
(define-data-var next-paper-id uint u1)
(define-data-var next-review-id uint u1)
(define-data-var total-papers uint u0)
(define-data-var total-authors uint u0)

;; Data Maps

;; Papers storage
(define-map papers
  { paper-id: uint }
  {
    title: (string-ascii 200),
    lead-author: principal,
    co-authors: (list 10 principal),
    content-hash: (buff 32),
    publication-date: uint,
    category: (string-ascii 50),
    keywords: (list 20 (string-ascii 30)),
    doi: (string-ascii 100),
    status: (string-ascii 20),
    citations: uint,
    version: uint,
    abstract: (string-ascii 500)
  }
)

;; Authors registry
(define-map authors
  { author: principal }
  {
    name: (string-ascii 100),
    institution: (string-ascii 150),
    specialization: (string-ascii 100),
    publications: uint,
    h-index: uint,
    registration-date: uint,
    verified: bool,
    email-hash: (buff 32)
  }
)

;; Peer reviews
(define-map peer-reviews
  { review-id: uint }
  {
    paper-id: uint,
    reviewer: principal,
    rating: uint,
    comments: (string-ascii 1000),
    review-date: uint,
    anonymous: bool
  }
)

;; Paper reviews mapping (paper-id -> list of review-ids)
(define-map paper-review-ids
  { paper-id: uint }
  { review-ids: (list 20 uint) }
)

;; Citations mapping
(define-map citations
  { citing-paper: uint, cited-paper: uint }
  { citation-date: uint, context: (string-ascii 200) }
)

;; Author papers mapping
(define-map author-papers
  { author: principal }
  { paper-ids: (list 100 uint) }
)

;; Category papers mapping
(define-map category-papers
  { category: (string-ascii 50) }
  { paper-ids: (list 1000 uint) }
)

;; Paper access log
(define-map paper-access
  { paper-id: uint, accessor: principal }
  { access-date: uint, access-count: uint }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-valid-status (status (string-ascii 20)))
  (or 
    (is-eq status "draft")
    (is-eq status "submitted")
    (is-eq status "under-review")
    (is-eq status "published")
    (is-eq status "rejected")
    (is-eq status "retracted")
  )
)

(define-private (update-author-publications (author principal))
  (match (map-get? authors { author: author })
    author-data
    (map-set authors
      { author: author }
      (merge author-data { publications: (+ (get publications author-data) u1) })
    )
    false
  )
)

(define-private (add-paper-to-author (author principal) (paper-id uint))
  (let (
    (current-papers (default-to { paper-ids: (list) } 
      (map-get? author-papers { author: author })))
  )
    (ok (map-set author-papers
      { author: author }
      { paper-ids: (unwrap! (as-max-len? 
        (append (get paper-ids current-papers) paper-id) u100) (err false)) }
    ))
  )
)

(define-private (add-paper-to-category (category (string-ascii 50)) (paper-id uint))
  (let (
    (current-papers (default-to { paper-ids: (list) } 
      (map-get? category-papers { category: category })))
  )
    (ok (map-set category-papers
      { category: category }
      { paper-ids: (unwrap! (as-max-len? 
        (append (get paper-ids current-papers) paper-id) u1000) (err false)) }
    ))
  )
)

;; Public Functions

;; Register as an author
(define-public (register-author 
    (name (string-ascii 100))
    (institution (string-ascii 150))
    (specialization (string-ascii 100))
    (email-hash (buff 32))
  )
  (begin
    (asserts! (is-none (map-get? authors { author: tx-sender })) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len institution) u0) err-invalid-input)
    
    (map-set authors
      { author: tx-sender }
      {
        name: name,
        institution: institution,
        specialization: specialization,
        publications: u0,
        h-index: u0,
        registration-date: stacks-block-height,
        verified: false,
        email-hash: email-hash
      }
    )
    
    (var-set total-authors (+ (var-get total-authors) u1))
    (ok true)
  )
)

;; Publish a medical paper
(define-public (publish-paper
    (title (string-ascii 200))
    (co-authors (list 10 principal))
    (content-hash (buff 32))
    (category (string-ascii 50))
    (keywords (list 20 (string-ascii 30)))
    (doi (string-ascii 100))
    (abstract (string-ascii 500))
  )
  (let (
    (paper-id (var-get next-paper-id))
  )
    (asserts! (is-some (map-get? authors { author: tx-sender })) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len category) u0) err-invalid-input)
    (asserts! (> (len abstract) u0) err-invalid-input)
    
    (map-set papers
      { paper-id: paper-id }
      {
        title: title,
        lead-author: tx-sender,
        co-authors: co-authors,
        content-hash: content-hash,
        publication-date: stacks-block-height,
        category: category,
        keywords: keywords,
        doi: doi,
        status: "submitted",
        citations: u0,
        version: u1,
        abstract: abstract
      }
    )
    
    (unwrap! (add-paper-to-author tx-sender paper-id) err-invalid-input)
    (unwrap! (add-paper-to-category category paper-id) err-invalid-input)
    (update-author-publications tx-sender)
    
    ;; Add co-authors to their paper lists
    (fold add-coauthor-papers co-authors true)
    
    (var-set next-paper-id (+ paper-id u1))
    (var-set total-papers (+ (var-get total-papers) u1))
    
    (ok paper-id)
  )
)

(define-private (add-coauthor-papers (author principal) (result bool))
  (and result 
    (is-ok (add-paper-to-author author (- (var-get next-paper-id) u1)))
  )
)

;; Submit peer review
(define-public (submit-review
    (paper-id uint)
    (rating uint)
    (comments (string-ascii 1000))
    (anonymous bool)
  )
  (let (
    (review-id (var-get next-review-id))
    (paper (unwrap! (map-get? papers { paper-id: paper-id }) err-not-found))
  )
    (asserts! (is-some (map-get? authors { author: tx-sender })) err-unauthorized)
    (asserts! (<= rating u10) err-invalid-input)
    (asserts! (>= rating u1) err-invalid-input)
    (asserts! (not (is-eq tx-sender (get lead-author paper))) err-self-review)
    (asserts! (is-eq (get status paper) "under-review") err-invalid-status)
    
    (map-set peer-reviews
      { review-id: review-id }
      {
        paper-id: paper-id,
        reviewer: tx-sender,
        rating: rating,
        comments: comments,
        review-date: stacks-block-height,
        anonymous: anonymous
      }
    )
    
    ;; Add review to paper's review list
    (let (
      (current-reviews (default-to { review-ids: (list) } 
        (map-get? paper-review-ids { paper-id: paper-id })))
    )
      (map-set paper-review-ids
        { paper-id: paper-id }
        { review-ids: (unwrap! (as-max-len? 
          (append (get review-ids current-reviews) review-id) u20) err-invalid-input) }
      )
    )
    
    (var-set next-review-id (+ review-id u1))
    (ok review-id)
  )
)

;; Update paper status (admin/editor function)
(define-public (update-paper-status (paper-id uint) (new-status (string-ascii 20)))
  (let (
    (paper (unwrap! (map-get? papers { paper-id: paper-id }) err-not-found))
  )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-valid-status new-status) err-invalid-input)
    
    (map-set papers
      { paper-id: paper-id }
      (merge paper { status: new-status })
    )
    (ok true)
  )
)

;; Record citation
(define-public (cite-paper 
    (citing-paper-id uint) 
    (cited-paper-id uint)
    (context (string-ascii 200))
  )
  (let (
    (citing-paper (unwrap! (map-get? papers { paper-id: citing-paper-id }) err-not-found))
    (cited-paper (unwrap! (map-get? papers { paper-id: cited-paper-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get lead-author citing-paper)) err-unauthorized)
    (asserts! (is-eq (get status cited-paper) "published") err-paper-not-published)
    (asserts! (not (is-eq citing-paper-id cited-paper-id)) err-invalid-input)
    
    (map-set citations
      { citing-paper: citing-paper-id, cited-paper: cited-paper-id }
      { citation-date: stacks-block-height, context: context }
    )
    
    ;; Update citation count
    (map-set papers
      { paper-id: cited-paper-id }
      (merge cited-paper { citations: (+ (get citations cited-paper) u1) })
    )
    
    (ok true)
  )
)

;; Log paper access
(define-public (access-paper (paper-id uint))
  (let (
    (paper (unwrap! (map-get? papers { paper-id: paper-id }) err-not-found))
    (current-access (map-get? paper-access { paper-id: paper-id, accessor: tx-sender }))
  )
    (asserts! (is-eq (get status paper) "published") err-paper-not-published)
    
    (match current-access
      access-data
      (map-set paper-access
        { paper-id: paper-id, accessor: tx-sender }
        { 
          access-date: stacks-block-height,
          access-count: (+ (get access-count access-data) u1) 
        }
      )
      (map-set paper-access
        { paper-id: paper-id, accessor: tx-sender }
        { access-date: stacks-block-height, access-count: u1 }
      )
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get paper details
(define-read-only (get-paper (paper-id uint))
  (map-get? papers { paper-id: paper-id })
)

;; Get author information
(define-read-only (get-author (author principal))
  (map-get? authors { author: author })
)

;; Get papers by author
(define-read-only (get-papers-by-author (author principal))
  (map-get? author-papers { author: author })
)

;; Get papers by category
(define-read-only (get-papers-by-category (category (string-ascii 50)))
  (map-get? category-papers { category: category })
)

;; Get paper reviews
(define-read-only (get-paper-reviews (paper-id uint))
  (map-get? paper-review-ids { paper-id: paper-id })
)

;; Get review details
(define-read-only (get-review (review-id uint))
  (map-get? peer-reviews { review-id: review-id })
)

;; Get citation information
(define-read-only (get-citation (citing-paper uint) (cited-paper uint))
  (map-get? citations { citing-paper: citing-paper, cited-paper: cited-paper })
)

;; Get paper access information
(define-read-only (get-paper-access (paper-id uint) (accessor principal))
  (map-get? paper-access { paper-id: paper-id, accessor: accessor })
)

;; Get total statistics
(define-read-only (get-total-papers)
  (var-get total-papers)
)

(define-read-only (get-total-authors)
  (var-get total-authors)
)

(define-read-only (get-next-paper-id)
  (var-get next-paper-id)
)

;; Verify author registration
(define-read-only (is-registered-author (author principal))
  (is-some (map-get? authors { author: author }))
)

;; Get paper citation count
(define-read-only (get-citation-count (paper-id uint))
  (match (map-get? papers { paper-id: paper-id })
    paper (some (get citations paper))
    none
  )
)

;; title: medical-journal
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


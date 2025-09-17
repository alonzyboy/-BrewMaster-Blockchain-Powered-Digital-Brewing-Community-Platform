;; BrewMaster - Digital Brewing Community Platform
;; A blockchain-based platform for brew recipes, batch logs,
;; and brewer community rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "BrewMaster Craft Token")
(define-constant token-symbol "BMT")
(define-constant token-decimals u6)
(define-constant token-max-supply u43000000000) ;; 43k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-batch u2100000) ;; 2.1 BMT
(define-constant reward-recipe u2800000) ;; 2.8 BMT
(define-constant reward-milestone u9100000) ;; 9.1 BMT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-recipe-id uint u1)
(define-data-var next-batch-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Brewer profiles
(define-map brewer-profiles
  principal
  {
    username: (string-ascii 24),
    brew-style: (string-ascii 12), ;; "beer", "wine", "mead", "cider", "kombucha"
    batches-logged: uint,
    recipes-shared: uint,
    total-volume: uint, ;; liters
    brewer-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Brew recipes
(define-map brew-recipes
  uint
  {
    recipe-name: (string-ascii 28),
    brew-type: (string-ascii 12),
    abv-target: uint, ;; alcohol by volume percentage * 10
    batch-size: uint, ;; liters
    ingredients: (string-ascii 40),
    fermentation-time: uint, ;; days
    creator: principal,
    batch-count: uint,
    average-rating: uint
  }
)

;; Batch logs
(define-map batch-logs
  uint
  {
    recipe-id: uint,
    brewer: principal,
    actual-abv: uint, ;; percentage * 10
    brew-duration: uint, ;; days
    temperature: uint, ;; celsius
    final-volume: uint, ;; liters
    tasting-notes: (string-ascii 80),
    batch-date: uint,
    successful: bool
  }
)

;; Recipe reviews
(define-map recipe-reviews
  { recipe-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 100),
    difficulty: (string-ascii 8), ;; "easy", "medium", "hard"
    review-date: uint,
    helpful-votes: uint
  }
)

;; Brewer milestones
(define-map brewer-milestones
  { brewer: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    batch-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (brewer principal))
  (match (map-get? brewer-profiles brewer)
    profile profile
    {
      username: "",
      brew-style: "beer",
      batches-logged: u0,
      recipes-shared: u0,
      total-volume: u0,
      brewer-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add brew recipe
(define-public (add-brew-recipe (recipe-name (string-ascii 28)) (brew-type (string-ascii 12)) (abv-target uint) (batch-size uint) (ingredients (string-ascii 40)) (fermentation-time uint))
  (let (
    (recipe-id (var-get next-recipe-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len recipe-name) u0) err-invalid-input)
    (asserts! (> batch-size u0) err-invalid-input)
    (asserts! (> fermentation-time u0) err-invalid-input)
    
    (map-set brew-recipes recipe-id {
      recipe-name: recipe-name,
      brew-type: brew-type,
      abv-target: abv-target,
      batch-size: batch-size,
      ingredients: ingredients,
      fermentation-time: fermentation-time,
      creator: tx-sender,
      batch-count: u0,
      average-rating: u0
    })
    
    ;; Update profile
    (map-set brewer-profiles tx-sender
      (merge profile {recipes-shared: (+ (get recipes-shared profile) u1)})
    )
    
    ;; Award recipe sharing tokens
    (try! (mint-tokens tx-sender reward-recipe))
    
    (var-set next-recipe-id (+ recipe-id u1))
    (print {action: "brew-recipe-added", recipe-id: recipe-id, creator: tx-sender})
    (ok recipe-id)
  )
)

;; Log batch brewing
(define-public (log-batch (recipe-id uint) (actual-abv uint) (brew-duration uint) (temperature uint) (final-volume uint) (tasting-notes (string-ascii 80)) (successful bool))
  (let (
    (batch-id (var-get next-batch-id))
    (recipe (unwrap! (map-get? brew-recipes recipe-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> brew-duration u0) err-invalid-input)
    (asserts! (> final-volume u0) err-invalid-input)
    (asserts! (and (>= temperature u10) (<= temperature u40)) err-invalid-input)
    
    (map-set batch-logs batch-id {
      recipe-id: recipe-id,
      brewer: tx-sender,
      actual-abv: actual-abv,
      brew-duration: brew-duration,
      temperature: temperature,
      final-volume: final-volume,
      tasting-notes: tasting-notes,
      batch-date: stacks-block-height,
      successful: successful
    })
    
    ;; Update recipe batch count
    (map-set brew-recipes recipe-id
      (merge recipe {batch-count: (+ (get batch-count recipe) u1)})
    )
    
    ;; Update profile if successful
    (if successful
      (begin
        (map-set brewer-profiles tx-sender
          (merge profile {
            batches-logged: (+ (get batches-logged profile) u1),
            total-volume: (+ (get total-volume profile) final-volume),
            brewer-level: (+ (get brewer-level profile) (/ final-volume u20))
          })
        )
        (try! (mint-tokens tx-sender reward-batch))
        true
      )
      (begin
        (map-set brewer-profiles tx-sender
          (merge profile {batches-logged: (+ (get batches-logged profile) u1)})
        )
        (try! (mint-tokens tx-sender (/ reward-batch u3)))
        true
      )
    )
    
    (var-set next-batch-id (+ batch-id u1))
    (print {action: "batch-logged", batch-id: batch-id, recipe-id: recipe-id})
    (ok batch-id)
  )
)

;; Write recipe review
(define-public (write-review (recipe-id uint) (rating uint) (review-text (string-ascii 100)) (difficulty (string-ascii 8)))
  (let (
    (recipe (unwrap! (map-get? brew-recipes recipe-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len review-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? recipe-reviews {recipe-id: recipe-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set recipe-reviews {recipe-id: recipe-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      difficulty: difficulty,
      review-date: stacks-block-height,
      helpful-votes: u0
    })
    
    ;; Update recipe average rating (simplified calculation)
    (let (
      (current-avg (get average-rating recipe))
      (batch-count (get batch-count recipe))
      (new-avg (if (> batch-count u0)
                 (/ (+ (* current-avg batch-count) rating) (+ batch-count u1))
                 rating))
    )
      (map-set brew-recipes recipe-id (merge recipe {average-rating: new-avg}))
    )
    
    (print {action: "review-written", recipe-id: recipe-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote review helpful
(define-public (vote-helpful (recipe-id uint) (reviewer principal))
  (let (
    (review (unwrap! (map-get? recipe-reviews {recipe-id: recipe-id, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set recipe-reviews {recipe-id: recipe-id, reviewer: reviewer}
      (merge review {helpful-votes: (+ (get helpful-votes review) u1)})
    )
    
    (print {action: "review-voted-helpful", recipe-id: recipe-id, reviewer: reviewer})
    (ok true)
  )
)

;; Update brew style
(define-public (update-brew-style (new-brew-style (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-brew-style) u0) err-invalid-input)
    
    (map-set brewer-profiles tx-sender (merge profile {brew-style: new-brew-style}))
    
    (print {action: "brew-style-updated", brewer: tx-sender, style: new-brew-style})
    (ok true)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? brewer-milestones {brewer: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "master-65") (>= (get batches-logged profile) u65)
        (if (is-eq milestone "creator-12") (>= (get recipes-shared profile) u12)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set brewer-milestones {brewer: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        batch-count: (get batches-logged profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", brewer: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set brewer-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", brewer: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-brewer-profile (brewer principal))
  (map-get? brewer-profiles brewer)
)

(define-read-only (get-brew-recipe (recipe-id uint))
  (map-get? brew-recipes recipe-id)
)

(define-read-only (get-batch-log (batch-id uint))
  (map-get? batch-logs batch-id)
)

(define-read-only (get-recipe-review (recipe-id uint) (reviewer principal))
  (map-get? recipe-reviews {recipe-id: recipe-id, reviewer: reviewer})
)

(define-read-only (get-milestone (brewer principal) (milestone (string-ascii 12)))
  (map-get? brewer-milestones {brewer: brewer, milestone: milestone})
)
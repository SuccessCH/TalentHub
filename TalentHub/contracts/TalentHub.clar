;; TalentHub - Decentralized Professional Networking and Skill Showcase Platform Smart Contract
;; A platform for professionals to showcase skills, connect with opportunities, and monetize expertise

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var next-skill-id uint u1)
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map professional-profiles 
  { professional-wallet: principal }
  {
    professional-name: (string-ascii 50),
    career-summary: (string-utf8 500),
    expertise-score: uint,
    skills-count: uint,
    connections-count: uint,
    following-count: uint,
    registered-at: uint,
    is-verified: bool
  }
)

(define-map skill-showcase
  { skill-id: uint }
  {
    professional: principal,
    skill-details: (string-utf8 2000),
    endorsements-count: uint,
    portfolio-views: uint,
    published-at: uint,
    compensation-total: uint,
    is-featured: bool
  }
)

(define-map professional-network
  { follower: principal, professional: principal }
  { connected-at: uint }
)

(define-map skill-endorsements
  { skill-id: uint, endorser: principal }
  { endorsed-at: uint }
)

(define-map skill-compensation
  { skill-id: uint, client: principal }
  { payment-amount: uint, contracted-at: uint }
)

(define-map professional-analytics
  { professional-wallet: principal }
  {
    total-earnings-received: uint,
    total-payments-made: uint,
    stx-balance-snapshot: uint,
    platform-activity-duration: uint
  }
)

;; Helper Functions
(define-private (is-valid-professional-name (professional-name (string-ascii 50)))
  (and 
    (> (len professional-name) u2)
    (< (len professional-name) u51)
  )
)

(define-private (calculate-expertise-score (professional principal))
  (let (
    (professional-data (unwrap! (map-get? professional-profiles { professional-wallet: professional }) u0))
    (analytics (default-to 
      { total-earnings-received: u0, total-payments-made: u0, stx-balance-snapshot: u0, platform-activity-duration: u0 }
      (map-get? professional-analytics { professional-wallet: professional })
    ))
  )
  (+
    ;; Base score from skills and professional activity
    (* (get skills-count professional-data) u10)
    (* (get connections-count professional-data) u5)
    ;; Earnings received adds to expertise
    (/ (get total-earnings-received analytics) u1000000)
    ;; STX balance contributes to expertise
    (/ (get stx-balance-snapshot analytics) u10000000)
    ;; Platform activity bonus
    (/ (get platform-activity-duration analytics) u1000)
  ))
)

;; Public Functions

;; Join TalentHub
(define-public (register-professional (professional-name (string-ascii 50)) (career-summary (string-utf8 500)))
  (let (
    (current-block burn-block-height)
  )
    (asserts! (is-valid-professional-name professional-name) err-invalid-input)
    (asserts! (is-none (map-get? professional-profiles { professional-wallet: tx-sender })) err-already-exists)
    
    (map-set professional-profiles 
      { professional-wallet: tx-sender }
      {
        professional-name: professional-name,
        career-summary: career-summary,
        expertise-score: u0,
        skills-count: u0,
        connections-count: u0,
        following-count: u0,
        registered-at: current-block,
        is-verified: false
      }
    )
    
    (map-set professional-analytics
      { professional-wallet: tx-sender }
      {
        total-earnings-received: u0,
        total-payments-made: u0,
        stx-balance-snapshot: (stx-get-balance tx-sender),
        platform-activity-duration: u0
      }
    )
    
    (ok true)
  )
)

;; Showcase a new skill
(define-public (showcase-skill (skill-details (string-utf8 2000)))
  (let (
    (skill-id (var-get next-skill-id))
    (current-block burn-block-height)
    (professional-data (unwrap! (map-get? professional-profiles { professional-wallet: tx-sender }) err-not-found))
  )
    (asserts! (> (len skill-details) u0) err-invalid-input)
    (asserts! (<= (len skill-details) u2000) err-invalid-input)
    
    ;; Create the skill showcase
    (map-set skill-showcase
      { skill-id: skill-id }
      {
        professional: tx-sender,
        skill-details: skill-details,
        endorsements-count: u0,
        portfolio-views: u0,
        published-at: current-block,
        compensation-total: u0,
        is-featured: false
      }
    )
    
    ;; Update professional skill count
    (map-set professional-profiles
      { professional-wallet: tx-sender }
      (merge professional-data { skills-count: (+ (get skills-count professional-data) u1) })
    )
    
    ;; Increment skill ID counter
    (var-set next-skill-id (+ skill-id u1))
    
    ;; Update expertise score
    (try! (update-expertise-score tx-sender))
    
    (ok skill-id)
  )
)

;; Connect with another professional
(define-public (connect-with-professional (professional-to-follow principal))
  (let (
    (follower-data (unwrap! (map-get? professional-profiles { professional-wallet: tx-sender }) err-not-found))
    (professional-data (unwrap! (map-get? professional-profiles { professional-wallet: professional-to-follow }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (not (is-eq tx-sender professional-to-follow)) err-invalid-input)
    (asserts! (is-none (map-get? professional-network { follower: tx-sender, professional: professional-to-follow })) err-already-exists)
    
    ;; Create connection relationship
    (map-set professional-network
      { follower: tx-sender, professional: professional-to-follow }
      { connected-at: current-block }
    )
    
    ;; Update follower's following count
    (map-set professional-profiles
      { professional-wallet: tx-sender }
      (merge follower-data { following-count: (+ (get following-count follower-data) u1) })
    )
    
    ;; Update professional's connections count
    (map-set professional-profiles
      { professional-wallet: professional-to-follow }
      (merge professional-data { connections-count: (+ (get connections-count professional-data) u1) })
    )
    
    ;; Update expertise scores
    (try! (update-expertise-score tx-sender))
    (try! (update-expertise-score professional-to-follow))
    
    (ok true)
  )
)

;; Endorse a skill
(define-public (endorse-skill (skill-id uint))
  (let (
    (skill-data (unwrap! (map-get? skill-showcase { skill-id: skill-id }) err-not-found))
    (current-block burn-block-height)
  )
    (asserts! (is-some (map-get? professional-profiles { professional-wallet: tx-sender })) err-unauthorized)
    (asserts! (is-none (map-get? skill-endorsements { skill-id: skill-id, endorser: tx-sender })) err-already-exists)
    
    ;; Create endorsement record
    (map-set skill-endorsements
      { skill-id: skill-id, endorser: tx-sender }
      { endorsed-at: current-block }
    )
    
    ;; Update skill endorsements count
    (map-set skill-showcase
      { skill-id: skill-id }
      (merge skill-data { endorsements-count: (+ (get endorsements-count skill-data) u1) })
    )
    
    ;; Update professional's expertise
    (try! (update-expertise-score (get professional skill-data)))
    
    (ok true)
  )
)

;; Hire professional through skill compensation
(define-public (hire-professional (skill-id uint) (payment-amount uint))
  (let (
    (skill-data (unwrap! (map-get? skill-showcase { skill-id: skill-id }) err-not-found))
    (professional (get professional skill-data))
    (current-block burn-block-height)
    (client-analytics (default-to 
      { total-earnings-received: u0, total-payments-made: u0, stx-balance-snapshot: u0, platform-activity-duration: u0 }
      (map-get? professional-analytics { professional-wallet: tx-sender })
    ))
    (professional-analytics-data (default-to 
      { total-earnings-received: u0, total-payments-made: u0, stx-balance-snapshot: u0, platform-activity-duration: u0 }
      (map-get? professional-analytics { professional-wallet: professional })
    ))
  )
    (asserts! (> payment-amount u0) err-invalid-input)
    (asserts! (not (is-eq tx-sender professional)) err-invalid-input)
    
    ;; Transfer STX to professional
    (try! (stx-transfer? payment-amount tx-sender professional))
    
    ;; Record the payment transfer
    (map-set skill-compensation
      { skill-id: skill-id, client: tx-sender }
      { payment-amount: payment-amount, contracted-at: current-block }
    )
    
    ;; Update skill compensation total
    (map-set skill-showcase
      { skill-id: skill-id }
      (merge skill-data { compensation-total: (+ (get compensation-total skill-data) payment-amount) })
    )
    
    ;; Update client analytics
    (map-set professional-analytics
      { professional-wallet: tx-sender }
      (merge client-analytics { total-payments-made: (+ (get total-payments-made client-analytics) payment-amount) })
    )
    
    ;; Update professional analytics
    (map-set professional-analytics
      { professional-wallet: professional }
      (merge professional-analytics-data { total-earnings-received: (+ (get total-earnings-received professional-analytics-data) payment-amount) })
    )
    
    ;; Update expertise scores
    (try! (update-expertise-score tx-sender))
    (try! (update-expertise-score professional))
    
    (ok true)
  )
)

;; Update professional expertise score
(define-private (update-expertise-score (professional principal))
  (let (
    (professional-data (unwrap! (map-get? professional-profiles { professional-wallet: professional }) (err u0)))
    (new-score (calculate-expertise-score professional))
  )
    (map-set professional-profiles
      { professional-wallet: professional }
      (merge professional-data { expertise-score: new-score })
    )
    (ok new-score)
  )
)

;; Read-only functions

;; Get professional profile
(define-read-only (get-professional-profile (professional principal))
  (map-get? professional-profiles { professional-wallet: professional })
)

;; Get skill details
(define-read-only (get-skill (skill-id uint))
  (map-get? skill-showcase { skill-id: skill-id })
)

;; Check if user connects with a professional
(define-read-only (is-connected (follower principal) (professional principal))
  (is-some (map-get? professional-network { follower: follower, professional: professional }))
)

;; Get professional analytics
(define-read-only (get-professional-analytics (professional principal))
  (map-get? professional-analytics { professional-wallet: professional })
)

;; Check if user endorsed a skill
(define-read-only (has-endorsed-skill (skill-id uint) (endorser principal))
  (is-some (map-get? skill-endorsements { skill-id: skill-id, endorser: endorser }))
)

;; Get current skill ID counter
(define-read-only (get-next-skill-id)
  (var-get next-skill-id))
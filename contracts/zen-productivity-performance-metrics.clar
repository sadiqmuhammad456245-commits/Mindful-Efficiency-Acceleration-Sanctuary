;; Zen Productivity Performance Metrics Contract
;; Tracks inner peace KPIs and generates dashboards for spiritual growth ROI
;; A revolutionary approach to quantifying enlightenment and optimizing mindfulness

;; Constants and Error Codes
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-SESSION (err u101))
(define-constant ERR-INSUFFICIENT-KARMA (err u102))
(define-constant ERR-SESSION-TOO-SHORT (err u103))
(define-constant ERR-MOOD-OUT-OF-RANGE (err u104))
(define-constant ERR-ACHIEVEMENT-EXISTS (err u105))
(define-constant ERR-USER-NOT-FOUND (err u106))

;; Minimum session duration in seconds (5 minutes)
(define-constant MIN-SESSION-DURATION u300)

;; Maximum values for validation
(define-constant MAX-MOOD-RATING u10)
(define-constant MAX-SERENITY-SCORE u100)

;; Data Variables
(define-data-var total-sessions uint u0)
(define-data-var global-mindfulness-score uint u0)
(define-data-var karma-multiplier uint u100)

;; Data Maps

;; User profiles with comprehensive metrics
(define-map user-profiles 
  { user: principal }
  {
    total-sessions: uint,
    total-minutes: uint,
    current-streak: uint,
    max-streak: uint,
    karma-points: uint,
    serenity-score: uint,
    enlightenment-level: uint,
    last-session-block: uint,
    total-achievements: uint
  }
)

;; Individual meditation sessions
(define-map meditation-sessions
  { session-id: uint }
  {
    user: principal,
    duration: uint,
    mood-before: uint,
    mood-after: uint,
    serenity-gained: uint,
    karma-earned: uint,
    block-height: uint,
    session-type: (string-ascii 20)
  }
)

;; Achievement system for gamification
(define-map user-achievements
  { user: principal, achievement-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 100),
    karma-reward: uint,
    earned-at-block: uint
  }
)

;; Social leaderboard entries
(define-map leaderboard-entries
  { rank: uint }
  {
    user: principal,
    total-karma: uint,
    avg-serenity: uint,
    sessions-count: uint
  }
)

;; Spiritual ROI tracking
(define-map roi-metrics
  { user: principal, month: uint }
  {
    time-invested: uint,
    consciousness-gained: uint,
    productivity-increase: uint,
    happiness-index: uint,
    roi-percentage: uint
  }
)

;; Helper Functions

;; Custom min function for Clarity
(define-private (min-uint (a uint) (b uint))
  (if (< a b) a b)
)

;; Calculate karma points based on session quality
(define-private (calculate-karma-points (duration uint) (mood-improvement uint) (serenity uint))
  (let (
    (base-karma (/ duration u60)) ;; 1 karma per minute
    (mood-bonus (* mood-improvement u5))
    (serenity-bonus (/ serenity u10))
    (multiplier (var-get karma-multiplier))
  )
    (/ (* (+ base-karma mood-bonus serenity-bonus) multiplier) u100)
  )
)

;; Calculate enlightenment level based on total karma
(define-private (get-enlightenment-level (total-karma uint))
  (if (>= total-karma u10000) u10 ;; Transcendent Master
    (if (>= total-karma u5000) u9   ;; Zen Master
      (if (>= total-karma u2500) u8 ;; Advanced Practitioner
        (if (>= total-karma u1000) u7 ;; Experienced Meditator
          (if (>= total-karma u500) u6  ;; Dedicated Student
            (if (>= total-karma u250) u5 ;; Regular Practitioner
              (if (>= total-karma u100) u4 ;; Committed Beginner
                (if (>= total-karma u50) u3  ;; Developing Student
                  (if (>= total-karma u20) u2  ;; Early Adopter
                    u1 ;; Mindfulness Novice
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Update user streak based on session timing
(define-private (update-streak (user principal) (current-block uint))
  (let (
    (user-data (default-to 
      { total-sessions: u0, total-minutes: u0, current-streak: u0, max-streak: u0, 
        karma-points: u0, serenity-score: u0, enlightenment-level: u0, 
        last-session-block: u0, total-achievements: u0 }
      (map-get? user-profiles { user: user })
    ))
    (last-block (get last-session-block user-data))
    (current-streak (get current-streak user-data))
    (max-streak (get max-streak user-data))
    (blocks-since-last (- current-block last-block))
  )
    (if (and (> last-block u0) (> blocks-since-last u1440)) ;; More than ~1 day (144 blocks/hour * 10)
      ;; Reset streak if more than a day has passed
      { new-streak: u1, new-max: max-streak }
      ;; Continue or start streak
      (let ((new-streak (+ current-streak u1)))
        { new-streak: new-streak, new-max: (if (> new-streak max-streak) new-streak max-streak) }
      )
    )
  )
)

;; Public Functions

;; Record a meditation session with comprehensive tracking
(define-public (record-session 
  (duration uint) 
  (mood-before uint) 
  (mood-after uint) 
  (session-type (string-ascii 20))
)
  (let (
    (session-id (+ (var-get total-sessions) u1))
    (user tx-sender)
    (current-block stacks-block-height)
    (mood-improvement (if (> mood-after mood-before) (- mood-after mood-before) u0))
    (serenity-gained (+ (/ duration u120) (* mood-improvement u2))) ;; Serenity calculation
    (karma-earned (calculate-karma-points duration mood-improvement serenity-gained))
  )
    ;; Validation
    (asserts! (>= duration MIN-SESSION-DURATION) ERR-SESSION-TOO-SHORT)
    (asserts! (<= mood-before MAX-MOOD-RATING) ERR-MOOD-OUT-OF-RANGE)
    (asserts! (<= mood-after MAX-MOOD-RATING) ERR-MOOD-OUT-OF-RANGE)
    
    ;; Store session data
    (map-set meditation-sessions 
      { session-id: session-id }
      {
        user: user,
        duration: duration,
        mood-before: mood-before,
        mood-after: mood-after,
        serenity-gained: serenity-gained,
        karma-earned: karma-earned,
        block-height: current-block,
        session-type: session-type
      }
    )
    
    ;; Update user profile
    (let (
      (current-profile (default-to 
        { total-sessions: u0, total-minutes: u0, current-streak: u0, max-streak: u0, 
          karma-points: u0, serenity-score: u0, enlightenment-level: u0, 
          last-session-block: u0, total-achievements: u0 }
        (map-get? user-profiles { user: user })
      ))
      (streak-data (update-streak user current-block))
      (new-total-karma (+ (get karma-points current-profile) karma-earned))
      (new-serenity (min-uint (+ (get serenity-score current-profile) serenity-gained) MAX-SERENITY-SCORE))
    )
      (map-set user-profiles
        { user: user }
        {
          total-sessions: (+ (get total-sessions current-profile) u1),
          total-minutes: (+ (get total-minutes current-profile) (/ duration u60)),
          current-streak: (get new-streak streak-data),
          max-streak: (get new-max streak-data),
          karma-points: new-total-karma,
          serenity-score: new-serenity,
          enlightenment-level: (get-enlightenment-level new-total-karma),
          last-session-block: current-block,
          total-achievements: (get total-achievements current-profile)
        }
      )
    )
    
    ;; Update global metrics
    (var-set total-sessions session-id)
    (var-set global-mindfulness-score (+ (var-get global-mindfulness-score) serenity-gained))
    
    (ok session-id)
  )
)

;; Award achievements for milestones
(define-public (award-achievement (user principal) (achievement-id uint) (name (string-ascii 50)) (description (string-ascii 100)) (karma-reward uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? user-achievements { user: user, achievement-id: achievement-id })) ERR-ACHIEVEMENT-EXISTS)
    
    ;; Award the achievement
    (map-set user-achievements
      { user: user, achievement-id: achievement-id }
      {
        name: name,
        description: description,
        karma-reward: karma-reward,
        earned-at-block: stacks-block-height
      }
    )
    
    ;; Update user's karma and achievements count
    (let (
      (current-profile (unwrap! (map-get? user-profiles { user: user }) ERR-USER-NOT-FOUND))
    )
      (map-set user-profiles
        { user: user }
        (merge current-profile {
          karma-points: (+ (get karma-points current-profile) karma-reward),
          total-achievements: (+ (get total-achievements current-profile) u1)
        })
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get user's comprehensive profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Get session details
(define-read-only (get-session (session-id uint))
  (map-get? meditation-sessions { session-id: session-id })
)

;; Get user's achievements
(define-read-only (get-user-achievement (user principal) (achievement-id uint))
  (map-get? user-achievements { user: user, achievement-id: achievement-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-sessions: (var-get total-sessions),
    global-mindfulness-score: (var-get global-mindfulness-score),
    karma-multiplier: (var-get karma-multiplier)
  }
)

;; Calculate user's spiritual ROI
(define-read-only (calculate-spiritual-roi (user principal))
  (let (
    (profile (map-get? user-profiles { user: user }))
  )
    (match profile
      user-data
      (let (
        (time-invested (get total-minutes user-data))
        (consciousness-gained (get enlightenment-level user-data))
        (serenity-score (get serenity-score user-data))
        (roi (if (> time-invested u0) 
               (/ (* (+ consciousness-gained serenity-score) u100) time-invested)
               u0))
      )
        (some {
          time-invested-minutes: time-invested,
          consciousness-level: consciousness-gained,
          serenity-score: serenity-score,
          roi-percentage: roi,
          karma-points: (get karma-points user-data)
        })
      )
      none
    )
  )
)

;; Get leaderboard entry
(define-read-only (get-leaderboard-entry (rank uint))
  (map-get? leaderboard-entries { rank: rank })
)

;; title: zen-productivity-performance-metrics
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


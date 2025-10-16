;; Dream Synchronization Coordinator Smart Contract
;; Coordinates shared dreaming experiences and lucid dream synchronization
;; Manages sleep cycle optimization, tracks dream coherence, enables collective dreaming

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u300))
(define-constant ERR_INVALID_DREAM_SESSION (err u301))
(define-constant ERR_SYNC_FAILURE (err u302))
(define-constant ERR_PRIVACY_VIOLATION (err u303))
(define-constant ERR_PARTICIPANT_NOT_FOUND (err u304))
(define-constant ERR_SESSION_FULL (err u305))
(define-constant ERR_INVALID_SLEEP_CYCLE (err u306))
(define-constant MAX_PARTICIPANTS_PER_SESSION u10)
(define-constant MIN_COHERENCE_LEVEL u6)
(define-constant MAX_DREAM_DURATION u480) ;; 8 hours in minutes

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var total-dreamers uint u0)
(define-data-var global-coherence-score uint u75)
(define-data-var system-active bool true)
(define-data-var synchronization-protocol-version uint u1)

;; Data Maps
(define-map dream-sessions
  { session-id: uint }
  {
    coordinator: principal,
    session-name: (string-ascii 80),
    max-participants: uint,
    current-participants: uint,
    dream-theme: (string-ascii 100),
    synchronization-level: uint,
    session-status: (string-ascii 20),
    start-time: uint,
    duration-minutes: uint,
    privacy-level: uint
  }
)

(define-map dreamer-profiles
  { dreamer: principal }
  {
    username: (string-ascii 50),
    experience-level: uint,
    lucid-dream-ability: uint,
    total-sessions: uint,
    successful-syncs: uint,
    preferred-themes: (string-ascii 150),
    sleep-pattern-type: (string-ascii 30),
    registration-block: uint,
    privacy-settings: uint
  }
)

(define-map session-participants
  { session-id: uint, participant: principal }
  {
    join-time: uint,
    synchronization-score: uint,
    dream-coherence: uint,
    contribution-level: uint,
    biometric-data-hash: (string-ascii 64),
    consent-level: uint,
    role: (string-ascii 20)
  }
)

(define-map sleep-cycle-data
  { dreamer: principal, cycle-id: uint }
  {
    sleep-start: uint,
    rem-phases: uint,
    dream-intensity: uint,
    lucidity-level: uint,
    synchronization-readiness: uint,
    biometric-quality: uint,
    optimal-sync-window: uint
  }
)

(define-map dream-experiences
  { experience-id: uint }
  {
    session-id: uint,
    experiencer: principal,
    dream-content-hash: (string-ascii 64),
    emotional-intensity: uint,
    clarity-score: uint,
    shared-elements: uint,
    verification-status: (string-ascii 20),
    timestamp: uint
  }
)

(define-map synchronization-metrics
  { metric-id: uint }
  {
    session-id: uint,
    sync-accuracy: uint,
    participant-alignment: uint,
    dream-coherence-avg: uint,
    neural-synchrony: uint,
    success-rating: uint,
    measurement-timestamp: uint
  }
)

;; Register as dream participant
(define-public (register-dreamer 
  (username (string-ascii 50))
  (experience-level uint)
  (lucid-ability uint)
  (preferred-themes (string-ascii 150))
  (sleep-pattern (string-ascii 30))
  (privacy-settings uint)
)
  (let (
    (dreamer tx-sender)
    (current-dreamers (var-get total-dreamers))
  )
    (asserts! (is-none (map-get? dreamer-profiles { dreamer: dreamer })) ERR_PARTICIPANT_NOT_FOUND)
    (asserts! (<= experience-level u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= lucid-ability u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= privacy-settings u5) ERR_PRIVACY_VIOLATION)
    
    (map-set dreamer-profiles
      { dreamer: dreamer }
      {
        username: username,
        experience-level: experience-level,
        lucid-dream-ability: lucid-ability,
        total-sessions: u0,
        successful-syncs: u0,
        preferred-themes: preferred-themes,
        sleep-pattern-type: sleep-pattern,
        registration-block: stacks-block-height,
        privacy-settings: privacy-settings
      }
    )
    
    (var-set total-dreamers (+ current-dreamers u1))
    (ok current-dreamers)
  )
)

;; Create dream sharing session
(define-public (create-dream-session
  (session-name (string-ascii 80))
  (max-participants uint)
  (dream-theme (string-ascii 100))
  (duration-minutes uint)
  (privacy-level uint)
)
  (let (
    (session-id (+ (var-get session-counter) u1))
    (coordinator tx-sender)
  )
    (asserts! (is-some (map-get? dreamer-profiles { dreamer: coordinator })) ERR_NOT_AUTHORIZED)
    (asserts! (var-get system-active) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= max-participants MAX_PARTICIPANTS_PER_SESSION) ERR_SESSION_FULL)
    (asserts! (<= duration-minutes MAX_DREAM_DURATION) ERR_INVALID_SLEEP_CYCLE)
    (asserts! (<= privacy-level u5) ERR_PRIVACY_VIOLATION)
    
    (map-set dream-sessions
      { session-id: session-id }
      {
        coordinator: coordinator,
        session-name: session-name,
        max-participants: max-participants,
        current-participants: u1,
        dream-theme: dream-theme,
        synchronization-level: u0,
        session-status: "preparing",
        start-time: stacks-block-height,
        duration-minutes: duration-minutes,
        privacy-level: privacy-level
      }
    )
    
    ;; Add coordinator as first participant
    (map-set session-participants
      { session-id: session-id, participant: coordinator }
      {
        join-time: stacks-block-height,
        synchronization-score: u0,
        dream-coherence: u0,
        contribution-level: u10,
        biometric-data-hash: "",
        consent-level: u5,
        role: "coordinator"
      }
    )
    
    (var-set session-counter session-id)
    (ok session-id)
  )
)

;; Join dream sharing session
(define-public (join-dream-session
  (session-id uint)
  (biometric-hash (string-ascii 64))
  (consent-level uint)
)
  (let (
    (participant tx-sender)
    (session (unwrap! (map-get? dream-sessions { session-id: session-id }) ERR_INVALID_DREAM_SESSION))
    (current-count (get current-participants session))
  )
    (asserts! (is-some (map-get? dreamer-profiles { dreamer: participant })) ERR_NOT_AUTHORIZED)
    (asserts! (< current-count (get max-participants session)) ERR_SESSION_FULL)
    (asserts! (is-eq (get session-status session) "preparing") ERR_INVALID_DREAM_SESSION)
    (asserts! (>= consent-level u3) ERR_PRIVACY_VIOLATION)
    
    (map-set session-participants
      { session-id: session-id, participant: participant }
      {
        join-time: stacks-block-height,
        synchronization-score: u0,
        dream-coherence: u0,
        contribution-level: u5,
        biometric-data-hash: biometric-hash,
        consent-level: consent-level,
        role: "participant"
      }
    )
    
    (map-set dream-sessions
      { session-id: session-id }
      (merge session {
        current-participants: (+ current-count u1)
      })
    )
    
    (update-dreamer-stats participant)
    (ok true)
  )
)

;; Record sleep cycle data
(define-public (record-sleep-cycle
  (cycle-id uint)
  (sleep-start uint)
  (rem-phases uint)
  (dream-intensity uint)
  (lucidity-level uint)
  (biometric-quality uint)
)
  (let (
    (dreamer tx-sender)
  )
    (asserts! (is-some (map-get? dreamer-profiles { dreamer: dreamer })) ERR_NOT_AUTHORIZED)
    (asserts! (<= rem-phases u8) ERR_INVALID_SLEEP_CYCLE)
    (asserts! (<= dream-intensity u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= lucidity-level u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (>= biometric-quality u5) ERR_INVALID_SLEEP_CYCLE)
    
    (let (
      (sync-readiness (calculate-sync-readiness rem-phases dream-intensity lucidity-level))
      (optimal-window (calculate-optimal-sync-window sleep-start rem-phases))
    )
      (map-set sleep-cycle-data
        { dreamer: dreamer, cycle-id: cycle-id }
        {
          sleep-start: sleep-start,
          rem-phases: rem-phases,
          dream-intensity: dream-intensity,
          lucidity-level: lucidity-level,
          synchronization-readiness: sync-readiness,
          biometric-quality: biometric-quality,
          optimal-sync-window: optimal-window
        }
      )
      
      (ok sync-readiness)
    )
  )
)

;; Submit dream experience
(define-public (submit-dream-experience
  (session-id uint)
  (content-hash (string-ascii 64))
  (emotional-intensity uint)
  (clarity-score uint)
  (shared-elements uint)
)
  (let (
    (experience-id (+ (var-get session-counter) u1))
    (experiencer tx-sender)
  )
    (asserts! (is-some (map-get? session-participants { session-id: session-id, participant: experiencer })) ERR_NOT_AUTHORIZED)
    (asserts! (<= emotional-intensity u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= clarity-score u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= shared-elements u10) ERR_INVALID_DREAM_SESSION)
    
    (map-set dream-experiences
      { experience-id: experience-id }
      {
        session-id: session-id,
        experiencer: experiencer,
        dream-content-hash: content-hash,
        emotional-intensity: emotional-intensity,
        clarity-score: clarity-score,
        shared-elements: shared-elements,
        verification-status: "pending",
        timestamp: stacks-block-height
      }
    )
    
    (update-session-synchronization session-id clarity-score shared-elements)
    (var-set session-counter experience-id)
    (ok experience-id)
  )
)

;; Record synchronization metrics
(define-public (record-sync-metrics
  (session-id uint)
  (sync-accuracy uint)
  (participant-alignment uint)
  (coherence-avg uint)
  (neural-synchrony uint)
)
  (let (
    (metric-id (+ (var-get session-counter) u1))
    (recorder tx-sender)
  )
    (asserts! (is-some (map-get? dream-sessions { session-id: session-id })) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= sync-accuracy u100) ERR_SYNC_FAILURE)
    (asserts! (<= participant-alignment u100) ERR_SYNC_FAILURE)
    (asserts! (<= coherence-avg u10) ERR_INVALID_DREAM_SESSION)
    (asserts! (<= neural-synchrony u100) ERR_SYNC_FAILURE)
    
    (let (
      (success-rating (calculate-success-rating sync-accuracy participant-alignment coherence-avg))
    )
      (map-set synchronization-metrics
        { metric-id: metric-id }
        {
          session-id: session-id,
          sync-accuracy: sync-accuracy,
          participant-alignment: participant-alignment,
          dream-coherence-avg: coherence-avg,
          neural-synchrony: neural-synchrony,
          success-rating: success-rating,
          measurement-timestamp: stacks-block-height
        }
      )
      
      (update-global-coherence success-rating)
      (var-set session-counter metric-id)
      (ok metric-id)
    )
  )
)

;; Update session status
(define-public (update-session-status (session-id uint) (new-status (string-ascii 20)))
  (let (
    (session (unwrap! (map-get? dream-sessions { session-id: session-id }) ERR_INVALID_DREAM_SESSION))
  )
    (asserts! (or (is-eq tx-sender (get coordinator session)) (is-eq tx-sender CONTRACT_OWNER)) ERR_NOT_AUTHORIZED)
    
    (map-set dream-sessions
      { session-id: session-id }
      (merge session {
        session-status: new-status
      })
    )
    
    (ok true)
  )
)

;; Private helper functions
(define-private (update-dreamer-stats (dreamer principal))
  (let (
    (profile (unwrap-panic (map-get? dreamer-profiles { dreamer: dreamer })))
  )
    (map-set dreamer-profiles
      { dreamer: dreamer }
      (merge profile {
        total-sessions: (+ (get total-sessions profile) u1)
      })
    )
  )
)

(define-private (calculate-sync-readiness (rem-phases uint) (intensity uint) (lucidity uint))
  (let (
    (base-score (+ (* rem-phases u2) (* intensity u1) (* lucidity u3)))
    (normalized-score (/ base-score u6))
  )
    (if (> normalized-score u10) u10 normalized-score)
  )
)

(define-private (calculate-optimal-sync-window (sleep-start uint) (rem-phases uint))
  (+ sleep-start (* rem-phases u90)) ;; REM cycles approximately every 90 minutes
)

(define-private (calculate-success-rating (accuracy uint) (alignment uint) (coherence uint))
  (let (
    (weighted-score (+ (* accuracy u4) (* alignment u3) (* coherence u3)))
    (final-score (/ weighted-score u10))
  )
    (if (> final-score u10) u10 final-score)
  )
)

(define-private (update-session-synchronization (session-id uint) (clarity uint) (shared uint))
  (let (
    (session (unwrap-panic (map-get? dream-sessions { session-id: session-id })))
    (current-sync (get synchronization-level session))
    (new-sync-contribution (/ (+ clarity shared) u2))
    (updated-sync (/ (+ current-sync new-sync-contribution) u2))
  )
    (map-set dream-sessions
      { session-id: session-id }
      (merge session {
        synchronization-level: updated-sync
      })
    )
  )
)

(define-private (update-global-coherence (success-rating uint))
  (let (
    (current-coherence (var-get global-coherence-score))
    (new-coherence (/ (+ current-coherence success-rating) u2))
  )
    (var-set global-coherence-score new-coherence)
  )
)

;; Read-only functions
(define-read-only (get-dream-session (session-id uint))
  (map-get? dream-sessions { session-id: session-id })
)

(define-read-only (get-dreamer-profile (dreamer principal))
  (map-get? dreamer-profiles { dreamer: dreamer })
)

(define-read-only (get-session-participant (session-id uint) (participant principal))
  (map-get? session-participants { session-id: session-id, participant: participant })
)

(define-read-only (get-sleep-cycle-data (dreamer principal) (cycle-id uint))
  (map-get? sleep-cycle-data { dreamer: dreamer, cycle-id: cycle-id })
)

(define-read-only (get-dream-experience (experience-id uint))
  (map-get? dream-experiences { experience-id: experience-id })
)

(define-read-only (get-sync-metrics (metric-id uint))
  (map-get? synchronization-metrics { metric-id: metric-id })
)

(define-read-only (get-global-coherence-score)
  (var-get global-coherence-score)
)

(define-read-only (get-total-dreamers)
  (var-get total-dreamers)
)

(define-read-only (get-session-counter)
  (var-get session-counter)
)

(define-read-only (is-system-active)
  (var-get system-active)
)


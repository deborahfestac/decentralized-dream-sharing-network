;; Collective Unconscious Explorer Smart Contract
;; Explores collective unconscious through shared dreams
;; Analyzes dream symbolism, tracks psychological patterns, measures consciousness connections

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u400))
(define-constant ERR_INVALID_ANALYSIS (err u401))
(define-constant ERR_PATTERN_NOT_FOUND (err u402))
(define-constant ERR_SYMBOL_LIMIT_EXCEEDED (err u403))
(define-constant ERR_CONSCIOUSNESS_BREACH (err u404))
(define-constant ERR_ARCHETYPE_VIOLATION (err u405))
(define-constant ERR_EXPLORATION_BLOCKED (err u406))
(define-constant MAX_SYMBOLS_PER_DREAM u20)
(define-constant MIN_PATTERN_CONFIDENCE u7)
(define-constant MAX_ARCHETYPE_INTENSITY u10)

;; Data Variables
(define-data-var analysis-counter uint u0)
(define-data-var total-explorers uint u0)
(define-data-var collective-consciousness-depth uint u50)
(define-data-var exploration-active bool true)
(define-data-var archetype-discovery-count uint u0)

;; Data Maps
(define-map explorer-profiles
  { explorer: principal }
  {
    researcher-name: (string-ascii 60),
    specialization: (string-ascii 80),
    exploration-level: uint,
    consciousness-sensitivity: uint,
    total-analyses: uint,
    archetype-discoveries: uint,
    pattern-recognitions: uint,
    registration-timestamp: uint,
    research-credentials: (string-ascii 100)
  }
)

(define-map dream-symbol-registry
  { symbol-id: uint }
  {
    symbol-name: (string-ascii 50),
    symbol-category: (string-ascii 40),
    archetypal-significance: uint,
    frequency-across-dreams: uint,
    cultural-context: (string-ascii 100),
    psychological-meaning: (string-ascii 150),
    first-discovered-by: principal,
    discovery-timestamp: uint,
    verification-status: (string-ascii 20)
  }
)

(define-map psychological-patterns
  { pattern-id: uint }
  {
    pattern-type: (string-ascii 60),
    occurrence-frequency: uint,
    confidence-level: uint,
    associated-emotions: (string-ascii 120),
    demographic-correlation: uint,
    pattern-description: (string-ascii 200),
    researcher: principal,
    validation-score: uint,
    analysis-timestamp: uint
  }
)

(define-map consciousness-connections
  { connection-id: uint }
  {
    participant-a: principal,
    participant-b: principal,
    connection-strength: uint,
    synchronicity-level: uint,
    shared-symbols: uint,
    empathic-resonance: uint,
    connection-duration: uint,
    connection-type: (string-ascii 40),
    measurement-timestamp: uint
  }
)

(define-map archetypal-manifestations
  { manifestation-id: uint }
  {
    archetype-name: (string-ascii 50),
    manifestation-context: (string-ascii 100),
    intensity-level: uint,
    collective-presence: uint,
    cultural-variations: (string-ascii 150),
    psychological-impact: uint,
    documented-by: principal,
    cross-references: uint,
    manifestation-timestamp: uint
  }
)

(define-map collective-phenomena
  { phenomenon-id: uint }
  {
    phenomenon-name: (string-ascii 80),
    participants-involved: uint,
    phenomenon-intensity: uint,
    duration-observed: uint,
    geographical-spread: uint,
    consciousness-depth-required: uint,
    phenomenon-description: (string-ascii 200),
    discovery-researcher: principal,
    validation-level: uint
  }
)

;; Register as consciousness explorer
(define-public (register-explorer
  (researcher-name (string-ascii 60))
  (specialization (string-ascii 80))
  (exploration-level uint)
  (consciousness-sensitivity uint)
  (credentials (string-ascii 100))
)
  (let (
    (explorer tx-sender)
    (current-explorers (var-get total-explorers))
  )
    (asserts! (is-none (map-get? explorer-profiles { explorer: explorer })) ERR_NOT_AUTHORIZED)
    (asserts! (<= exploration-level u10) ERR_INVALID_ANALYSIS)
    (asserts! (<= consciousness-sensitivity u10) ERR_INVALID_ANALYSIS)
    
    (map-set explorer-profiles
      { explorer: explorer }
      {
        researcher-name: researcher-name,
        specialization: specialization,
        exploration-level: exploration-level,
        consciousness-sensitivity: consciousness-sensitivity,
        total-analyses: u0,
        archetype-discoveries: u0,
        pattern-recognitions: u0,
        registration-timestamp: stacks-block-height,
        research-credentials: credentials
      }
    )
    
    (var-set total-explorers (+ current-explorers u1))
    (ok current-explorers)
  )
)

;; Register dream symbol
(define-public (register-dream-symbol
  (symbol-name (string-ascii 50))
  (symbol-category (string-ascii 40))
  (archetypal-significance uint)
  (cultural-context (string-ascii 100))
  (psychological-meaning (string-ascii 150))
)
  (let (
    (symbol-id (+ (var-get analysis-counter) u1))
    (discoverer tx-sender)
  )
    (asserts! (is-some (map-get? explorer-profiles { explorer: discoverer })) ERR_NOT_AUTHORIZED)
    (asserts! (var-get exploration-active) ERR_EXPLORATION_BLOCKED)
    (asserts! (<= archetypal-significance u10) ERR_ARCHETYPE_VIOLATION)
    
    (map-set dream-symbol-registry
      { symbol-id: symbol-id }
      {
        symbol-name: symbol-name,
        symbol-category: symbol-category,
        archetypal-significance: archetypal-significance,
        frequency-across-dreams: u1,
        cultural-context: cultural-context,
        psychological-meaning: psychological-meaning,
        first-discovered-by: discoverer,
        discovery-timestamp: stacks-block-height,
        verification-status: "pending"
      }
    )
    
    (update-explorer-discoveries discoverer)
    (var-set analysis-counter symbol-id)
    (ok symbol-id)
  )
)

;; Analyze psychological pattern
(define-public (analyze-psychological-pattern
  (pattern-type (string-ascii 60))
  (occurrence-frequency uint)
  (confidence-level uint)
  (associated-emotions (string-ascii 120))
  (demographic-correlation uint)
  (pattern-description (string-ascii 200))
)
  (let (
    (pattern-id (+ (var-get analysis-counter) u1))
    (researcher tx-sender)
  )
    (asserts! (is-some (map-get? explorer-profiles { explorer: researcher })) ERR_NOT_AUTHORIZED)
    (asserts! (>= confidence-level MIN_PATTERN_CONFIDENCE) ERR_INVALID_ANALYSIS)
    (asserts! (<= occurrence-frequency u100) ERR_INVALID_ANALYSIS)
    (asserts! (<= demographic-correlation u100) ERR_INVALID_ANALYSIS)
    
    (let (
      (validation-score (calculate-pattern-validation confidence-level occurrence-frequency demographic-correlation))
    )
      (map-set psychological-patterns
        { pattern-id: pattern-id }
        {
          pattern-type: pattern-type,
          occurrence-frequency: occurrence-frequency,
          confidence-level: confidence-level,
          associated-emotions: associated-emotions,
          demographic-correlation: demographic-correlation,
          pattern-description: pattern-description,
          researcher: researcher,
          validation-score: validation-score,
          analysis-timestamp: stacks-block-height
        }
      )
      
      (update-explorer-patterns researcher)
      (var-set analysis-counter pattern-id)
      (ok pattern-id)
    )
  )
)

;; Measure consciousness connection
(define-public (measure-consciousness-connection
  (participant-a principal)
  (participant-b principal)
  (connection-strength uint)
  (synchronicity-level uint)
  (shared-symbols uint)
  (empathic-resonance uint)
  (connection-type (string-ascii 40))
)
  (let (
    (connection-id (+ (var-get analysis-counter) u1))
    (measurer tx-sender)
  )
    (asserts! (is-some (map-get? explorer-profiles { explorer: measurer })) ERR_NOT_AUTHORIZED)
    (asserts! (not (is-eq participant-a participant-b)) ERR_CONSCIOUSNESS_BREACH)
    (asserts! (<= connection-strength u100) ERR_INVALID_ANALYSIS)
    (asserts! (<= synchronicity-level u10) ERR_INVALID_ANALYSIS)
    (asserts! (<= shared-symbols MAX_SYMBOLS_PER_DREAM) ERR_SYMBOL_LIMIT_EXCEEDED)
    (asserts! (<= empathic-resonance u100) ERR_INVALID_ANALYSIS)
    
    (let (
      (connection-duration (calculate-connection-duration connection-strength synchronicity-level))
    )
      (map-set consciousness-connections
        { connection-id: connection-id }
        {
          participant-a: participant-a,
          participant-b: participant-b,
          connection-strength: connection-strength,
          synchronicity-level: synchronicity-level,
          shared-symbols: shared-symbols,
          empathic-resonance: empathic-resonance,
          connection-duration: connection-duration,
          connection-type: connection-type,
          measurement-timestamp: stacks-block-height
        }
      )
      
      (update-collective-consciousness-depth connection-strength)
      (var-set analysis-counter connection-id)
      (ok connection-id)
    )
  )
)

;; Document archetypal manifestation
(define-public (document-archetype-manifestation
  (archetype-name (string-ascii 50))
  (manifestation-context (string-ascii 100))
  (intensity-level uint)
  (collective-presence uint)
  (cultural-variations (string-ascii 150))
  (psychological-impact uint)
  (cross-references uint)
)
  (let (
    (manifestation-id (+ (var-get analysis-counter) u1))
    (documenter tx-sender)
  )
    (asserts! (is-some (map-get? explorer-profiles { explorer: documenter })) ERR_NOT_AUTHORIZED)
    (asserts! (<= intensity-level MAX_ARCHETYPE_INTENSITY) ERR_ARCHETYPE_VIOLATION)
    (asserts! (<= collective-presence u100) ERR_INVALID_ANALYSIS)
    (asserts! (<= psychological-impact u10) ERR_INVALID_ANALYSIS)
    
    (map-set archetypal-manifestations
      { manifestation-id: manifestation-id }
      {
        archetype-name: archetype-name,
        manifestation-context: manifestation-context,
        intensity-level: intensity-level,
        collective-presence: collective-presence,
        cultural-variations: cultural-variations,
        psychological-impact: psychological-impact,
        documented-by: documenter,
        cross-references: cross-references,
        manifestation-timestamp: stacks-block-height
      }
    )
    
    (update-archetype-discoveries)
    (var-set analysis-counter manifestation-id)
    (ok manifestation-id)
  )
)

;; Record collective phenomenon
(define-public (record-collective-phenomenon
  (phenomenon-name (string-ascii 80))
  (participants-involved uint)
  (phenomenon-intensity uint)
  (duration-observed uint)
  (geographical-spread uint)
  (consciousness-depth-required uint)
  (phenomenon-description (string-ascii 200))
)
  (let (
    (phenomenon-id (+ (var-get analysis-counter) u1))
    (researcher tx-sender)
  )
    (asserts! (is-some (map-get? explorer-profiles { explorer: researcher })) ERR_NOT_AUTHORIZED)
    (asserts! (>= participants-involved u2) ERR_INVALID_ANALYSIS)
    (asserts! (<= phenomenon-intensity u10) ERR_INVALID_ANALYSIS)
    (asserts! (<= geographical-spread u100) ERR_INVALID_ANALYSIS)
    (asserts! (<= consciousness-depth-required u100) ERR_CONSCIOUSNESS_BREACH)
    
    (let (
      (validation-level (calculate-phenomenon-validation participants-involved phenomenon-intensity geographical-spread))
    )
      (map-set collective-phenomena
        { phenomenon-id: phenomenon-id }
        {
          phenomenon-name: phenomenon-name,
          participants-involved: participants-involved,
          phenomenon-intensity: phenomenon-intensity,
          duration-observed: duration-observed,
          geographical-spread: geographical-spread,
          consciousness-depth-required: consciousness-depth-required,
          phenomenon-description: phenomenon-description,
          discovery-researcher: researcher,
          validation-level: validation-level
        }
      )
      
      (var-set analysis-counter phenomenon-id)
      (ok phenomenon-id)
    )
  )
)

;; Update symbol verification status
(define-public (verify-dream-symbol (symbol-id uint) (status (string-ascii 20)))
  (let (
    (symbol (unwrap! (map-get? dream-symbol-registry { symbol-id: symbol-id }) ERR_PATTERN_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    (map-set dream-symbol-registry
      { symbol-id: symbol-id }
      (merge symbol {
        verification-status: status
      })
    )
    
    ;; Update frequency if verified
    (if (is-eq status "verified")
      (map-set dream-symbol-registry
        { symbol-id: symbol-id }
        (merge symbol {
          frequency-across-dreams: (+ (get frequency-across-dreams symbol) u1)
        })
      )
      true
    )
    
    (ok true)
  )
)

;; Private helper functions
(define-private (update-explorer-discoveries (explorer principal))
  (let (
    (profile (unwrap-panic (map-get? explorer-profiles { explorer: explorer })))
  )
    (map-set explorer-profiles
      { explorer: explorer }
      (merge profile {
        archetype-discoveries: (+ (get archetype-discoveries profile) u1),
        total-analyses: (+ (get total-analyses profile) u1)
      })
    )
  )
)

(define-private (update-explorer-patterns (explorer principal))
  (let (
    (profile (unwrap-panic (map-get? explorer-profiles { explorer: explorer })))
  )
    (map-set explorer-profiles
      { explorer: explorer }
      (merge profile {
        pattern-recognitions: (+ (get pattern-recognitions profile) u1),
        total-analyses: (+ (get total-analyses profile) u1)
      })
    )
  )
)

(define-private (calculate-pattern-validation (confidence uint) (frequency uint) (correlation uint))
  (let (
    (weighted-score (+ (* confidence u4) (* frequency u3) (* correlation u3)))
    (normalized-score (/ weighted-score u10))
  )
    (if (> normalized-score u10) u10 normalized-score)
  )
)

(define-private (calculate-connection-duration (strength uint) (synchronicity uint))
  (+ (* strength u2) (* synchronicity u5)) ;; Duration in minutes
)

(define-private (calculate-phenomenon-validation (participants uint) (intensity uint) (spread uint))
  (let (
    (base-score (+ (* participants u3) (* intensity u4) (* spread u3)))
    (normalized (/ base-score u10))
  )
    (if (> normalized u10) u10 normalized)
  )
)

(define-private (update-collective-consciousness-depth (connection-strength uint))
  (let (
    (current-depth (var-get collective-consciousness-depth))
    (depth-contribution (/ connection-strength u10))
    (new-depth (+ current-depth depth-contribution))
    (capped-depth (if (> new-depth u100) u100 new-depth))
  )
    (var-set collective-consciousness-depth capped-depth)
  )
)

(define-private (update-archetype-discoveries)
  (let (
    (current-count (var-get archetype-discovery-count))
  )
    (var-set archetype-discovery-count (+ current-count u1))
  )
)

;; Read-only functions
(define-read-only (get-explorer-profile (explorer principal))
  (map-get? explorer-profiles { explorer: explorer })
)

(define-read-only (get-dream-symbol (symbol-id uint))
  (map-get? dream-symbol-registry { symbol-id: symbol-id })
)

(define-read-only (get-psychological-pattern (pattern-id uint))
  (map-get? psychological-patterns { pattern-id: pattern-id })
)

(define-read-only (get-consciousness-connection (connection-id uint))
  (map-get? consciousness-connections { connection-id: connection-id })
)

(define-read-only (get-archetypal-manifestation (manifestation-id uint))
  (map-get? archetypal-manifestations { manifestation-id: manifestation-id })
)

(define-read-only (get-collective-phenomenon (phenomenon-id uint))
  (map-get? collective-phenomena { phenomenon-id: phenomenon-id })
)

(define-read-only (get-collective-consciousness-depth)
  (var-get collective-consciousness-depth)
)

(define-read-only (get-total-explorers)
  (var-get total-explorers)
)

(define-read-only (get-analysis-counter)
  (var-get analysis-counter)
)

(define-read-only (get-archetype-discovery-count)
  (var-get archetype-discovery-count)
)

(define-read-only (is-exploration-active)
  (var-get exploration-active)
)


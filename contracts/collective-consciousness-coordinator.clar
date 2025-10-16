;; Collective Consciousness Coordinator Contract
;; Coordinate global collective consciousness network and shared awareness systems
;; Enable group intelligence, mental synchronization, and species-wide consciousness evolution

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u1000))
(define-constant ERR-PARTICIPANT-NOT-FOUND (err u1001))
(define-constant ERR-INVALID-PARAMETERS (err u1002))
(define-constant ERR-SESSION-NOT-ACTIVE (err u1003))
(define-constant MIN-SYNCHRONIZATION-SCORE u75)
(define-constant MAX-PARTICIPANTS-PER-SESSION u100)

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var total-participants uint u0)
(define-data-var active-sessions uint u0)
(define-data-var network-synchronization-level uint u0)
(define-data-var consciousness-evolution-score uint u50)

;; Data Maps
(define-map consciousness-participants
  principal
  {
    name: (string-ascii 100),
    consciousness-level: uint,
    synchronization-ability: uint,
    group-intelligence-contribution: uint,
    sessions-participated: uint,
    total-sync-time: uint,
    registration-date: uint,
    is-active: bool
  }
)

(define-map shared-awareness-sessions
  uint
  {
    session-leader: principal,
    session-type: (string-ascii 50),
    objective: (string-ascii 200),
    participant-count: uint,
    synchronization-level: uint,
    collective-insight-score: uint,
    start-time: uint,
    duration: uint,
    is-active: bool
  }
)

(define-map session-participants
  { session-id: uint, participant: principal }
  {
    join-time: uint,
    synchronization-score: uint,
    contribution-level: uint,
    consciousness-state: (string-ascii 30),
    is-synchronized: bool
  }
)

(define-map group-intelligence-tasks
  uint
  {
    task-creator: principal,
    task-description: (string-ascii 300),
    complexity-level: uint,
    required-participants: uint,
    current-participants: uint,
    collective-solution-quality: uint,
    task-status: (string-ascii 20),
    creation-time: uint,
    completion-time: uint
  }
)

(define-map consciousness-evolution-metrics
  principal
  {
    base-consciousness-level: uint,
    current-consciousness-level: uint,
    evolution-rate: uint,
    peak-synchronization-achieved: uint,
    collective-insights-gained: uint,
    species-contribution-score: uint
  }
)

;; Private Functions
(define-private (calculate-synchronization-level (participants uint) (avg-sync-score uint))
  (if (and (> participants u0) (> avg-sync-score u0))
    (/ (* participants avg-sync-score) u10)
    u0
  )
)

(define-private (update-consciousness-evolution (participant principal) (session-impact uint))
  (let ((current-metrics (default-to
                           {
                             base-consciousness-level: u50,
                             current-consciousness-level: u50,
                             evolution-rate: u1,
                             peak-synchronization-achieved: u0,
                             collective-insights-gained: u0,
                             species-contribution-score: u0
                           }
                           (map-get? consciousness-evolution-metrics participant))))
    (map-set consciousness-evolution-metrics participant
      (merge current-metrics
        {
          current-consciousness-level: (+ (get current-consciousness-level current-metrics) session-impact),
          evolution-rate: (+ (get evolution-rate current-metrics) u1),
          collective-insights-gained: (+ (get collective-insights-gained current-metrics) u1)
        }))
    (ok true)
  )
)

;; Public Functions
(define-public (register-consciousness-participant
  (name (string-ascii 100))
  (initial-consciousness-level uint))
  (begin
    (map-set consciousness-participants tx-sender
      {
        name: name,
        consciousness-level: initial-consciousness-level,
        synchronization-ability: u50,
        group-intelligence-contribution: u0,
        sessions-participated: u0,
        total-sync-time: u0,
        registration-date: stacks-block-height,
        is-active: true
      })
    (var-set total-participants (+ (var-get total-participants) u1))
    (ok true)
  )
)

(define-public (create-shared-awareness-session
  (session-type (string-ascii 50))
  (objective (string-ascii 200))
  (duration uint))
  (let ((session-id (+ (var-get session-counter) u1)))
    (map-set shared-awareness-sessions session-id
      {
        session-leader: tx-sender,
        session-type: session-type,
        objective: objective,
        participant-count: u0,
        synchronization-level: u0,
        collective-insight-score: u0,
        start-time: stacks-block-height,
        duration: duration,
        is-active: true
      })
    (var-set session-counter session-id)
    (var-set active-sessions (+ (var-get active-sessions) u1))
    (ok session-id)
  )
)

(define-public (join-consciousness-session
  (session-id uint))
  (let ((session-data (unwrap! (map-get? shared-awareness-sessions session-id) ERR-SESSION-NOT-ACTIVE))
        (participant-data (unwrap! (map-get? consciousness-participants tx-sender) ERR-PARTICIPANT-NOT-FOUND)))
    (if (get is-active session-data)
      (begin
        (map-set session-participants { session-id: session-id, participant: tx-sender }
          {
            join-time: stacks-block-height,
            synchronization-score: u0,
            contribution-level: (get group-intelligence-contribution participant-data),
            consciousness-state: "connecting",
            is-synchronized: false
          })
        (map-set shared-awareness-sessions session-id
          (merge session-data
            {
              participant-count: (+ (get participant-count session-data) u1)
            }))
        (ok true)
      )
      ERR-SESSION-NOT-ACTIVE
    )
  )
)

(define-public (update-synchronization-state
  (session-id uint)
  (participant principal)
  (sync-score uint)
  (consciousness-state (string-ascii 30)))
  (let ((session-participant-data (unwrap! (map-get? session-participants { session-id: session-id, participant: participant }) ERR-PARTICIPANT-NOT-FOUND)))
    (map-set session-participants { session-id: session-id, participant: participant }
      (merge session-participant-data
        {
          synchronization-score: sync-score,
          consciousness-state: consciousness-state,
          is-synchronized: (>= sync-score MIN-SYNCHRONIZATION-SCORE)
        }))
    (unwrap! (update-consciousness-evolution participant (/ sync-score u10)) ERR-INVALID-PARAMETERS)
    (ok true)
  )
)

(define-public (create-group-intelligence-task
  (task-description (string-ascii 300))
  (complexity-level uint)
  (required-participants uint))
  (let ((task-id (+ (var-get session-counter) u1)))
    (map-set group-intelligence-tasks task-id
      {
        task-creator: tx-sender,
        task-description: task-description,
        complexity-level: complexity-level,
        required-participants: required-participants,
        current-participants: u0,
        collective-solution-quality: u0,
        task-status: "open",
        creation-time: stacks-block-height,
        completion-time: u0
      })
    (ok task-id)
  )
)

(define-public (complete-group-task
  (task-id uint)
  (solution-quality uint))
  (let ((task-data (unwrap! (map-get? group-intelligence-tasks task-id) ERR-INVALID-PARAMETERS)))
    (map-set group-intelligence-tasks task-id
      (merge task-data
        {
          collective-solution-quality: solution-quality,
          task-status: "completed",
          completion-time: stacks-block-height
        }))
    (var-set consciousness-evolution-score (+ (var-get consciousness-evolution-score) (/ solution-quality u20)))
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-participant (participant principal))
  (map-get? consciousness-participants participant)
)

(define-read-only (get-awareness-session (session-id uint))
  (map-get? shared-awareness-sessions session-id)
)

(define-read-only (get-session-participant (session-id uint) (participant principal))
  (map-get? session-participants { session-id: session-id, participant: participant })
)

(define-read-only (get-group-task (task-id uint))
  (map-get? group-intelligence-tasks task-id)
)

(define-read-only (get-evolution-metrics (participant principal))
  (map-get? consciousness-evolution-metrics participant)
)

(define-read-only (get-network-statistics)
  {
    total-participants: (var-get total-participants),
    active-sessions: (var-get active-sessions),
    total-sessions: (var-get session-counter),
    network-synchronization: (var-get network-synchronization-level),
    evolution-score: (var-get consciousness-evolution-score)
  }
)

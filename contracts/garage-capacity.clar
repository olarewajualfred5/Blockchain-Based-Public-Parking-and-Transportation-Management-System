;; Public Garage Capacity Monitoring Contract
;; Provides real-time availability and usage tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-GARAGE-NOT-FOUND (err u301))
(define-constant ERR-INVALID-CAPACITY (err u302))
(define-constant ERR-CAPACITY-EXCEEDED (err u303))
(define-constant ERR-ALREADY-EXISTS (err u304))
(define-constant ERR-INVALID-ENTRY (err u305))

;; Data Variables
(define-data-var next-entry-id uint u1)

;; Data Maps
(define-map garages
  { garage-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    total-capacity: uint,
    current-occupancy: uint,
    hourly-rate: uint,
    status: (string-ascii 20),
    last-updated: uint
  }
)

(define-map authorized-operators
  { operator: principal }
  { authorized: bool }
)

(define-map entry-exit-log
  { entry-id: uint }
  {
    garage-id: uint,
    vehicle-id: (string-ascii 20),
    entry-time: uint,
    exit-time: (optional uint),
    operator: principal,
    entry-type: (string-ascii 10) ;; "ENTRY" or "EXIT"
  }
)

(define-map garage-statistics
  { garage-id: uint }
  {
    total-entries-today: uint,
    total-exits-today: uint,
    peak-occupancy-today: uint,
    revenue-today: uint,
    last-reset: uint
  }
)

(define-map hourly-occupancy
  { garage-id: uint, hour: uint }
  { occupancy: uint }
)

;; Authorization Functions
(define-private (is-authorized (caller principal))
  (or
    (is-eq caller CONTRACT-OWNER)
    (default-to false (get authorized (map-get? authorized-operators { operator: caller })))
  )
)

;; Administrative Functions
(define-public (add-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-operators { operator: operator } { authorized: true }))
  )
)

(define-public (remove-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-operators { operator: operator }))
  )
)

;; Garage Management Functions
(define-public (register-garage (garage-id uint) (name (string-ascii 100)) (location (string-ascii 200)) (total-capacity uint) (hourly-rate uint))
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> total-capacity u0) ERR-INVALID-CAPACITY)
    (asserts! (is-none (map-get? garages { garage-id: garage-id })) ERR-ALREADY-EXISTS)

    ;; Register garage
    (map-set garages
      { garage-id: garage-id }
      {
        name: name,
        location: location,
        total-capacity: total-capacity,
        current-occupancy: u0,
        hourly-rate: hourly-rate,
        status: "ACTIVE",
        last-updated: block-height
      }
    )

    ;; Initialize statistics
    (map-set garage-statistics
      { garage-id: garage-id }
      {
        total-entries-today: u0,
        total-exits-today: u0,
        peak-occupancy-today: u0,
        revenue-today: u0,
        last-reset: block-height
      }
    )

    (ok true)
  )
)

(define-public (update-garage-status (garage-id uint) (status (string-ascii 20)))
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? garages { garage-id: garage-id })) ERR-GARAGE-NOT-FOUND)

    (let ((garage-data (unwrap! (map-get? garages { garage-id: garage-id }) ERR-GARAGE-NOT-FOUND)))
      (ok (map-set garages
        { garage-id: garage-id }
        (merge garage-data {
          status: status,
          last-updated: block-height
        })
      ))
    )
  )
)

;; Entry/Exit Tracking Functions
(define-public (record-entry (garage-id uint) (vehicle-id (string-ascii 20)))
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)

    (let (
      (garage-data (unwrap! (map-get? garages { garage-id: garage-id }) ERR-GARAGE-NOT-FOUND))
      (current-occupancy (get current-occupancy garage-data))
      (total-capacity (get total-capacity garage-data))
      (entry-id (var-get next-entry-id))
      (stats-data (unwrap! (map-get? garage-statistics { garage-id: garage-id }) ERR-GARAGE-NOT-FOUND))
    )
      (asserts! (< current-occupancy total-capacity) ERR-CAPACITY-EXCEEDED)

      (let ((new-occupancy (+ current-occupancy u1)))
        ;; Record entry
        (map-set entry-exit-log
          { entry-id: entry-id }
          {
            garage-id: garage-id,
            vehicle-id: vehicle-id,
            entry-time: block-height,
            exit-time: none,
            operator: tx-sender,
            entry-type: "ENTRY"
          }
        )

        ;; Update garage occupancy
        (map-set garages
          { garage-id: garage-id }
          (merge garage-data {
            current-occupancy: new-occupancy,
            last-updated: block-height
          })
        )

        ;; Update statistics
        (map-set garage-statistics
          { garage-id: garage-id }
          (merge stats-data {
            total-entries-today: (+ (get total-entries-today stats-data) u1),
            peak-occupancy-today: (if (> new-occupancy (get peak-occupancy-today stats-data))
                                    new-occupancy
                                    (get peak-occupancy-today stats-data))
          })
        )

        ;; Record hourly occupancy
        (let ((current-hour (/ block-height u144))) ;; Approximate hour
          (map-set hourly-occupancy
            { garage-id: garage-id, hour: current-hour }
            { occupancy: new-occupancy }
          )
        )

        ;; Increment entry ID
        (var-set next-entry-id (+ entry-id u1))
        (ok entry-id)
      )
    )
  )
)

(define-public (record-exit (garage-id uint) (vehicle-id (string-ascii 20)) (payment-amount uint))
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)

    (let (
      (garage-data (unwrap! (map-get? garages { garage-id: garage-id }) ERR-GARAGE-NOT-FOUND))
      (current-occupancy (get current-occupancy garage-data))
      (entry-id (var-get next-entry-id))
      (stats-data (unwrap! (map-get? garage-statistics { garage-id: garage-id }) ERR-GARAGE-NOT-FOUND))
    )
      (asserts! (> current-occupancy u0) ERR-INVALID-ENTRY)

      (let ((new-occupancy (- current-occupancy u1)))
        ;; Record exit
        (map-set entry-exit-log
          { entry-id: entry-id }
          {
            garage-id: garage-id,
            vehicle-id: vehicle-id,
            entry-time: block-height,
            exit-time: (some block-height),
            operator: tx-sender,
            entry-type: "EXIT"
          }
        )

        ;; Update garage occupancy
        (map-set garages
          { garage-id: garage-id }
          (merge garage-data {
            current-occupancy: new-occupancy,
            last-updated: block-height
          })
        )

        ;; Update statistics
        (map-set garage-statistics
          { garage-id: garage-id }
          (merge stats-data {
            total-exits-today: (+ (get total-exits-today stats-data) u1),
            revenue-today: (+ (get revenue-today stats-data) payment-amount)
          })
        )

        ;; Record hourly occupancy
        (let ((current-hour (/ block-height u144))) ;; Approximate hour
          (map-set hourly-occupancy
            { garage-id: garage-id, hour: current-hour }
            { occupancy: new-occupancy }
          )
        )

        ;; Increment entry ID
        (var-set next-entry-id (+ entry-id u1))
        (ok entry-id)
      )
    )
  )
)

;; Read-only Functions
(define-read-only (get-garage-info (garage-id uint))
  (map-get? garages { garage-id: garage-id })
)

(define-read-only (get-availability (garage-id uint))
  (match (map-get? garages { garage-id: garage-id })
    garage-data (some {
      available-spaces: (- (get total-capacity garage-data) (get current-occupancy garage-data)),
      occupancy-rate: (/ (* (get current-occupancy garage-data) u100) (get total-capacity garage-data))
    })
    none
  )
)

(define-read-only (get-garage-statistics (garage-id uint))
  (map-get? garage-statistics { garage-id: garage-id })
)

(define-read-only (get-hourly-occupancy (garage-id uint) (hour uint))
  (map-get? hourly-occupancy { garage-id: garage-id, hour: hour })
)

(define-read-only (get-entry-log (entry-id uint))
  (map-get? entry-exit-log { entry-id: entry-id })
)

(define-read-only (is-garage-full (garage-id uint))
  (match (map-get? garages { garage-id: garage-id })
    garage-data (>= (get current-occupancy garage-data) (get total-capacity garage-data))
    true
  )
)

(define-read-only (get-occupancy-rate (garage-id uint))
  (match (map-get? garages { garage-id: garage-id })
    garage-data (/ (* (get current-occupancy garage-data) u100) (get total-capacity garage-data))
    u0
  )
)

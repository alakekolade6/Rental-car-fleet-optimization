;; Fleet Optimizer Contract
;; Manages vehicle distribution, maintenance scheduling, dynamic pricing, utilization tracking, and reservations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-vehicle-unavailable (err u104))
(define-constant err-invalid-dates (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-invalid-input (err u107))

;; Vehicle status codes
(define-constant status-available u1)
(define-constant status-rented u2)
(define-constant status-maintenance u3)
(define-constant status-retired u4)

;; Data Variables
(define-data-var next-vehicle-id uint u1)
(define-data-var next-reservation-id uint u1)
(define-data-var next-maintenance-id uint u1)
(define-data-var total-vehicles uint u0)
(define-data-var total-reservations uint u0)

;; Data Maps
(define-map vehicles
  { vehicle-id: uint }
  {
    vin: (string-ascii 17),
    make: (string-ascii 50),
    model: (string-ascii 50),
    year: uint,
    vehicle-class: (string-ascii 20),
    location: (string-ascii 100),
    status: uint,
    mileage: uint,
    daily-rate: uint,
    last-maintenance: uint,
    total-rentals: uint,
    total-revenue: uint,
    created-at: uint
  }
)

(define-map reservations
  { reservation-id: uint }
  {
    vehicle-id: uint,
    customer: principal,
    start-date: uint,
    end-date: uint,
    total-cost: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map maintenance-records
  { maintenance-id: uint }
  {
    vehicle-id: uint,
    maintenance-type: (string-ascii 50),
    cost: uint,
    scheduled-date: uint,
    completed-date: (optional uint),
    notes: (string-ascii 200),
    performed-by: principal
  }
)

(define-map pricing-rules
  { location: (string-ascii 100), vehicle-class: (string-ascii 20) }
  {
    base-rate: uint,
    peak-multiplier: uint,
    low-season-discount: uint,
    utilization-threshold: uint
  }
)

(define-map fleet-utilization
  { location: (string-ascii 100) }
  {
    total-vehicles: uint,
    available-vehicles: uint,
    rented-vehicles: uint,
    maintenance-vehicles: uint,
    utilization-rate: uint
  }
)

;; Public Functions

;; Register a new vehicle in the fleet
(define-public (register-vehicle 
    (vin (string-ascii 17))
    (make (string-ascii 50))
    (model (string-ascii 50))
    (year uint)
    (vehicle-class (string-ascii 20))
    (location (string-ascii 100))
    (daily-rate uint))
  (let
    (
      (vehicle-id (var-get next-vehicle-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> daily-rate u0) err-invalid-input)
    (asserts! (> year u1900) err-invalid-input)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        vin: vin,
        make: make,
        model: model,
        year: year,
        vehicle-class: vehicle-class,
        location: location,
        status: status-available,
        mileage: u0,
        daily-rate: daily-rate,
        last-maintenance: block-height,
        total-rentals: u0,
        total-revenue: u0,
        created-at: block-height
      }
    )
    
    (var-set next-vehicle-id (+ vehicle-id u1))
    (var-set total-vehicles (+ (var-get total-vehicles) u1))
    (update-location-stats location)
    (ok vehicle-id)
  )
)

;; Create a new reservation
(define-public (create-reservation
    (vehicle-id uint)
    (start-date uint)
    (end-date uint))
  (let
    (
      (reservation-id (var-get next-reservation-id))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (days (- end-date start-date))
      (total-cost (* days (get daily-rate vehicle)))
    )
    (asserts! (is-eq (get status vehicle) status-available) err-vehicle-unavailable)
    (asserts! (> end-date start-date) err-invalid-dates)
    (asserts! (>= start-date block-height) err-invalid-dates)
    
    (map-set reservations
      { reservation-id: reservation-id }
      {
        vehicle-id: vehicle-id,
        customer: tx-sender,
        start-date: start-date,
        end-date: end-date,
        total-cost: total-cost,
        status: "confirmed",
        created-at: block-height
      }
    )
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: status-rented, total-rentals: (+ (get total-rentals vehicle) u1) })
    )
    
    (var-set next-reservation-id (+ reservation-id u1))
    (var-set total-reservations (+ (var-get total-reservations) u1))
    (ok reservation-id)
  )
)

;; Complete a rental and return vehicle
(define-public (complete-rental
    (reservation-id uint)
    (final-mileage uint))
  (let
    (
      (reservation (unwrap! (map-get? reservations { reservation-id: reservation-id }) err-not-found))
      (vehicle-id (get vehicle-id reservation))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq (get customer reservation) tx-sender) err-unauthorized)
    (asserts! (>= final-mileage (get mileage vehicle)) err-invalid-input)
    
    (map-set reservations
      { reservation-id: reservation-id }
      (merge reservation { status: "completed" })
    )
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        status: status-available,
        mileage: final-mileage,
        total-revenue: (+ (get total-revenue vehicle) (get total-cost reservation))
      })
    )
    
    (ok true)
  )
)

;; Schedule maintenance for a vehicle
(define-public (schedule-maintenance
    (vehicle-id uint)
    (maintenance-type (string-ascii 50))
    (scheduled-date uint)
    (estimated-cost uint)
    (notes (string-ascii 200)))
  (let
    (
      (maintenance-id (var-get next-maintenance-id))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        vehicle-id: vehicle-id,
        maintenance-type: maintenance-type,
        cost: estimated-cost,
        scheduled-date: scheduled-date,
        completed-date: none,
        notes: notes,
        performed-by: tx-sender
      }
    )
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: status-maintenance })
    )
    
    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

;; Complete maintenance and release vehicle
(define-public (complete-maintenance
    (maintenance-id uint)
    (actual-cost uint))
  (let
    (
      (record (unwrap! (map-get? maintenance-records { maintenance-id: maintenance-id }) err-not-found))
      (vehicle-id (get vehicle-id record))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      (merge record {
        completed-date: (some block-height),
        cost: actual-cost
      })
    )
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        status: status-available,
        last-maintenance: block-height
      })
    )
    
    (ok true)
  )
)

;; Set pricing rule for location and vehicle class
(define-public (set-pricing-rule
    (location (string-ascii 100))
    (vehicle-class (string-ascii 20))
    (base-rate uint)
    (peak-multiplier uint)
    (low-season-discount uint)
    (utilization-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> base-rate u0) err-invalid-input)
    
    (map-set pricing-rules
      { location: location, vehicle-class: vehicle-class }
      {
        base-rate: base-rate,
        peak-multiplier: peak-multiplier,
        low-season-discount: low-season-discount,
        utilization-threshold: utilization-threshold
      }
    )
    (ok true)
  )
)

;; Update vehicle status
(define-public (update-vehicle-status
    (vehicle-id uint)
    (new-status uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-status status-retired) err-invalid-status)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { status: new-status })
    )
    (ok true)
  )
)

;; Adjust pricing based on demand
(define-public (adjust-pricing
    (vehicle-id uint)
    (new-daily-rate uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-daily-rate u0) err-invalid-input)
    
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { daily-rate: new-daily-rate })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get vehicle information
(define-read-only (get-vehicle-info (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

;; Get reservation details
(define-read-only (get-reservation (reservation-id uint))
  (map-get? reservations { reservation-id: reservation-id })
)

;; Get maintenance record
(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

;; Get pricing rule
(define-read-only (get-pricing-rule (location (string-ascii 100)) (vehicle-class (string-ascii 20)))
  (map-get? pricing-rules { location: location, vehicle-class: vehicle-class })
)

;; Get fleet utilization for location
(define-read-only (get-fleet-utilization (location (string-ascii 100)))
  (map-get? fleet-utilization { location: location })
)

;; Calculate rental cost
(define-read-only (calculate-rental-cost (vehicle-id uint) (days uint))
  (match (map-get? vehicles { vehicle-id: vehicle-id })
    vehicle (ok (* days (get daily-rate vehicle)))
    err-not-found
  )
)

;; Get total fleet stats
(define-read-only (get-total-vehicles)
  (ok (var-get total-vehicles))
)

(define-read-only (get-total-reservations)
  (ok (var-get total-reservations))
)

;; Check if vehicle is available
(define-read-only (is-vehicle-available (vehicle-id uint))
  (match (map-get? vehicles { vehicle-id: vehicle-id })
    vehicle (ok (is-eq (get status vehicle) status-available))
    err-not-found
  )
)

;; Private Functions

;; Update location statistics
(define-private (update-location-stats (location (string-ascii 100)))
  (let
    (
      (current-stats (default-to
        { total-vehicles: u0, available-vehicles: u0, rented-vehicles: u0, maintenance-vehicles: u0, utilization-rate: u0 }
        (map-get? fleet-utilization { location: location })
      ))
    )
    (map-set fleet-utilization
      { location: location }
      (merge current-stats { total-vehicles: (+ (get total-vehicles current-stats) u1) })
    )
    true
  )
)


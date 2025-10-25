;; title: TeleMed
;; version: 1.0.0
;; summary: Telehealth synthetic tracking for virtual care platforms
;; description: Smart contract for tracking telehealth appointments, remote monitoring devices,
;;              and digital health adoption metrics on the Stacks blockchain

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-rating (err u105))

;; Appointment status codes
(define-constant STATUS-SCHEDULED u1)
(define-constant STATUS-COMPLETED u2)
(define-constant STATUS-CANCELLED u3)
(define-constant STATUS-NO-SHOW u4)

;; Device types
(define-constant DEVICE-BLOOD-PRESSURE u1)
(define-constant DEVICE-GLUCOSE-MONITOR u2)
(define-constant DEVICE-HEART-RATE u3)
(define-constant DEVICE-PULSE-OXIMETER u4)
(define-constant DEVICE-WEIGHT-SCALE u5)

;; data vars
;;
(define-data-var appointment-counter uint u0)
(define-data-var device-counter uint u0)
(define-data-var provider-counter uint u0)
(define-data-var total-appointments uint u0)
(define-data-var total-completed-appointments uint u0)

;; data maps
;;

;; Healthcare providers
(define-map providers
    principal
    {
        name: (string-ascii 100),
        specialization: (string-ascii 100),
        license-number: (string-ascii 50),
        active: bool,
        total-appointments: uint,
        rating: uint,
        registered-at: uint
    }
)

;; Patients
(define-map patients
    principal
    {
        name: (string-ascii 100),
        date-of-birth: uint,
        registered-at: uint,
        total-appointments: uint,
        active: bool
    }
)

;; Telehealth appointments
(define-map appointments
    uint
    {
        patient: principal,
        provider: principal,
        appointment-date: uint,
        duration-minutes: uint,
        status: uint,
        notes: (string-utf8 500),
        created-at: uint,
        completed-at: (optional uint)
    }
)

;; Remote monitoring devices
(define-map devices
    uint
    {
        device-type: uint,
        patient: principal,
        device-id: (string-ascii 100),
        manufacturer: (string-ascii 100),
        activated-at: uint,
        last-sync: (optional uint),
        active: bool
    }
)

;; Device readings
(define-map device-readings
    {device-id: uint, reading-id: uint}
    {
        value: uint,
        timestamp: uint,
        notes: (string-utf8 200)
    }
)

;; Adoption metrics by region
(define-map regional-adoption
    (string-ascii 50)
    {
        total-users: uint,
        total-appointments: uint,
        total-devices: uint,
        adoption-rate: uint,
        last-updated: uint
    }
)

;; public functions
;;

;; Provider registration
(define-public (register-provider (name (string-ascii 100)) (specialization (string-ascii 100)) (license-number (string-ascii 50)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? providers caller)) err-already-exists)
        (map-set providers caller {
            name: name,
            specialization: specialization,
            license-number: license-number,
            active: true,
            total-appointments: u0,
            rating: u0,
            registered-at: block-height
        })
        (var-set provider-counter (+ (var-get provider-counter) u1))
        (ok true)
    )
)

;; Patient registration
(define-public (register-patient (name (string-ascii 100)) (date-of-birth uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? patients caller)) err-already-exists)
        (map-set patients caller {
            name: name,
            date-of-birth: date-of-birth,
            registered-at: block-height,
            total-appointments: u0,
            active: true
        })
        (ok true)
    )
)

;; Schedule appointment
(define-public (schedule-appointment (provider principal) (appointment-date uint) (duration-minutes uint) (notes (string-utf8 500)))
    (let
        (
            (caller tx-sender)
            (appointment-id (+ (var-get appointment-counter) u1))
            (patient-data (unwrap! (map-get? patients caller) err-not-found))
            (provider-data (unwrap! (map-get? providers provider) err-not-found))
        )
        (asserts! (get active patient-data) err-unauthorized)
        (asserts! (get active provider-data) err-unauthorized)

        (map-set appointments appointment-id {
            patient: caller,
            provider: provider,
            appointment-date: appointment-date,
            duration-minutes: duration-minutes,
            status: STATUS-SCHEDULED,
            notes: notes,
            created-at: block-height,
            completed-at: none
        })

        (var-set appointment-counter appointment-id)
        (var-set total-appointments (+ (var-get total-appointments) u1))

        ;; Update patient appointment count
        (map-set patients caller (merge patient-data {total-appointments: (+ (get total-appointments patient-data) u1)}))

        ;; Update provider appointment count
        (map-set providers provider (merge provider-data {total-appointments: (+ (get total-appointments provider-data) u1)}))

        (ok appointment-id)
    )
)

;; Complete appointment
(define-public (complete-appointment (appointment-id uint))
    (let
        (
            (appointment (unwrap! (map-get? appointments appointment-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (or (is-eq caller (get provider appointment)) (is-eq caller (get patient appointment))) err-unauthorized)
        (asserts! (is-eq (get status appointment) STATUS-SCHEDULED) err-invalid-status)

        (map-set appointments appointment-id (merge appointment {
            status: STATUS-COMPLETED,
            completed-at: (some block-height)
        }))

        (var-set total-completed-appointments (+ (var-get total-completed-appointments) u1))
        (ok true)
    )
)

;; Cancel appointment
(define-public (cancel-appointment (appointment-id uint))
    (let
        (
            (appointment (unwrap! (map-get? appointments appointment-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (or (is-eq caller (get provider appointment)) (is-eq caller (get patient appointment))) err-unauthorized)
        (asserts! (is-eq (get status appointment) STATUS-SCHEDULED) err-invalid-status)

        (map-set appointments appointment-id (merge appointment {
            status: STATUS-CANCELLED
        }))

        (ok true)
    )
)

;; Register remote monitoring device
(define-public (register-device (device-type uint) (device-id (string-ascii 100)) (manufacturer (string-ascii 100)))
    (let
        (
            (caller tx-sender)
            (device-counter-id (+ (var-get device-counter) u1))
            (patient-data (unwrap! (map-get? patients caller) err-not-found))
        )
        (asserts! (get active patient-data) err-unauthorized)

        (map-set devices device-counter-id {
            device-type: device-type,
            patient: caller,
            device-id: device-id,
            manufacturer: manufacturer,
            activated-at: block-height,
            last-sync: none,
            active: true
        })

        (var-set device-counter device-counter-id)
        (ok device-counter-id)
    )
)

;; Submit device reading
(define-public (submit-reading (device-id uint) (reading-id uint) (value uint) (notes (string-utf8 200)))
    (let
        (
            (device (unwrap! (map-get? devices device-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get patient device)) err-unauthorized)
        (asserts! (get active device) err-unauthorized)

        (map-set device-readings {device-id: device-id, reading-id: reading-id} {
            value: value,
            timestamp: block-height,
            notes: notes
        })

        ;; Update device last sync
        (map-set devices device-id (merge device {last-sync: (some block-height)}))

        (ok true)
    )
)

;; Rate provider (1-5 scale, stored as 1-5)
(define-public (rate-provider (provider principal) (rating uint))
    (let
        (
            (provider-data (unwrap! (map-get? providers provider) err-not-found))
            (caller tx-sender)
            (patient-data (unwrap! (map-get? patients caller) err-not-found))
        )
        (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
        (asserts! (get active patient-data) err-unauthorized)

        (map-set providers provider (merge provider-data {rating: rating}))
        (ok true)
    )
)

;; Update regional adoption metrics
(define-public (update-regional-adoption (region (string-ascii 50)) (users-count uint) (appointments-count uint) (devices-count uint) (adoption-rate-pct uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set regional-adoption region {
            total-users: users-count,
            total-appointments: appointments-count,
            total-devices: devices-count,
            adoption-rate: adoption-rate-pct,
            last-updated: block-height
        })

        (ok true)
    )
)

;; Deactivate provider
(define-public (deactivate-provider (provider principal))
    (let
        (
            (provider-data (unwrap! (map-get? providers provider) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender provider)) err-owner-only)

        (map-set providers provider (merge provider-data {active: false}))
        (ok true)
    )
)

;; read only functions
;;

;; Get provider details
(define-read-only (get-provider (provider principal))
    (ok (map-get? providers provider))
)

;; Get patient details
(define-read-only (get-patient (patient principal))
    (ok (map-get? patients patient))
)

;; Get appointment details
(define-read-only (get-appointment (appointment-id uint))
    (ok (map-get? appointments appointment-id))
)

;; Get device details
(define-read-only (get-device (device-id uint))
    (ok (map-get? devices device-id))
)

;; Get device reading
(define-read-only (get-reading (device-id uint) (reading-id uint))
    (ok (map-get? device-readings {device-id: device-id, reading-id: reading-id}))
)

;; Get regional adoption metrics
(define-read-only (get-regional-adoption (region (string-ascii 50)))
    (ok (map-get? regional-adoption region))
)

;; Get total appointments
(define-read-only (get-total-appointments)
    (ok (var-get total-appointments))
)

;; Get total completed appointments
(define-read-only (get-total-completed-appointments)
    (ok (var-get total-completed-appointments))
)

;; Get appointment counter
(define-read-only (get-appointment-counter)
    (ok (var-get appointment-counter))
)

;; Get device counter
(define-read-only (get-device-counter)
    (ok (var-get device-counter))
)

;; Get provider counter
(define-read-only (get-provider-counter)
    (ok (var-get provider-counter))
)

;; Calculate adoption rate (completed appointments / total appointments * 100)
(define-read-only (get-adoption-rate)
    (let
        (
            (total (var-get total-appointments))
            (completed (var-get total-completed-appointments))
        )
        (if (is-eq total u0)
            (ok u0)
            (ok (/ (* completed u100) total))
        )
    )
)

;; private functions
;;

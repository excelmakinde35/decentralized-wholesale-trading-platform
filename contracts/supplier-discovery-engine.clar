;; Supplier Discovery Engine Contract
;; Help businesses discover qualified suppliers and trading partners
;; Verify supplier credentials, compare pricing and terms, facilitate introductions, and build trading relationships

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u600))
(define-constant ERR_NOT_FOUND (err u601))
(define-constant ERR_ALREADY_EXISTS (err u602))
(define-constant ERR_INVALID_DATA (err u603))
(define-constant ERR_INSUFFICIENT_RATING (err u604))
(define-constant ERR_VERIFICATION_FAILED (err u605))
(define-constant ERR_RELATIONSHIP_EXISTS (err u606))

;; Data Variables
(define-data-var next-supplier-id uint u1)
(define-data-var next-capability-id uint u1)
(define-data-var next-quote-id uint u1)
(define-data-var next-relationship-id uint u1)
(define-data-var next-review-id uint u1)

;; Data Maps
;; Supplier profiles
(define-map suppliers
    { supplier-id: uint }
    {
        company-name: (string-ascii 100),
        business-registration: (string-ascii 50),
        industry-type: (string-ascii 50),
        location: (string-ascii 100),
        contact-info: (string-ascii 150),
        website: (string-ascii 100),
        established-year: uint,
        employee-count: uint,
        annual-revenue: uint,
        certification-level: uint,
        quality-rating: uint,
        reliability-score: uint,
        response-time-hours: uint,
        is-verified: bool,
        is-active: bool,
        registration-date: uint,
        registered-by: principal
    }
)

;; Supplier capabilities and offerings
(define-map supplier-capabilities
    { capability-id: uint }
    {
        supplier-id: uint,
        product-category: (string-ascii 50),
        product-name: (string-ascii 100),
        minimum-order-quantity: uint,
        maximum-order-quantity: uint,
        price-per-unit: uint,
        currency: (string-ascii 10),
        lead-time-days: uint,
        quality-certifications: (string-ascii 150),
        production-capacity: uint,
        geographic-coverage: (string-ascii 100),
        is-available: bool,
        last-updated: uint
    }
)

;; Price quotes and proposals
(define-map supplier-quotes
    { quote-id: uint }
    {
        supplier-id: uint,
        buyer-id: uint,
        product-category: (string-ascii 50),
        product-specifications: (string-ascii 200),
        quantity-requested: uint,
        quoted-price: uint,
        total-amount: uint,
        delivery-timeline: uint,
        payment-terms: (string-ascii 100),
        quote-expiry: uint,
        status: (string-ascii 20),
        additional-notes: (string-ascii 200),
        created-by: principal,
        quote-date: uint
    }
)

;; Business relationships
(define-map business-relationships
    { relationship-id: uint }
    {
        buyer-id: uint,
        supplier-id: uint,
        relationship-type: (string-ascii 30),
        relationship-status: (string-ascii 20),
        established-date: uint,
        total-transactions: uint,
        total-transaction-value: uint,
        average-order-value: uint,
        last-transaction-date: uint,
        trust-score: uint,
        preferred-terms: (string-ascii 100),
        relationship-notes: (string-ascii 200)
    }
)

;; Performance reviews and ratings
(define-map supplier-reviews
    { review-id: uint }
    {
        supplier-id: uint,
        reviewer-id: uint,
        transaction-id: uint,
        overall-rating: uint,
        quality-rating: uint,
        delivery-rating: uint,
        communication-rating: uint,
        pricing-rating: uint,
        review-title: (string-ascii 100),
        review-text: (string-ascii 300),
        would-recommend: bool,
        review-date: uint,
        is-verified-purchase: bool
    }
)

;; Supplier certifications and credentials
(define-map supplier-certifications
    { supplier-id: uint, certification-type: (string-ascii 50) }
    {
        certification-name: (string-ascii 100),
        issuing-authority: (string-ascii 100),
        certification-number: (string-ascii 50),
        issue-date: uint,
        expiry-date: uint,
        verification-status: (string-ascii 20),
        verification-date: uint,
        verified-by: principal
    }
)

;; Search preferences and filters
(define-map search-preferences
    { buyer-id: uint, preference-name: (string-ascii 50) }
    {
        product-categories: (string-ascii 200),
        preferred-locations: (string-ascii 150),
        minimum-quality-rating: uint,
        maximum-price-range: uint,
        preferred-payment-terms: (string-ascii 100),
        minimum-order-quantity: uint,
        maximum-lead-time: uint,
        required-certifications: (string-ascii 150),
        last-updated: uint
    }
)

;; Read-only functions

;; Get supplier profile
(define-read-only (get-supplier (supplier-id uint))
    (map-get? suppliers { supplier-id: supplier-id })
)

;; Get supplier capability
(define-read-only (get-supplier-capability (capability-id uint))
    (map-get? supplier-capabilities { capability-id: capability-id })
)

;; Get supplier quote
(define-read-only (get-supplier-quote (quote-id uint))
    (map-get? supplier-quotes { quote-id: quote-id })
)

;; Get business relationship
(define-read-only (get-business-relationship (relationship-id uint))
    (map-get? business-relationships { relationship-id: relationship-id })
)

;; Get supplier review
(define-read-only (get-supplier-review (review-id uint))
    (map-get? supplier-reviews { review-id: review-id })
)

;; Get supplier certification
(define-read-only (get-supplier-certification (supplier-id uint) (certification-type (string-ascii 50)))
    (map-get? supplier-certifications { supplier-id: supplier-id, certification-type: certification-type })
)

;; Get search preferences
(define-read-only (get-search-preferences (buyer-id uint) (preference-name (string-ascii 50)))
    (map-get? search-preferences { buyer-id: buyer-id, preference-name: preference-name })
)

;; Calculate supplier overall score
(define-read-only (calculate-supplier-score (supplier-id uint))
    (match (map-get? suppliers { supplier-id: supplier-id })
        supplier (let
                    (
                        (quality (get quality-rating supplier))
                        (reliability (get reliability-score supplier))
                        (certification (get certification-level supplier))
                        (response-bonus (if (<= (get response-time-hours supplier) u24) u10 u0))
                        (verification-bonus (if (get is-verified supplier) u15 u0))
                    )
                    (+ (/ (+ quality reliability certification) u3) response-bonus verification-bonus)
                )
        u0
    )
)

;; Check supplier qualification for requirements
(define-read-only (check-supplier-qualification 
    (supplier-id uint) 
    (min-quality-rating uint) 
    (max-price uint) 
    (required-quantity uint)
)
    (match (map-get? suppliers { supplier-id: supplier-id })
        supplier (and
                    (get is-active supplier)
                    (get is-verified supplier)
                    (>= (get quality-rating supplier) min-quality-rating)
                 )
        false
    )
)

;; Get supplier match score based on requirements
(define-read-only (get-supplier-match-score
    (supplier-id uint)
    (preferred-location (string-ascii 100))
    (required-quantity uint)
    (max-price uint)
)
    (match (map-get? suppliers { supplier-id: supplier-id })
        supplier (let
                    (
                        (base-score (calculate-supplier-score supplier-id))
                        (location-match (if (is-eq (get location supplier) preferred-location) u20 u0))
                        (rating-bonus (if (>= (get quality-rating supplier) u90) u15 u0))
                        (reliability-bonus (if (>= (get reliability-score supplier) u85) u10 u0))
                    )
                    (+ base-score location-match rating-bonus reliability-bonus)
                )
        u0
    )
)

;; Public functions

;; Register supplier
(define-public (register-supplier
    (company-name (string-ascii 100))
    (business-registration (string-ascii 50))
    (industry-type (string-ascii 50))
    (location (string-ascii 100))
    (contact-info (string-ascii 150))
    (website (string-ascii 100))
    (established-year uint)
    (employee-count uint)
    (annual-revenue uint)
)
    (let
        (
            (supplier-id (var-get next-supplier-id))
        )
        (asserts! (> (len company-name) u0) ERR_INVALID_DATA)
        (asserts! (> (len business-registration) u0) ERR_INVALID_DATA)
        (asserts! (> established-year u1900) ERR_INVALID_DATA)
        
        (map-set suppliers
            { supplier-id: supplier-id }
            {
                company-name: company-name,
                business-registration: business-registration,
                industry-type: industry-type,
                location: location,
                contact-info: contact-info,
                website: website,
                established-year: established-year,
                employee-count: employee-count,
                annual-revenue: annual-revenue,
                certification-level: u1,
                quality-rating: u75,
                reliability-score: u80,
                response-time-hours: u48,
                is-verified: false,
                is-active: true,
                registration-date: stacks-block-height,
                registered-by: tx-sender
            }
        )
        
        (var-set next-supplier-id (+ supplier-id u1))
        (ok supplier-id)
    )
)

;; Add supplier capability
(define-public (add-supplier-capability
    (supplier-id uint)
    (product-category (string-ascii 50))
    (product-name (string-ascii 100))
    (minimum-order-quantity uint)
    (maximum-order-quantity uint)
    (price-per-unit uint)
    (currency (string-ascii 10))
    (lead-time-days uint)
    (quality-certifications (string-ascii 150))
    (production-capacity uint)
    (geographic-coverage (string-ascii 100))
)
    (let
        (
            (capability-id (var-get next-capability-id))
        )
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR_NOT_FOUND)
        (asserts! (> (len product-name) u0) ERR_INVALID_DATA)
        (asserts! (> price-per-unit u0) ERR_INVALID_DATA)
        
        (map-set supplier-capabilities
            { capability-id: capability-id }
            {
                supplier-id: supplier-id,
                product-category: product-category,
                product-name: product-name,
                minimum-order-quantity: minimum-order-quantity,
                maximum-order-quantity: maximum-order-quantity,
                price-per-unit: price-per-unit,
                currency: currency,
                lead-time-days: lead-time-days,
                quality-certifications: quality-certifications,
                production-capacity: production-capacity,
                geographic-coverage: geographic-coverage,
                is-available: true,
                last-updated: stacks-block-height
            }
        )
        
        (var-set next-capability-id (+ capability-id u1))
        (ok capability-id)
    )
)

;; Create supplier quote
(define-public (create-supplier-quote
    (supplier-id uint)
    (buyer-id uint)
    (product-category (string-ascii 50))
    (product-specifications (string-ascii 200))
    (quantity-requested uint)
    (quoted-price uint)
    (delivery-timeline uint)
    (payment-terms (string-ascii 100))
    (quote-expiry uint)
    (additional-notes (string-ascii 200))
)
    (let
        (
            (quote-id (var-get next-quote-id))
            (total-amount (* quantity-requested quoted-price))
        )
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR_NOT_FOUND)
        (asserts! (> quantity-requested u0) ERR_INVALID_DATA)
        (asserts! (> quoted-price u0) ERR_INVALID_DATA)
        (asserts! (> quote-expiry stacks-block-height) ERR_INVALID_DATA)
        
        (map-set supplier-quotes
            { quote-id: quote-id }
            {
                supplier-id: supplier-id,
                buyer-id: buyer-id,
                product-category: product-category,
                product-specifications: product-specifications,
                quantity-requested: quantity-requested,
                quoted-price: quoted-price,
                total-amount: total-amount,
                delivery-timeline: delivery-timeline,
                payment-terms: payment-terms,
                quote-expiry: quote-expiry,
                status: "active",
                additional-notes: additional-notes,
                created-by: tx-sender,
                quote-date: stacks-block-height
            }
        )
        
        (var-set next-quote-id (+ quote-id u1))
        (ok quote-id)
    )
)

;; Establish business relationship
(define-public (establish-business-relationship
    (buyer-id uint)
    (supplier-id uint)
    (relationship-type (string-ascii 30))
    (preferred-terms (string-ascii 100))
    (relationship-notes (string-ascii 200))
)
    (let
        (
            (relationship-id (var-get next-relationship-id))
        )
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR_NOT_FOUND)
        (asserts! (> (len relationship-type) u0) ERR_INVALID_DATA)
        
        (map-set business-relationships
            { relationship-id: relationship-id }
            {
                buyer-id: buyer-id,
                supplier-id: supplier-id,
                relationship-type: relationship-type,
                relationship-status: "active",
                established-date: stacks-block-height,
                total-transactions: u0,
                total-transaction-value: u0,
                average-order-value: u0,
                last-transaction-date: u0,
                trust-score: u75,
                preferred-terms: preferred-terms,
                relationship-notes: relationship-notes
            }
        )
        
        (var-set next-relationship-id (+ relationship-id u1))
        (ok relationship-id)
    )
)

;; Submit supplier review
(define-public (submit-supplier-review
    (supplier-id uint)
    (reviewer-id uint)
    (transaction-id uint)
    (overall-rating uint)
    (quality-rating uint)
    (delivery-rating uint)
    (communication-rating uint)
    (pricing-rating uint)
    (review-title (string-ascii 100))
    (review-text (string-ascii 300))
    (would-recommend bool)
)
    (let
        (
            (review-id (var-get next-review-id))
        )
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR_NOT_FOUND)
        (asserts! (<= overall-rating u5) ERR_INVALID_DATA)
        (asserts! (<= quality-rating u5) ERR_INVALID_DATA)
        (asserts! (<= delivery-rating u5) ERR_INVALID_DATA)
        (asserts! (> (len review-title) u0) ERR_INVALID_DATA)
        
        (map-set supplier-reviews
            { review-id: review-id }
            {
                supplier-id: supplier-id,
                reviewer-id: reviewer-id,
                transaction-id: transaction-id,
                overall-rating: overall-rating,
                quality-rating: quality-rating,
                delivery-rating: delivery-rating,
                communication-rating: communication-rating,
                pricing-rating: pricing-rating,
                review-title: review-title,
                review-text: review-text,
                would-recommend: would-recommend,
                review-date: stacks-block-height,
                is-verified-purchase: true
            }
        )
        
        ;; Update supplier ratings based on new review
        (match (map-get? suppliers { supplier-id: supplier-id })
            supplier (let
                        (
                            (current-quality (get quality-rating supplier))
                            (new-quality (/ (+ current-quality (* quality-rating u20)) u2))
                            (current-reliability (get reliability-score supplier))
                            (new-reliability (/ (+ current-reliability (* delivery-rating u20)) u2))
                        )
                        (map-set suppliers
                            { supplier-id: supplier-id }
                            (merge supplier {
                                quality-rating: new-quality,
                                reliability-score: new-reliability
                            })
                        )
                     )
            false
        )
        
        (var-set next-review-id (+ review-id u1))
        (ok review-id)
    )
)

;; Add supplier certification
(define-public (add-supplier-certification
    (supplier-id uint)
    (certification-type (string-ascii 50))
    (certification-name (string-ascii 100))
    (issuing-authority (string-ascii 100))
    (certification-number (string-ascii 50))
    (issue-date uint)
    (expiry-date uint)
)
    (begin
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR_NOT_FOUND)
        (asserts! (> (len certification-name) u0) ERR_INVALID_DATA)
        (asserts! (> (len issuing-authority) u0) ERR_INVALID_DATA)
        (asserts! (< issue-date expiry-date) ERR_INVALID_DATA)
        
        (map-set supplier-certifications
            { supplier-id: supplier-id, certification-type: certification-type }
            {
                certification-name: certification-name,
                issuing-authority: issuing-authority,
                certification-number: certification-number,
                issue-date: issue-date,
                expiry-date: expiry-date,
                verification-status: "pending",
                verification-date: u0,
                verified-by: tx-sender
            }
        )
        
        (ok true)
    )
)

;; Verify supplier
(define-public (verify-supplier (supplier-id uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        
        (match (map-get? suppliers { supplier-id: supplier-id })
            supplier (begin
                        (map-set suppliers
                            { supplier-id: supplier-id }
                            (merge supplier {
                                is-verified: true,
                                certification-level: (+ (get certification-level supplier) u1)
                            })
                        )
                        (ok true)
                     )
            ERR_NOT_FOUND
        )
    )
)

;; Update relationship after transaction
(define-public (update-relationship-transaction
    (relationship-id uint)
    (transaction-value uint)
)
    (begin
        (match (map-get? business-relationships { relationship-id: relationship-id })
            relationship (begin
                            (let
                                (
                                    (new-total-transactions (+ (get total-transactions relationship) u1))
                                    (new-total-value (+ (get total-transaction-value relationship) transaction-value))
                                    (new-average-value (/ new-total-value new-total-transactions))
                                    (trust-boost (if (> new-total-transactions u5) u5 u0))
                                    (new-trust-score (+ (get trust-score relationship) trust-boost))
                                )
                                (map-set business-relationships
                                    { relationship-id: relationship-id }
                                    (merge relationship {
                                        total-transactions: new-total-transactions,
                                        total-transaction-value: new-total-value,
                                        average-order-value: new-average-value,
                                        last-transaction-date: stacks-block-height,
                                        trust-score: (if (> new-trust-score u100) u100 new-trust-score)
                                    })
                                )
                            )
                            (ok true)
                         )
            (err ERR_NOT_FOUND)
        )
    )
)

;; Update search preferences
(define-public (update-search-preferences
    (buyer-id uint)
    (preference-name (string-ascii 50))
    (product-categories (string-ascii 200))
    (preferred-locations (string-ascii 150))
    (minimum-quality-rating uint)
    (maximum-price-range uint)
    (required-certifications (string-ascii 150))
)
    (begin
        (asserts! (> (len preference-name) u0) ERR_INVALID_DATA)
        (asserts! (<= minimum-quality-rating u100) ERR_INVALID_DATA)
        
        (map-set search-preferences
            { buyer-id: buyer-id, preference-name: preference-name }
            {
                product-categories: product-categories,
                preferred-locations: preferred-locations,
                minimum-quality-rating: minimum-quality-rating,
                maximum-price-range: maximum-price-range,
                preferred-payment-terms: "net-30",
                minimum-order-quantity: u1,
                maximum-lead-time: u30,
                required-certifications: required-certifications,
                last-updated: stacks-block-height
            }
        )
        
        (ok true)
    )
)

;; title: supplier-discovery-engine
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


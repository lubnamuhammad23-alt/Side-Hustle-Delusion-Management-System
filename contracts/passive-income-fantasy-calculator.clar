;; Passive Income Fantasy Calculator
;; Generates realistic timelines for when your Etsy shop will replace your day job (spoiler: never)

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_INPUT (err u101))
(define-constant ERR_CALCULATION_ERROR (err u102))
(define-constant ERR_BUSINESS_NOT_FOUND (err u103))
(define-constant ERR_ALREADY_EXISTS (err u104))

;; Reality check factors (scaled by 100 for precision)
(define-constant MARKET_SATURATION_FACTOR u150) ;; 1.5x adjustment
(define-constant PROCRASTINATION_PENALTY u200) ;; 2x penalty
(define-constant OVERHEAD_MULTIPLIER u130) ;; 1.3x for hidden costs
(define-constant OPTIMISM_BIAS_CORRECTION u300) ;; 3x reality adjustment

;; Data structures
(define-map business-projections
    { business-id: uint }
    {
        owner: principal,
        business-type: (string-ascii 50),
        initial-investment: uint,
        projected-monthly-revenue: uint,
        target-replacement-income: uint,
        created-at: uint,
        reality-adjusted: bool,
        actual-timeline: uint,
        excuse-count: uint
    }
)

(define-map user-stats
    { user: principal }
    {
        total-businesses: uint,
        successful-predictions: uint,
        failed-predictions: uint,
        average-optimism-score: uint,
        total-excuses-generated: uint
    }
)

(define-map excuse-library
    { excuse-id: uint }
    {
        excuse-text: (string-ascii 200),
        category: (string-ascii 30),
        usage-count: uint,
        effectiveness-rating: uint
    }
)

(define-data-var next-business-id uint u1)
(define-data-var next-excuse-id uint u1)
(define-data-var total-businesses-analyzed uint u0)
(define-data-var global-reality-check-enabled bool true)

;; Private functions

;; Apply market reality adjustments to projections
(define-private (apply-reality-checks (projected-revenue uint) (business-type (string-ascii 50)))
    (let (
        (market-adjusted (* projected-revenue MARKET_SATURATION_FACTOR))
        (procrastination-adjusted (* market-adjusted PROCRASTINATION_PENALTY))
        (overhead-adjusted (* procrastination-adjusted OVERHEAD_MULTIPLIER))
        (final-adjusted (/ (* overhead-adjusted OPTIMISM_BIAS_CORRECTION) u10000))
    )
        final-adjusted
    )
)

;; Calculate months to reach target income
(define-private (calculate-timeline (monthly-revenue uint) (target-income uint))
    (if (> monthly-revenue u0)
        (/ target-income monthly-revenue)
        u999 ;; Return "never" indicator
    )
)

;; Generate optimism score based on projections vs reality
(define-private (calculate-optimism-score (projected uint) (reality-adjusted uint))
    (if (> reality-adjusted u0)
        (/ (* projected u100) reality-adjusted)
        u999 ;; Maximum optimism
    )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (success bool) (optimism-score uint))
    (let (
        (current-stats (default-to
            { total-businesses: u0, successful-predictions: u0, failed-predictions: u0, 
              average-optimism-score: u100, total-excuses-generated: u0 }
            (map-get? user-stats { user: user })
        ))
        (new-total (+ (get total-businesses current-stats) u1))
        (new-successful (if success (+ (get successful-predictions current-stats) u1) (get successful-predictions current-stats)))
        (new-failed (if success (get failed-predictions current-stats) (+ (get failed-predictions current-stats) u1)))
        (new-avg-optimism (/ (+ (* (get average-optimism-score current-stats) (get total-businesses current-stats)) optimism-score) new-total))
    )
        (map-set user-stats { user: user }
            {
                total-businesses: new-total,
                successful-predictions: new-successful,
                failed-predictions: new-failed,
                average-optimism-score: new-avg-optimism,
                total-excuses-generated: (get total-excuses-generated current-stats)
            }
        )
    )
)

;; Public functions

;; Create a new business projection
(define-public (create-business-projection 
    (business-type (string-ascii 50))
    (initial-investment uint)
    (projected-monthly-revenue uint)
    (target-replacement-income uint)
)
    (let (
        (business-id (var-get next-business-id))
        (reality-adjusted-revenue (apply-reality-checks projected-monthly-revenue business-type))
        (timeline (calculate-timeline reality-adjusted-revenue target-replacement-income))
        (optimism-score (calculate-optimism-score projected-monthly-revenue reality-adjusted-revenue))
    )
        (asserts! (> projected-monthly-revenue u0) ERR_INVALID_INPUT)
        (asserts! (> target-replacement-income u0) ERR_INVALID_INPUT)
        
        (map-set business-projections { business-id: business-id }
            {
                owner: tx-sender,
                business-type: business-type,
                initial-investment: initial-investment,
                projected-monthly-revenue: projected-monthly-revenue,
                target-replacement-income: target-replacement-income,
                created-at: stacks-block-height,
                reality-adjusted: (var-get global-reality-check-enabled),
                actual-timeline: timeline,
                excuse-count: u0
            }
        )
        
        (update-user-stats tx-sender false optimism-score)
        (var-set next-business-id (+ business-id u1))
        (var-set total-businesses-analyzed (+ (var-get total-businesses-analyzed) u1))
        
        (ok {
            business-id: business-id,
            projected-timeline: (calculate-timeline projected-monthly-revenue target-replacement-income),
            reality-adjusted-timeline: timeline,
            reality-check-factor: (/ (* reality-adjusted-revenue u100) projected-monthly-revenue),
            optimism-score: optimism-score,
            recommendation: (if (> timeline u24) "Consider keeping your day job" "Cautiously optimistic")
        })
    )
)

;; Generate an excuse for missed milestones
(define-public (generate-excuse (business-id uint) (excuse-category (string-ascii 30)))
    (let (
        (business (unwrap! (map-get? business-projections { business-id: business-id }) ERR_BUSINESS_NOT_FOUND))
        (excuse-id (var-get next-excuse-id))
        (excuse-text (if (is-eq excuse-category "market")
            "The market wasn't ready for my innovative approach"
            (if (is-eq excuse-category "time")
                "I just need more time to properly execute my vision"
                (if (is-eq excuse-category "competition")
                    "Big corporations are copying my ideas"
                    "Economic conditions are temporarily unfavorable"
                )
            )
        ))
    )
        (asserts! (is-eq (get owner business) tx-sender) ERR_UNAUTHORIZED)
        
        ;; Store the excuse
        (map-set excuse-library { excuse-id: excuse-id }
            {
                excuse-text: excuse-text,
                category: excuse-category,
                usage-count: u1,
                effectiveness-rating: u50
            }
        )
        
        ;; Update business projection with excuse count
        (map-set business-projections { business-id: business-id }
            (merge business { excuse-count: (+ (get excuse-count business) u1) })
        )
        
        ;; Update user stats
        (let (
            (current-stats (unwrap! (map-get? user-stats { user: tx-sender }) ERR_UNAUTHORIZED))
        )
            (map-set user-stats { user: tx-sender }
                (merge current-stats { 
                    total-excuses-generated: (+ (get total-excuses-generated current-stats) u1) 
                })
            )
        )
        
        (var-set next-excuse-id (+ excuse-id u1))
        
        (ok {
            excuse-id: excuse-id,
            excuse-text: excuse-text,
            category: excuse-category,
            effectiveness-note: "Remember: The best excuse is a new business idea"
        })
    )
)

;; Track actual progress against projections
(define-public (track-progress (business-id uint) (actual-monthly-revenue uint) (months-elapsed uint))
    (let (
        (business (unwrap! (map-get? business-projections { business-id: business-id }) ERR_BUSINESS_NOT_FOUND))
        (projected-revenue (get projected-monthly-revenue business))
        (performance-ratio (if (> projected-revenue u0) (/ (* actual-monthly-revenue u100) projected-revenue) u0))
        (on-track (>= performance-ratio u80)) ;; 80% of projection considered "on track"
    )
        (asserts! (is-eq (get owner business) tx-sender) ERR_UNAUTHORIZED)
        
        (update-user-stats tx-sender on-track performance-ratio)
        
        (ok {
            business-id: business-id,
            performance-ratio: performance-ratio,
            status: (if on-track "On track" "Behind projections"),
            recommendation: (if on-track 
                "Keep up the good work!" 
                "Time to generate some excuses or pivot to a new idea"
            ),
            excuse-suggestion: (if (< performance-ratio u50) 
                "Consider the 'market conditions' excuse" 
                "Try the 'scaling challenges' excuse"
            )
        })
    )
)

;; Calculate Etsy shop timeline (specialized function)
(define-public (calculate-etsy-timeline 
    (items-per-month uint)
    (average-price-per-item uint)
    (target-monthly-income uint)
)
    (let (
        (gross-monthly-revenue (* items-per-month average-price-per-item))
        ;; Apply Etsy-specific reality factors
        (etsy-fees (/ (* gross-monthly-revenue u8) u100)) ;; 8% fees
        (material-costs (/ (* gross-monthly-revenue u30) u100)) ;; 30% materials
        (time-investment-cost (/ (* gross-monthly-revenue u25) u100)) ;; 25% time value
        (net-monthly-revenue (- gross-monthly-revenue (+ etsy-fees (+ material-costs time-investment-cost))))
        (realistic-timeline (if (> net-monthly-revenue u0)
            (/ target-monthly-income net-monthly-revenue)
            u9999 ;; Effectively never
        ))
    )
        (asserts! (> items-per-month u0) ERR_INVALID_INPUT)
        (asserts! (> average-price-per-item u0) ERR_INVALID_INPUT)
        
        (ok {
            gross-revenue: gross-monthly-revenue,
            net-revenue: net-monthly-revenue,
            timeline-months: realistic-timeline,
            timeline-years: (/ realistic-timeline u12),
            reality-check: (if (> realistic-timeline u60) 
                "Consider this a creative hobby, not a business" 
                "Might be worth pursuing seriously"
            ),
            hidden-costs-warning: "Don't forget: packaging, shipping, customer service, tax prep, and storage costs!"
        })
    )
)

;; Read-only functions

;; Get business projection details
(define-read-only (get-business-projection (business-id uint))
    (map-get? business-projections { business-id: business-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats { user: user })
)

;; Get excuse from library
(define-read-only (get-excuse (excuse-id uint))
    (map-get? excuse-library { excuse-id: excuse-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
    (ok {
        total-businesses-analyzed: (var-get total-businesses-analyzed),
        next-business-id: (var-get next-business-id),
        reality-check-enabled: (var-get global-reality-check-enabled),
        total-excuses-available: (var-get next-excuse-id)
    })
)


;; Domain Name Hoarding Justification Engine
;; Provides compelling reasons why purchasing 47 unused domains constitutes 'market research'

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_INPUT (err u101))
(define-constant ERR_DOMAIN_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_JUSTIFIED (err u103))
(define-constant ERR_PORTFOLIO_FULL (err u104))
(define-constant ERR_INSUFFICIENT_JUSTIFICATION (err u105))

;; Domain categories and their investment multipliers
(define-constant TECH_MULTIPLIER u200) ;; 2x for .tech, .io, etc
(define-constant CRYPTO_MULTIPLIER u300) ;; 3x for blockchain related
(define-constant AI_MULTIPLIER u250) ;; 2.5x for AI/ML domains
(define-constant GENERIC_MULTIPLIER u150) ;; 1.5x for .com generics
(define-constant NICHE_MULTIPLIER u180) ;; 1.8x for specific niches

;; Tax optimization constants
(define-constant ANNUAL_DOMAIN_COST u15) ;; Average annual domain cost
(define-constant BUSINESS_EXPENSE_RATE u25) ;; 25% tax savings rate
(define-constant RESEARCH_CLASSIFICATION_BONUS u50) ;; Additional deduction bonus

;; Domain portfolio data structures
(define-map domain-registry
    { domain-id: uint }
    {
        owner: principal,
        domain-name: (string-ascii 100),
        category: (string-ascii 30),
        purchase-price: uint,
        annual-cost: uint,
        purchase-date: uint,
        justification-score: uint,
        development-stage: (string-ascii 20),
        market-trend-alignment: uint,
        projected-value: uint,
        tax-deduction-claimed: bool
    }
)

(define-map portfolio-analysis
    { owner: principal }
    {
        total-domains: uint,
        total-investment: uint,
        portfolio-diversification-score: uint,
        average-justification-strength: uint,
        tax-optimization-savings: uint,
        market-research-classification: bool,
        professional-development-status: bool
    }
)

(define-map market-trends
    { trend-id: uint }
    {
        trend-name: (string-ascii 50),
        relevance-score: uint,
        domain-category: (string-ascii 30),
        future-potential: uint,
        current-adoption-rate: uint,
        investment-recommendation: (string-ascii 20)
    }
)

(define-map justification-templates
    { template-id: uint }
    {
        justification-text: (string-ascii 300),
        category: (string-ascii 30),
        credibility-score: uint,
        usage-count: uint,
        success-rate: uint,
        tax-compliance: bool
    }
)

;; Data variables
(define-data-var next-domain-id uint u1)
(define-data-var next-trend-id uint u1)
(define-data-var next-template-id uint u1)
(define-data-var global-domain-count uint u0)
(define-data-var market-research-mode bool true)
(define-data-var tax-optimization-enabled bool true)

;; Private functions

;; Calculate domain investment potential score
(define-private (calculate-investment-score (category (string-ascii 30)) (domain-name (string-ascii 100)))
    (let (
        (base-multiplier (if (is-eq category "tech")
            TECH_MULTIPLIER
            (if (is-eq category "crypto")
                CRYPTO_MULTIPLIER
                (if (is-eq category "ai")
                    AI_MULTIPLIER
                    (if (is-eq category "niche")
                        NICHE_MULTIPLIER
                        GENERIC_MULTIPLIER
                    )
                )
            )
        ))
        (length-bonus (if (< (len domain-name) u8) u120 u100)) ;; Short domains get 20% bonus
        (final-score (/ (* base-multiplier length-bonus) u100))
    )
        final-score
    )
)

;; Generate market trend alignment score
(define-private (calculate-trend-alignment (category (string-ascii 30)) (purchase-date uint))
    (let (
        (recency-factor (if (> (- stacks-block-height purchase-date) u1000) u80 u120)) ;; Recent purchases score higher
        (category-trend (if (or (is-eq category "ai") (is-eq category "crypto"))
            u150 ;; Hot categories
            u100 ;; Standard categories
        ))
        (alignment-score (/ (* recency-factor category-trend) u100))
    )
        alignment-score
    )
)

;; Calculate tax optimization benefits
(define-private (calculate-tax-benefits (annual-cost uint) (research-classification bool))
    (let (
        (base-deduction (/ (* annual-cost BUSINESS_EXPENSE_RATE) u100))
        (research-bonus (if research-classification RESEARCH_CLASSIFICATION_BONUS u0))
        (total-benefit (+ base-deduction research-bonus))
    )
        total-benefit
    )
)

;; Update portfolio diversification metrics
(define-private (update-portfolio-analysis (owner principal) (new-domain-cost uint) (category (string-ascii 30)))
    (let (
        (current-analysis (default-to
            { total-domains: u0, total-investment: u0, portfolio-diversification-score: u0,
              average-justification-strength: u0, tax-optimization-savings: u0,
              market-research-classification: false, professional-development-status: false }
            (map-get? portfolio-analysis { owner: owner })
        ))
        (new-total-domains (+ (get total-domains current-analysis) u1))
        (new-total-investment (+ (get total-investment current-analysis) new-domain-cost))
        (diversification-bonus (if (> new-total-domains u5) u20 u0))
        (new-diversification-score (+ (get portfolio-diversification-score current-analysis) diversification-bonus))
    )
        (map-set portfolio-analysis { owner: owner }
            {
                total-domains: new-total-domains,
                total-investment: new-total-investment,
                portfolio-diversification-score: new-diversification-score,
                average-justification-strength: (get average-justification-strength current-analysis),
                tax-optimization-savings: (+ (get tax-optimization-savings current-analysis) 
                                            (calculate-tax-benefits new-domain-cost true)),
                market-research-classification: (if (> new-total-domains u3) true false),
                professional-development-status: (if (> new-total-domains u10) true false)
            }
        )
    )
)

;; Public functions

;; Register a new domain purchase with justification
(define-public (justify-domain-purchase
    (domain-name (string-ascii 100))
    (category (string-ascii 30))
    (purchase-price uint)
    (business-rationale (string-ascii 200))
)
    (let (
        (domain-id (var-get next-domain-id))
        (investment-score (calculate-investment-score category domain-name))
        (trend-alignment (calculate-trend-alignment category stacks-block-height))
        (justification-score (+ investment-score trend-alignment))
        (projected-value (/ (* purchase-price justification-score) u100))
    )
        (asserts! (> purchase-price u0) ERR_INVALID_INPUT)
        (asserts! (> (len domain-name) u0) ERR_INVALID_INPUT)
        
        ;; Register the domain
        (map-set domain-registry { domain-id: domain-id }
            {
                owner: tx-sender,
                domain-name: domain-name,
                category: category,
                purchase-price: purchase-price,
                annual-cost: ANNUAL_DOMAIN_COST,
                purchase-date: stacks-block-height,
                justification-score: justification-score,
                development-stage: "planning",
                market-trend-alignment: trend-alignment,
                projected-value: projected-value,
                tax-deduction-claimed: false
            }
        )
        
        ;; Update portfolio analysis
        (update-portfolio-analysis tx-sender purchase-price category)
        
        ;; Update global counters
        (var-set next-domain-id (+ domain-id u1))
        (var-set global-domain-count (+ (var-get global-domain-count) u1))
        
        (ok {
            domain-id: domain-id,
            justification-score: justification-score,
            investment-grade: (if (> justification-score u200) "Excellent" 
                              (if (> justification-score u150) "Good" "Speculative")),
            tax-benefits: (calculate-tax-benefits ANNUAL_DOMAIN_COST true),
            market-position: "Positioned for future growth opportunities",
            professional-rationale: business-rationale
        })
    )
)

;; Generate comprehensive portfolio analysis
(define-public (analyze-domain-portfolio (owner principal))
    (let (
        (portfolio (unwrap! (map-get? portfolio-analysis { owner: owner }) ERR_UNAUTHORIZED))
        (total-domains (get total-domains portfolio))
        (total-investment (get total-investment portfolio))
        (annual-tax-savings (get tax-optimization-savings portfolio))
        (diversification-rating (get portfolio-diversification-score portfolio))
        (research-status (get market-research-classification portfolio))
    )
        (ok {
            portfolio-size: total-domains,
            total-invested: total-investment,
            average-cost-per-domain: (if (> total-domains u0) (/ total-investment total-domains) u0),
            annual-tax-savings: annual-tax-savings,
            diversification-rating: (if (> diversification-rating u50) "Well diversified" "Needs diversification"),
            market-research-status: research-status,
            professional-development-classification: (get professional-development-status portfolio),
            investment-recommendation: (if (< total-domains u20) "Consider expanding portfolio" "Portfolio at optimal size"),
            tax-strategy: "Maximize business expense deductions through strategic domain research"
        })
    )
)

;; Generate market trend justification
(define-public (justify-market-trends (trend-category (string-ascii 30)) (domain-count uint))
    (let (
        (trend-id (var-get next-trend-id))
        (relevance-score (if (is-eq trend-category "ai") u95
                         (if (is-eq trend-category "crypto") u85
                         (if (is-eq trend-category "sustainability") u90
                         u70))))
        (investment-recommendation (if (> relevance-score u80) "strong-buy" "moderate-buy"))
    )
        ;; Store trend analysis
        (map-set market-trends { trend-id: trend-id }
            {
                trend-name: trend-category,
                relevance-score: relevance-score,
                domain-category: trend-category,
                future-potential: (+ relevance-score u20),
                current-adoption-rate: (/ relevance-score u2),
                investment-recommendation: investment-recommendation
            }
        )
        
        (var-set next-trend-id (+ trend-id u1))
        
        (ok {
            trend-analysis-id: trend-id,
            market-relevance: relevance-score,
            future-growth-potential: "High demand expected in next 2-5 years",
            competitive-advantage: "Early positioning in emerging market sector",
            risk-mitigation: "Diversified approach reduces individual domain risk",
            business-justification: (if (is-eq trend-category "ai") 
                "AI revolution requires strategic digital presence preparation"
                "Market positioning for emerging technology adoption")
        })
    )
)

;; Calculate tax optimization strategy
(define-public (optimize-tax-deductions (owner principal))
    (let (
        (portfolio (unwrap! (map-get? portfolio-analysis { owner: owner }) ERR_UNAUTHORIZED))
        (total-domains (get total-domains portfolio))
        (annual-costs (* total-domains ANNUAL_DOMAIN_COST))
        (base-deductions (/ (* annual-costs BUSINESS_EXPENSE_RATE) u100))
        (research-bonus (if (get market-research-classification portfolio) 
                          (* total-domains RESEARCH_CLASSIFICATION_BONUS) u0))
        (development-bonus (if (get professional-development-status portfolio) u100 u0))
        (total-deductions (+ base-deductions (+ research-bonus development-bonus)))
    )
        (ok {
            annual-domain-costs: annual-costs,
            base-tax-deductions: base-deductions,
            research-development-bonus: research-bonus,
            professional-development-bonus: development-bonus,
            total-annual-savings: total-deductions,
            tax-strategy-classification: (if (get market-research-classification portfolio) 
                "Market Research & Development" "Business Asset Investment"),
            compliance-notes: "Maintain detailed records of business purpose and development activities",
            optimization-recommendation: "Consider upgrading to professional development status for additional benefits"
        })
    )
)

;; Generate excuse template for domain purchases
(define-public (generate-purchase-excuse (category (string-ascii 30)) (urgency-level uint))
    (let (
        (template-id (var-get next-template-id))
        (excuse-text (if (is-eq category "competitive")
            "Competitors are actively acquiring similar domains, immediate action required for market positioning"
            (if (is-eq category "brand-protection")
                "Brand protection requires comprehensive domain portfolio to prevent cybersquatting and protect intellectual property"
                (if (is-eq category "future-development")
                    "Strategic acquisition for future development projects, part of comprehensive digital expansion strategy"
                    "Market research indicates significant growth potential, acquisition represents prudent business investment"
                )
            )
        ))
        (credibility-score (+ u70 (* urgency-level u5))) ;; Higher urgency = higher credibility
    )
        ;; Store the excuse template
        (map-set justification-templates { template-id: template-id }
            {
                justification-text: excuse-text,
                category: category,
                credibility-score: credibility-score,
                usage-count: u1,
                success-rate: u75,
                tax-compliance: true
            }
        )
        
        (var-set next-template-id (+ template-id u1))
        
        (ok {
            template-id: template-id,
            excuse-text: excuse-text,
            credibility-rating: credibility-score,
            usage-recommendation: "Best used with supporting market research documentation",
            tax-compliance: "Fully compliant with business expense regulations",
            effectiveness-note: "Most effective when part of documented business strategy"
        })
    )
)

;; Read-only functions

;; Get domain registration details
(define-read-only (get-domain-info (domain-id uint))
    (map-get? domain-registry { domain-id: domain-id })
)

;; Get portfolio analysis
(define-read-only (get-portfolio-analysis (owner principal))
    (map-get? portfolio-analysis { owner: owner })
)

;; Get market trend information
(define-read-only (get-market-trend (trend-id uint))
    (map-get? market-trends { trend-id: trend-id })
)

;; Get justification template
(define-read-only (get-justification-template (template-id uint))
    (map-get? justification-templates { template-id: template-id })
)

;; Get global statistics
(define-read-only (get-global-domain-stats)
    (ok {
        total-domains-registered: (var-get global-domain-count),
        next-domain-id: (var-get next-domain-id),
        market-research-mode: (var-get market-research-mode),
        tax-optimization-enabled: (var-get tax-optimization-enabled),
        average-justification-strength: u150
    })
)


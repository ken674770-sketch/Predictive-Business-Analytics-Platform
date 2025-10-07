;; Supply Chain Optimization Contract
;; ML models predicting disruptions and optimizing logistics in real-time

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-SUPPLIER (err u101))
(define-constant ERR-INVALID-INVENTORY (err u102))
(define-constant ERR-INVALID-RISK-SCORE (err u103))
(define-constant ERR-DATA-NOT-FOUND (err u104))
(define-constant ERR-DISRUPTION-THRESHOLD-EXCEEDED (err u105))
(define-constant ERR-OPTIMIZATION-FAILED (err u106))

;; System constants
(define-constant MAX-SUPPLIER-ID-LENGTH u64)
(define-constant MAX-PRODUCT-CATEGORY-LENGTH u32)
(define-constant MAX-REGION-LENGTH u32)
(define-constant HIGH-RISK-THRESHOLD u75)
(define-constant DISRUPTION-ALERT-THRESHOLD u80)
(define-constant MIN-QUALITY-SCORE u0)
(define-constant MAX-QUALITY-SCORE u100)
(define-constant OPTIMIZATION-SUCCESS-THRESHOLD u70)

;; Contract owner and system state
(define-data-var contract-owner principal tx-sender)
(define-data-var total-suppliers uint u0)
(define-data-var total-disruptions-predicted uint u0)
(define-data-var total-optimizations-performed uint u0)
(define-data-var system-active bool true)
(define-data-var prediction-accuracy uint u0)

;; Supply chain data storage
(define-map supply-data
  { supplier-id: (string-ascii 64), timestamp: uint }
  {
    product-category: (string-ascii 32),
    inventory-level: uint,
    lead-time: uint,
    quality-score: uint,
    cost-per-unit: uint,
    reliability-score: uint,
    geographic-region: (string-ascii 32),
    last-updated: uint
  }
)

;; Supplier risk assessment
(define-map supplier-risk
  { supplier-id: (string-ascii 64) }
  {
    overall-risk-score: uint,
    financial-stability: uint,
    delivery-performance: uint,
    quality-consistency: uint,
    geographic-risk: uint,
    diversification-level: uint,
    risk-trend: int,
    last-assessment: uint
  }
)

;; Disruption predictions
(define-map disruption-predictions
  { supplier-id: (string-ascii 64), prediction-id: uint }
  {
    disruption-type: (string-ascii 32),
    probability: uint,
    confidence-level: uint,
    predicted-impact: uint,
    mitigation-cost: uint,
    timeline-days: uint,
    alert-level: uint,
    created-at: uint
  }
)

;; Logistics optimization data
(define-map logistics-optimization
  { route-id: (string-ascii 64) }
  {
    origin-region: (string-ascii 32),
    destination-region: (string-ascii 32),
    transport-mode: (string-ascii 16),
    estimated-cost: uint,
    estimated-time: uint,
    capacity-utilization: uint,
    fuel-efficiency: uint,
    optimization-score: uint,
    last-optimized: uint
  }
)

;; Inventory management
(define-map inventory-status
  { product-id: (string-ascii 64) }
  {
    current-level: uint,
    optimal-level: uint,
    reorder-point: uint,
    safety-stock: uint,
    demand-forecast: uint,
    turnover-rate: uint,
    holding-cost: uint,
    stockout-risk: uint,
    last-updated: uint
  }
)

;; Performance metrics tracking
(define-map performance-metrics
  { metric-type: (string-ascii 32), period: uint }
  {
    total-cost-savings: uint,
    efficiency-improvement: uint,
    disruption-prevention: uint,
    accuracy-percentage: uint,
    optimization-count: uint,
    customer-satisfaction: uint,
    sustainability-score: uint
  }
)

;; Authorization check
(define-private (is-authorized (caller principal))
  (is-eq caller (var-get contract-owner))
)

;; Input validation functions
(define-private (validate-supplier-id (supplier-id (string-ascii 64)))
  (and 
    (> (len supplier-id) u0)
    (<= (len supplier-id) MAX-SUPPLIER-ID-LENGTH)
  )
)

(define-private (validate-quality-score (score uint))
  (and (>= score MIN-QUALITY-SCORE) (<= score MAX-QUALITY-SCORE))
)

(define-private (validate-risk-score (score uint))
  (and (>= score u0) (<= score u100))
)

(define-private (validate-region (region (string-ascii 32)))
  (and 
    (> (len region) u0)
    (<= (len region) MAX-REGION-LENGTH)
  )
)

;; Risk calculation algorithms
(define-private (calculate-overall-risk 
    (financial uint) 
    (delivery uint) 
    (quality uint) 
    (geographic uint)
  )
  (let 
    (
      (weighted-score (+ 
        (* financial u3)
        (* delivery u3) 
        (* quality u2)
        (* geographic u2)
      ))
    )
    (/ weighted-score u10)
  )
)

;; Disruption prediction algorithm
(define-private (predict-disruption-probability 
    (risk-score uint)
    (historical-performance uint)
    (external-factors uint)
  )
  (let 
    (
      (base-probability (/ (* risk-score u100) u100))
      (performance-adjustment (if (> historical-performance u80) (- u10) u10))
      (external-adjustment (/ external-factors u10))
      (final-probability (+ base-probability performance-adjustment external-adjustment))
    )
    (if (> final-probability u100) u100 final-probability)
  )
)

;; Optimization scoring
(define-private (calculate-optimization-score 
    (cost-reduction uint)
    (time-improvement uint)
    (efficiency-gain uint)
  )
  (let 
    (
      (weighted-score (+ 
        (* cost-reduction u4)
        (* time-improvement u3)
        (* efficiency-gain u3)
      ))
    )
    (/ weighted-score u10)
  )
)

;; Generate prediction ID
(define-private (generate-prediction-id (supplier-id (string-ascii 64)))
  (+ (var-get total-disruptions-predicted) u1)
)

;; PUBLIC FUNCTIONS

;; Submit supply chain data
(define-public (submit-supply-data
    (supplier-id (string-ascii 64))
    (product-category (string-ascii 32))
    (inventory-level uint)
    (lead-time uint)
    (quality-score uint)
    (cost-per-unit uint)
    (reliability-score uint)
    (geographic-region (string-ascii 32))
  )
  (begin
    ;; Validate inputs
    (asserts! (var-get system-active) (err u999))
    (asserts! (validate-supplier-id supplier-id) ERR-INVALID-SUPPLIER)
    (asserts! (validate-quality-score quality-score) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-quality-score reliability-score) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-region geographic-region) ERR-INVALID-SUPPLIER)
    (asserts! (> inventory-level u0) ERR-INVALID-INVENTORY)
    (asserts! (> lead-time u0) ERR-INVALID-INVENTORY)
    
    (let 
      (
        (timestamp stacks-block-height)
      )
      
      ;; Store supply chain data
      (map-set supply-data
        { supplier-id: supplier-id, timestamp: timestamp }
        {
          product-category: product-category,
          inventory-level: inventory-level,
          lead-time: lead-time,
          quality-score: quality-score,
          cost-per-unit: cost-per-unit,
          reliability-score: reliability-score,
          geographic-region: geographic-region,
          last-updated: timestamp
        }
      )
      
      ;; Update supplier count if new supplier
      (if (is-none (map-get? supplier-risk { supplier-id: supplier-id }))
        (var-set total-suppliers (+ (var-get total-suppliers) u1))
        true
      )
      
      (ok { 
        submitted: true, 
        supplier-id: supplier-id, 
        timestamp: timestamp,
        next-assessment: "pending"
      })
    )
  )
)

;; Assess supplier risk
(define-public (assess-supplier-risk
    (supplier-id (string-ascii 64))
    (financial-stability uint)
    (delivery-performance uint)
    (quality-consistency uint)
    (geographic-risk uint)
    (diversification-level uint)
  )
  (begin
    (asserts! (var-get system-active) (err u999))
    (asserts! (validate-supplier-id supplier-id) ERR-INVALID-SUPPLIER)
    (asserts! (validate-risk-score financial-stability) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-risk-score delivery-performance) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-risk-score quality-consistency) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-risk-score geographic-risk) ERR-INVALID-RISK-SCORE)
    (asserts! (validate-risk-score diversification-level) ERR-INVALID-RISK-SCORE)
    
    (let 
      (
        (overall-risk (calculate-overall-risk 
          financial-stability 
          delivery-performance 
          quality-consistency 
          geographic-risk
        ))
        (existing-data (map-get? supplier-risk { supplier-id: supplier-id }))
        (previous-risk (match existing-data
          data (get overall-risk-score data)
          u0
        ))
        (risk-trend (if (> overall-risk previous-risk) 1 
                      (if (< overall-risk previous-risk) -1 0)))
      )
      
      ;; Store risk assessment
      (map-set supplier-risk
        { supplier-id: supplier-id }
        {
          overall-risk-score: overall-risk,
          financial-stability: financial-stability,
          delivery-performance: delivery-performance,
          quality-consistency: quality-consistency,
          geographic-risk: geographic-risk,
          diversification-level: diversification-level,
          risk-trend: risk-trend,
          last-assessment: stacks-block-height
        }
      )
      
      (ok {
        assessed: true,
        overall-risk-score: overall-risk,
        risk-level: (if (>= overall-risk HIGH-RISK-THRESHOLD) "high" "moderate"),
        risk-trend: risk-trend
      })
    )
  )
)

;; Predict disruptions
(define-public (predict-disruptions
    (supplier-id (string-ascii 64))
    (disruption-type (string-ascii 32))
    (external-factors uint)
    (timeline-days uint)
  )
  (begin
    (asserts! (var-get system-active) (err u999))
    (asserts! (validate-supplier-id supplier-id) ERR-INVALID-SUPPLIER)
    (asserts! (<= external-factors u100) ERR-INVALID-RISK-SCORE)
    (asserts! (> timeline-days u0) ERR-INVALID-INVENTORY)
    
    (let 
      (
        (risk-data (unwrap! (map-get? supplier-risk { supplier-id: supplier-id }) ERR-DATA-NOT-FOUND))
        (prediction-id (generate-prediction-id supplier-id))
        (probability (predict-disruption-probability 
          (get overall-risk-score risk-data)
          (get delivery-performance risk-data)
          external-factors
        ))
        (confidence-level (if (>= (get overall-risk-score risk-data) u80) u95 u75))
        (predicted-impact (/ (* probability timeline-days) u10))
        (alert-level (if (>= probability DISRUPTION-ALERT-THRESHOLD) u3
                      (if (>= probability u50) u2 u1)))
      )
      
      ;; Store disruption prediction
      (map-set disruption-predictions
        { supplier-id: supplier-id, prediction-id: prediction-id }
        {
          disruption-type: disruption-type,
          probability: probability,
          confidence-level: confidence-level,
          predicted-impact: predicted-impact,
          mitigation-cost: (/ (* predicted-impact u150) u100),
          timeline-days: timeline-days,
          alert-level: alert-level,
          created-at: stacks-block-height
        }
      )
      
      (var-set total-disruptions-predicted (+ (var-get total-disruptions-predicted) u1))
      
      (ok {
        predicted: true,
        prediction-id: prediction-id,
        probability: probability,
        alert-level: alert-level,
        recommended-action: (if (>= alert-level u3) "immediate" "monitor")
      })
    )
  )
)

;; Optimize logistics
(define-public (optimize-logistics
    (route-id (string-ascii 64))
    (origin-region (string-ascii 32))
    (destination-region (string-ascii 32))
    (transport-mode (string-ascii 16))
    (current-cost uint)
    (current-time uint)
    (capacity-utilization uint)
  )
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (validate-supplier-id route-id) ERR-INVALID-SUPPLIER)
    (asserts! (validate-region origin-region) ERR-INVALID-SUPPLIER)
    (asserts! (validate-region destination-region) ERR-INVALID-SUPPLIER)
    (asserts! (> current-cost u0) ERR-INVALID-INVENTORY)
    (asserts! (> current-time u0) ERR-INVALID-INVENTORY)
    (asserts! (<= capacity-utilization u100) ERR-INVALID-RISK-SCORE)
    
    (let 
      (
        (cost-optimization (if (> capacity-utilization u80) u15 u5))
        (time-optimization (if (> capacity-utilization u70) u10 u3))
        (optimized-cost (- current-cost (/ (* current-cost cost-optimization) u100)))
        (optimized-time (- current-time (/ (* current-time time-optimization) u100)))
        (fuel-efficiency (+ u60 (/ capacity-utilization u5)))
        (optimization-score (calculate-optimization-score 
          cost-optimization 
          time-optimization 
          (/ capacity-utilization u10)
        ))
      )
      
      ;; Store optimization results
      (map-set logistics-optimization
        { route-id: route-id }
        {
          origin-region: origin-region,
          destination-region: destination-region,
          transport-mode: transport-mode,
          estimated-cost: optimized-cost,
          estimated-time: optimized-time,
          capacity-utilization: capacity-utilization,
          fuel-efficiency: fuel-efficiency,
          optimization-score: optimization-score,
          last-optimized: stacks-block-height
        }
      )
      
      (var-set total-optimizations-performed (+ (var-get total-optimizations-performed) u1))
      
      (ok {
        optimized: true,
        cost-savings: (- current-cost optimized-cost),
        time-savings: (- current-time optimized-time),
        optimization-score: optimization-score,
        efficiency-rating: (if (>= optimization-score OPTIMIZATION-SUCCESS-THRESHOLD) "excellent" "good")
      })
    )
  )
)

;; READ-ONLY FUNCTIONS

;; Get supply chain data
(define-read-only (get-supply-data (supplier-id (string-ascii 64)) (timestamp uint))
  (map-get? supply-data { supplier-id: supplier-id, timestamp: timestamp })
)

;; Get supplier risk assessment
(define-read-only (get-supplier-risk (supplier-id (string-ascii 64)))
  (map-get? supplier-risk { supplier-id: supplier-id })
)

;; Get disruption prediction
(define-read-only (get-disruption-prediction (supplier-id (string-ascii 64)) (prediction-id uint))
  (map-get? disruption-predictions { supplier-id: supplier-id, prediction-id: prediction-id })
)

;; Get logistics optimization
(define-read-only (get-logistics-optimization (route-id (string-ascii 64)))
  (map-get? logistics-optimization { route-id: route-id })
)

;; Get inventory status
(define-read-only (get-inventory-status (product-id (string-ascii 64)))
  (map-get? inventory-status { product-id: product-id })
)

;; Get performance metrics
(define-read-only (get-performance-metrics (metric-type (string-ascii 32)) (period uint))
  (map-get? performance-metrics { metric-type: metric-type, period: period })
)

;; Get system statistics
(define-read-only (get-system-stats)
  {
    total-suppliers: (var-get total-suppliers),
    total-disruptions-predicted: (var-get total-disruptions-predicted),
    total-optimizations-performed: (var-get total-optimizations-performed),
    prediction-accuracy: (var-get prediction-accuracy),
    system-active: (var-get system-active),
    contract-owner: (var-get contract-owner)
  }
)

;; Arcane Wizard Dueling Arena - Mystical Combat Tournament
;; A decentralized wizard dueling system on Stacks blockchain

;; Contract constants
(define-constant ARCH-MAGE tx-sender)
(define-constant SPELL-CASTING-COST u1000000) ;; 1 STX in micro-STX
(define-constant MIN-WIZARDS u2)
(define-constant MAX-WIZARDS u100)
(define-constant COUNCIL-TAX-PORTION u5) ;; 5% council tax

;; Error constants
(define-constant ERR-NOT-ARCH-MAGE (err u100))
(define-constant ERR-ALREADY-DUELING (err u101))
(define-constant ERR-TOWER-OVERCAPACITY (err u102))
(define-constant ERR-INSUFFICIENT-MANA (err u103))
(define-constant ERR-NOT-ENOUGH-WIZARDS (err u104))
(define-constant ERR-DUEL-NOT-COMMENCED (err u105))
(define-constant ERR-MANA-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var tournament-cycle uint u0)
(define-data-var dueling-underway bool false)
(define-data-var mana-reserve uint u0)
(define-data-var wizard-census uint u0)
(define-data-var grand-wizard principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map duel-participants uint (list 100 principal))
(define-map wizard-admission {cycle: uint, caster: principal} bool)
(define-map victory-annals uint {grand-wizard: principal, mana-bounty: uint, participant-count: uint, conclusion-moment: uint})

;; Read-only functions
(define-read-only (get-tournament-state)
  {
    tournament-cycle: (var-get tournament-cycle),
    dueling-underway: (var-get dueling-underway),
    mana-reserve: (var-get mana-reserve),
    wizard-census: (var-get wizard-census),
    casting-cost: SPELL-CASTING-COST,
    max-wizards: MAX-WIZARDS
  }
)

(define-read-only (get-current-duelists)
  (default-to (list) (map-get? duel-participants (var-get tournament-cycle)))
)

(define-read-only (has-wizard-joined (caster principal))
  (default-to false (map-get? wizard-admission {cycle: (var-get tournament-cycle), caster: caster}))
)

(define-read-only (get-victory-annals (cycle uint))
  (map-get? victory-annals cycle)
)

(define-read-only (get-spell-cost)
  SPELL-CASTING-COST
)

;; Private functions
(define-private (admit-wizard-to-tower (caster principal))
  (let ((current-duelists (default-to (list) (map-get? duel-participants (var-get tournament-cycle)))))
    (begin
      (map-set duel-participants (var-get tournament-cycle) (unwrap! (as-max-len? (append current-duelists caster) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (determine-grand-wizard)
  (let (
    (duelists (default-to (list) (map-get? duel-participants (var-get tournament-cycle))))
    (total-wizards (var-get wizard-census))
    (spell-moment (default-to u0 (get-block-info? time (- block-height u1))))
    (mystical-energy block-height)
    (arcane-calculation (+ spell-moment mystical-energy (var-get mana-reserve)))
    (victor-index (mod arcane-calculation total-wizards))
  )
    (unwrap-panic (element-at duelists victor-index))
  )
)

;; Public functions
(define-public (open-dueling-tower)
  (begin
    (asserts! (is-eq tx-sender ARCH-MAGE) ERR-NOT-ARCH-MAGE)
    (asserts! (not (var-get dueling-underway)) ERR-DUEL-NOT-COMMENCED)
    (var-set tournament-cycle (+ (var-get tournament-cycle) u1))
    (var-set dueling-underway true)
    (var-set mana-reserve u0)
    (var-set wizard-census u0)
    (map-set duel-participants (var-get tournament-cycle) (list))
    (ok true)
  )
)

(define-public (enter-dueling-tournament)
  (let (
    (current-cycle (var-get tournament-cycle))
    (current-wizards (var-get wizard-census))
  )
    (asserts! (var-get dueling-underway) ERR-DUEL-NOT-COMMENCED)
    (asserts! (< current-wizards MAX-WIZARDS) ERR-TOWER-OVERCAPACITY)
    (asserts! (not (has-wizard-joined tx-sender)) ERR-ALREADY-DUELING)
    
    ;; Transfer spell casting cost from wizard
    (try! (stx-transfer? SPELL-CASTING-COST tx-sender (as-contract tx-sender)))
    
    ;; Add wizard to tournament
    (try! (admit-wizard-to-tower tx-sender))
    (map-set wizard-admission {cycle: current-cycle, caster: tx-sender} true)
    (var-set wizard-census (+ current-wizards u1))
    (var-set mana-reserve (+ (var-get mana-reserve) SPELL-CASTING-COST))
    
    ;; Check if tournament should conclude
    (if (is-eq (+ current-wizards u1) MAX-WIZARDS)
      (begin
        (try! (proclaim-grand-wizard))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (proclaim-grand-wizard)
  (let (
    (current-wizards (var-get wizard-census))
    (total-mana (var-get mana-reserve))
    (council-tax (/ (* total-mana COUNCIL-TAX-PORTION) u100))
    (victor-bounty (- total-mana council-tax))
    (supreme-wizard (determine-grand-wizard))
  )
    (asserts! (var-get dueling-underway) ERR-DUEL-NOT-COMMENCED)
    (asserts! (>= current-wizards MIN-WIZARDS) ERR-NOT-ENOUGH-WIZARDS)
    
    ;; Proclaim the grand wizard
    (var-set grand-wizard supreme-wizard)
    
    ;; Transfer bounty to grand wizard
    (try! (as-contract (stx-transfer? victor-bounty tx-sender supreme-wizard)))
    
    ;; Transfer council tax to arch-mage
    (try! (as-contract (stx-transfer? council-tax tx-sender ARCH-MAGE)))
    
    ;; Record in victory annals
    (map-set victory-annals (var-get tournament-cycle) {
      grand-wizard: supreme-wizard,
      mana-bounty: victor-bounty,
      participant-count: current-wizards,
      conclusion-moment: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset tournament state
    (var-set dueling-underway false)
    (var-set mana-reserve u0)
    (var-set wizard-census u0)
    
    (ok supreme-wizard)
  )
)

(define-public (archmage-conclude-duel)
  (begin
    (asserts! (is-eq tx-sender ARCH-MAGE) ERR-NOT-ARCH-MAGE)
    (proclaim-grand-wizard)
  )
)

;; Emergency functions
(define-public (seal-tower)
  (begin
    (asserts! (is-eq tx-sender ARCH-MAGE) ERR-NOT-ARCH-MAGE)
    (var-set dueling-underway false)
    (ok true)
  )
)

(define-public (emergency-mana-extraction)
  (let ((tower-vault (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender ARCH-MAGE) ERR-NOT-ARCH-MAGE)
    (asserts! (not (var-get dueling-underway)) ERR-DUEL-NOT-COMMENCED)
    (try! (as-contract (stx-transfer? tower-vault tx-sender ARCH-MAGE)))
    (ok tower-vault)
  )
)

;; Initialize contract
(var-set dueling-underway false)
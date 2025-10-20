;; Dragon's Hoard Treasure Hunt - Legendary Bounty Distribution

;; Constants
(define-constant DRAGON-LORD tx-sender)
(define-constant ERR-UNWORTHY-MORTAL (err u300))
(define-constant ERR-CAVE-SEALED (err u301))
(define-constant ERR-HUNT-UNDERWAY (err u302))
(define-constant ERR-GOLD-SCARCE (err u303))
(define-constant ERR-NO-WARRIORS (err u304))
(define-constant ERR-QUEST-ENDED (err u305))
(define-constant ERR-INVALID-SCROLL (err u306))
(define-constant ERR-NOT-CHAMPION (err u307))
(define-constant ERR-HOARD-PLUNDERED (err u308))

;; Data Variables
(define-data-var cave-open bool false)
(define-data-var tribute-amount uint u1000000)
(define-data-var final-battle-block uint u0)
(define-data-var legendary-champion (optional principal) none)
(define-data-var hoard-claimed bool false)
(define-data-var minimum-warriors uint u5)
(define-data-var max-quests-per-warrior uint u10)
(define-data-var dragon-tribute-rate uint u5)

;; Maps
(define-map warrior-quests principal uint)
(define-map battle-grounds {rank: uint} {warrior: principal})
(define-map warrior-rankings principal uint)

;; Variables
(define-data-var total-warriors uint u0)
(define-data-var total-quests-undertaken uint u0)

;; Private Functions
(define-private (is-dragon-lord)
  (is-eq tx-sender DRAGON-LORD)
)

(define-private (is-cave-accessible)
  (var-get cave-open)
)

(define-private (enlist-warrior (brave-soul principal))
  (let (
    (current-warriors (var-get total-warriors))
    (next-rank (+ current-warriors u1))
  )
    (map-insert battle-grounds {rank: next-rank} {warrior: brave-soul})
    (map-insert warrior-rankings brave-soul next-rank)
    (var-set total-warriors next-rank)
  )
)

(define-private (forge-destiny (ancient-rune uint))
  (let (
    (legendary-formula (+ (var-get total-warriors) ancient-rune block-height))
    (champion-rank (mod legendary-formula (var-get total-warriors)))
  )
    (if (is-eq champion-rank u0)
      u1
      (+ champion-rank u1)
    )
  )
)

(define-private (calculate-dragon-share (treasure-pile uint))
  (/ (* treasure-pile (var-get dragon-tribute-rate)) u100)
)

;; Public Functions
(define-public (summon-quest (battle-duration uint) (tribute-cost uint) (min-warriors uint) (max-quests uint))
  (begin
    (asserts! (is-dragon-lord) ERR-UNWORTHY-MORTAL)
    (asserts! (not (is-cave-accessible)) ERR-HUNT-UNDERWAY)
    (asserts! (> battle-duration u0) ERR-INVALID-SCROLL)
    (asserts! (> tribute-cost u0) ERR-INVALID-SCROLL)
    (asserts! (>= min-warriors u2) ERR-INVALID-SCROLL)
    (asserts! (> max-quests u0) ERR-INVALID-SCROLL)
    (var-set cave-open true)
    (var-set tribute-amount tribute-cost)
    (var-set final-battle-block (+ block-height battle-duration))
    (var-set minimum-warriors min-warriors)
    (var-set max-quests-per-warrior max-quests)
    (var-set hoard-claimed false)
    (var-set total-warriors u0)
    (var-set total-quests-undertaken u0)
    (ok true)
  )
)

(define-public (embark-on-quest (quest-count uint))
  (let (
    (adventurer tx-sender)
    (cost (var-get tribute-amount))
    (total-tribute (* cost quest-count))
    (current-quests (default-to u0 (map-get? warrior-quests adventurer)))
    (new-quest-total (+ current-quests quest-count))
  )
    (asserts! (is-cave-accessible) ERR-CAVE-SEALED)
    (asserts! (<= block-height (var-get final-battle-block)) ERR-QUEST-ENDED)
    (asserts! (>= (stx-get-balance adventurer) total-tribute) ERR-GOLD-SCARCE)
    (asserts! (<= new-quest-total (var-get max-quests-per-warrior)) ERR-INVALID-SCROLL)
    (try! (stx-transfer? total-tribute adventurer (as-contract tx-sender)))
    (map-set warrior-quests adventurer new-quest-total)
    (match (map-get? warrior-rankings adventurer)
      ranking true
      (enlist-warrior adventurer)
    )
    (var-set total-quests-undertaken (+ (var-get total-quests-undertaken) quest-count))
    (ok new-quest-total)
  )
)

(define-public (crown-champion)
  (begin
    (asserts! (is-dragon-lord) ERR-UNWORTHY-MORTAL)
    (asserts! (is-cave-accessible) ERR-CAVE-SEALED)
    (asserts! (>= block-height (var-get final-battle-block)) ERR-CAVE-SEALED)
    (let (
      (warrior-count (var-get total-warriors))
      (destiny-seed block-height)
    )
      (asserts! (>= warrior-count (var-get minimum-warriors)) ERR-NO-WARRIORS)
      (let (
        (victor-rank (forge-destiny destiny-seed))
        (champion-record (unwrap! (map-get? battle-grounds {rank: victor-rank}) ERR-NO-WARRIORS))
      )
        (var-set legendary-champion (some (get warrior champion-record)))
        (var-set cave-open false)
        (ok (get warrior champion-record))
      )
    )
  )
)

(define-public (claim-legendary-hoard)
  (let (
    (claimer tx-sender)
    (champion (unwrap! (var-get legendary-champion) ERR-NO-WARRIORS))
  )
    (asserts! (is-eq claimer champion) ERR-NOT-CHAMPION)
    (asserts! (not (var-get hoard-claimed)) ERR-HOARD-PLUNDERED)
    (let (
      (total-hoard (var-get total-quests-undertaken))
      (dragon-share (calculate-dragon-share total-hoard))
      (champion-bounty (- total-hoard dragon-share))
    )
      (try! (as-contract (stx-transfer? champion-bounty tx-sender champion)))
      (var-set hoard-claimed true)
      (ok champion-bounty)
    )
  )
)

(define-read-only (get-tribute-cost)
  (ok (var-get tribute-amount))
)

(define-read-only (get-quest-status)
  (ok {
    open: (var-get cave-open),
    final-battle-block: (var-get final-battle-block),
    current-block: block-height,
    total-quests: (var-get total-quests-undertaken),
    warrior-count: (var-get total-warriors),
    minimum-warriors: (var-get minimum-warriors),
    max-quests-per-warrior: (var-get max-quests-per-warrior)
  })
)

(define-read-only (get-warrior-quests (brave-soul principal))
  (ok (default-to u0 (map-get? warrior-quests brave-soul)))
)

(define-read-only (get-legendary-champion)
  (ok (var-get legendary-champion))
)

(define-read-only (get-hoard-status)
  (ok {
    plundered: (var-get hoard-claimed),
    total-hoard: (var-get total-quests-undertaken)
  })
)

(define-public (collect-dragon-tribute)
  (begin
    (asserts! (is-dragon-lord) ERR-UNWORTHY-MORTAL)
    (asserts! (not (is-cave-accessible)) ERR-CAVE-SEALED)
    (asserts! (var-get hoard-claimed) ERR-HOARD-PLUNDERED)
    (let (
      (total-treasure (var-get total-quests-undertaken))
      (tribute-share (calculate-dragon-share total-treasure))
    )
      (try! (as-contract (stx-transfer? tribute-share tx-sender DRAGON-LORD)))
      (ok tribute-share)
    )
  )
)

(define-public (seal-cave)
  (begin
    (asserts! (is-dragon-lord) ERR-UNWORTHY-MORTAL)
    (asserts! (is-cave-accessible) ERR-CAVE-SEALED)
    (asserts! (< (var-get total-warriors) (var-get minimum-warriors)) ERR-INVALID-SCROLL)
    (var-set cave-open false)
    (ok true)
  )
)

(define-public (reclaim-warrior-tribute)
  (let (
    (warrior tx-sender)
    (quest-count (default-to u0 (map-get? warrior-quests warrior)))
    (refund-gold (* quest-count (var-get tribute-amount)))
  )
    (asserts! (not (is-cave-accessible)) ERR-HUNT-UNDERWAY)
    (asserts! (> quest-count u0) ERR-INVALID-SCROLL)
    (try! (as-contract (stx-transfer? refund-gold tx-sender warrior)))
    (map-delete warrior-quests warrior)
    (map-delete warrior-rankings warrior)
    (var-set total-quests-undertaken (- (var-get total-quests-undertaken) quest-count))
    (ok refund-gold)
  )
)
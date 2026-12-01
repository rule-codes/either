# either

Use this package when a value is one of exactly two alternatives and neither side means failure, so `Swift.Result` would be the wrong choice. Its arms can be noncopyable or nonescapable. Start from `Either<Left, Right>`. To eliminate an impossible arm, use `Either<Never, Right>` or `Either<Left, Never>`. If the alternatives need domain names, or there are more than two, declare your own enum and give it an eliminator with the swift-coproduct package.

## Laws

- Single-arm `map` and `flatMap` call their transform only when that arm is active. Otherwise they return the other arm's payload unchanged. `fold` calls only the handler for the active arm.
- The unlabeled `map` (used when `Left == Right`) keeps the arm. The unlabeled `flatMap` lets the transform choose the arm.
- `swapped()` is an involution: `x.swapped().swapped() == x`.
- Equality checks the arm first: `.left(x)` never equals `.right(x)`, even when the payloads are equal.
- Ordering puts every `.left` before every `.right`, whatever the payloads. Within one arm, values order by payload.
- Hashing mixes in the arm before the payload, so `.left(x)` and `.right(x)` hash differently.
- `Codable` uses Swift's synthesized enum coding, with keys `left` and `right`. It is unavailable under Embedded Swift.

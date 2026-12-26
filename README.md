# either

Use this package when a value is one of exactly two alternatives and neither side means failure, so Swift.Result would be the wrong choice.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/either", branch: "main")`
- `.product(name: "Either", package: "either")`
- `.product(name: "Either Test Support", package: "either")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

## Products

- `Either` (library)
- `Either Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Either

- `Either` (enum)

### Either_Test_Support

- `Either.Laws` (enum)

## Laws

- `Either.Laws.equality(_:)`
- `Either.Laws.flatMap(_:_:)`
- `Either.Laws.flatMap(_:left:)`
- `Either.Laws.flatMap(_:right:)`
- `Either.Laws.fold(_:)`
- `Either.Laws.hashing(_:)`
- `Either.Laws.involution(_:)`
- `Either.Laws.map(_:_:)`
- `Either.Laws.map(_:left:)`
- `Either.Laws.map(_:right:)`
- `Either.Laws.ordering(_:_:)`
- `Either.Laws.ordering(left:_:)`
- `Either.Laws.ordering(right:_:)`

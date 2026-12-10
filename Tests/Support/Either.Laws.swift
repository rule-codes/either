public import Either

extension Either where Left: ~Copyable & ~Escapable, Right: ~Copyable & ~Escapable {

    public enum Laws {}
}

extension Either.Laws where Left: Equatable, Right: Equatable {

    @inlinable
    public static func involution(_ either: Either) -> Bool {
        either.swapped().swapped() == either
    }

    @inlinable
    public static func fold(_ either: Either) -> Bool {
        var lefts: [Left] = []
        var rights: [Right] = []
        either.fold(
            left: { lefts.append($0) },
            right: { rights.append($0) }
        )
        switch either {
        case .left(let left): return lefts == [left] && rights.isEmpty
        case .right(let right): return lefts.isEmpty && rights == [right]
        }
    }

    @inlinable
    public static func map<NewRight: Equatable>(
        _ either: Either,
        right transform: (Right) -> NewRight
    ) -> Bool {
        var calls = 0
        let mapped = either.map(right: { (right: Right) -> NewRight in
            calls += 1
            return transform(right)
        })
        switch either {
        case .left(let left): return calls == 0 && mapped == .left(left)
        case .right(let right): return calls == 1 && mapped == .right(transform(right))
        }
    }

    @inlinable
    public static func map<NewLeft: Equatable>(
        _ either: Either,
        left transform: (Left) -> NewLeft
    ) -> Bool {
        var calls = 0
        let mapped = either.map(left: { (left: Left) -> NewLeft in
            calls += 1
            return transform(left)
        })
        switch either {
        case .left(let left): return calls == 1 && mapped == .left(transform(left))
        case .right(let right): return calls == 0 && mapped == .right(right)
        }
    }

    @inlinable
    public static func flatMap<NewRight: Equatable>(
        _ either: Either,
        right transform: (Right) -> Either<Left, NewRight>
    ) -> Bool {
        var calls = 0
        let mapped = either.flatMap(right: { (right: Right) -> Either<Left, NewRight> in
            calls += 1
            return transform(right)
        })
        switch either {
        case .left(let left): return calls == 0 && mapped == .left(left)
        case .right(let right): return calls == 1 && mapped == transform(right)
        }
    }

    @inlinable
    public static func flatMap<NewLeft: Equatable>(
        _ either: Either,
        left transform: (Left) -> Either<NewLeft, Right>
    ) -> Bool {
        var calls = 0
        let mapped = either.flatMap(left: { (left: Left) -> Either<NewLeft, Right> in
            calls += 1
            return transform(left)
        })
        switch either {
        case .left(let left): return calls == 1 && mapped == transform(left)
        case .right(let right): return calls == 0 && mapped == .right(right)
        }
    }
}

extension Either.Laws where Left == Right, Left: Equatable {

    @inlinable
    public static func map<NewBoth: Equatable>(
        _ either: Either,
        _ transform: (Left) -> NewBoth
    ) -> Bool {
        switch either {
        case .left(let value): either.map(transform) == .left(transform(value))
        case .right(let value): either.map(transform) == .right(transform(value))
        }
    }

    @inlinable
    public static func flatMap<NewBoth: Equatable>(
        _ either: Either,
        _ transform: (Left) -> Either<NewBoth, NewBoth>
    ) -> Bool {
        switch either {
        case .left(let value), .right(let value): either.flatMap(transform) == transform(value)
        }
    }

    @inlinable
    public static func equality(_ value: Left) -> Bool {
        Either.left(value) != Either.right(value)
    }
}

extension Either.Laws where Left == Right, Left: Hashable {

    @inlinable
    public static func hashing(_ value: Left) -> Bool {
        Either.left(value).hashValue != Either.right(value).hashValue
    }
}

extension Either.Laws where Left: Comparable, Right: Comparable {

    @inlinable
    public static func ordering(_ left: Left, _ right: Right) -> Bool {
        Either.left(left) < Either.right(right) && !(Either.right(right) < Either.left(left))
    }

    @inlinable
    public static func ordering(left first: Left, _ second: Left) -> Bool {
        (Either.left(first) < Either.left(second)) == (first < second)
    }

    @inlinable
    public static func ordering(right first: Right, _ second: Right) -> Bool {
        (Either.right(first) < Either.right(second)) == (first < second)
    }
}

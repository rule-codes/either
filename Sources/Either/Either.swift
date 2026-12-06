@frozen
public enum Either<Left: ~Copyable & ~Escapable, Right: ~Copyable & ~Escapable>: ~Copyable, ~Escapable {

    case left(Left)

    case right(Right)
}

extension Either: Swift.Copyable where Left: Swift.Copyable & ~Escapable, Right: Swift.Copyable & ~Escapable {}

extension Either: Swift.Escapable where Left: Swift.Escapable & ~Copyable, Right: Swift.Escapable & ~Copyable {}

extension Either: Swift.Sendable
where
    Left: Swift.Sendable & ~Copyable & ~Escapable,
    Right: Swift.Sendable & ~Copyable & ~Escapable
{}

#if !hasFeature(Embedded)
    extension Either: Swift.Codable where Left: Swift.Codable, Right: Swift.Codable {}
#endif

extension Either: Swift.BitwiseCopyable where Left: Swift.BitwiseCopyable, Right: Swift.BitwiseCopyable {}

extension Either: Swift.Error where Left: Swift.Error, Right: Swift.Error {}

extension Either: Swift.Comparable
where
    Left: Swift.Comparable & ~Copyable,
    Right: Swift.Comparable & ~Copyable
{

    @inlinable
    public static func < (lhs: borrowing Either, rhs: borrowing Either) -> Bool {
        switch lhs {
        case .left(let lLeft):
            switch rhs {
            case .left(let rLeft):
                return lLeft < rLeft

            case .right:
                return true
            }

        case .right(let lRight):
            switch rhs {
            case .left:
                return false

            case .right(let rRight):
                return lRight < rRight
            }
        }
    }
}

extension Either: Swift.Equatable
where
    Left: Swift.Equatable & ~Copyable,
    Right: Swift.Equatable & ~Copyable
{

    @inlinable
    public static func == (lhs: borrowing Either, rhs: borrowing Either) -> Bool {
        switch lhs {
        case .left(let lLeft):
            switch rhs {
            case .left(let rLeft):
                return lLeft == rLeft

            case .right:
                return false
            }

        case .right(let lRight):
            switch rhs {
            case .left:
                return false

            case .right(let rRight):
                return lRight == rRight
            }
        }
    }
}

extension Either: Swift.Hashable
where
    Left: Swift.Hashable & ~Copyable,
    Right: Swift.Hashable & ~Copyable
{

    @inlinable
    public borrowing func hash(into hasher: inout Hasher) {
        switch self {
        case .left(let left):
            hasher.combine(0 as UInt8)
            left.hash(into: &hasher)

        case .right(let right):
            hasher.combine(1 as UInt8)
            right.hash(into: &hasher)
        }
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public static func fold<Result: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        left leftHandler: (consuming Left) throws(E) -> Result,
        right rightHandler: (consuming Right) throws(E) -> Result
    ) throws(E) -> Result {
        switch consume either {
        case .left(let left):
            try leftHandler(consume left)

        case .right(let right):
            try rightHandler(consume right)
        }
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public consuming func fold<Result: ~Copyable, E: Swift.Error>(
        left leftHandler: (consuming Left) throws(E) -> Result,
        right rightHandler: (consuming Right) throws(E) -> Result
    ) throws(E) -> Result {
        try Self.fold(self, left: leftHandler, right: rightHandler)
    }
}

extension Either where Left: ~Copyable & ~Escapable, Right: ~Copyable & ~Escapable {

    @inlinable
    @_lifetime(copy either)
    public static func swapped(_ either: consuming Either) -> Either<Right, Left> {
        switch consume either {
        case .left(let left):
            .right(consume left)

        case .right(let right):
            .left(consume right)
        }
    }
}

extension Either where Left: ~Copyable & ~Escapable, Right: ~Copyable & ~Escapable {

    @inlinable
    @_lifetime(copy self)
    public consuming func swapped() -> Either<Right, Left> {
        Self.swapped(self)
    }
}

extension Either {

    @inlinable
    public var left: Left? {
        switch self {
        case .left(let left): left
        case .right: nil
        }
    }

    @inlinable
    public var right: Right? {
        switch self {
        case .left: nil
        case .right(let right): right
        }
    }
}

extension Either where Left: Copyable & ~Escapable {

    @inlinable
    public var left: Left? {
        @_lifetime(borrow self)
        get {
            switch self {
            case .left(let left): return left
            case .right: return nil
            }
        }
    }
}

extension Either where Right: Copyable & ~Escapable {

    @inlinable
    public var right: Right? {
        @_lifetime(borrow self)
        get {
            switch self {
            case .left: return nil
            case .right(let right): return right
            }
        }
    }
}

extension Either where Left: ~Copyable & ~Escapable, Right: ~Copyable {

    @inlinable
    @_lifetime(copy either)
    public static func map<NewRight: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        right transform: (consuming Right) throws(E) -> NewRight
    ) throws(E) -> Either<Left, NewRight> {
        switch consume either {
        case .left(let left):
            .left(consume left)

        case .right(let right):
            try .right(transform(consume right))
        }
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable & ~Escapable {

    @inlinable
    @_lifetime(copy either)
    public static func map<NewLeft: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        left transform: (consuming Left) throws(E) -> NewLeft
    ) throws(E) -> Either<NewLeft, Right> {
        switch consume either {
        case .left(let left):
            try .left(transform(consume left))

        case .right(let right):
            .right(consume right)
        }
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public static func map<
        NewLeft: ~Copyable,
        NewRight: ~Copyable,
        E: Swift.Error
    >(
        _ either: consuming Either,
        left leftTransform: (consuming Left) throws(E) -> NewLeft,
        right rightTransform: (consuming Right) throws(E) -> NewRight
    ) throws(E) -> Either<NewLeft, NewRight> {
        switch consume either {
        case .left(let left):
            try .left(leftTransform(consume left))

        case .right(let right):
            try .right(rightTransform(consume right))
        }
    }
}

extension Either where Left == Right, Left: ~Copyable {

    @inlinable
    public static func map<NewBoth: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        _ transform: (consuming Left) throws(E) -> NewBoth
    ) throws(E) -> Either<NewBoth, NewBoth> {
        switch consume either {
        case .left(let value):
            try .left(transform(consume value))

        case .right(let value):
            try .right(transform(consume value))
        }
    }
}

extension Either where Left: ~Copyable & ~Escapable, Right: ~Copyable {

    @inlinable
    @_lifetime(copy self)
    public consuming func map<NewRight: ~Copyable, E: Swift.Error>(
        right transform: (consuming Right) throws(E) -> NewRight
    ) throws(E) -> Either<Left, NewRight> {
        try Self.map(self, right: transform)
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable & ~Escapable {

    @inlinable
    @_lifetime(copy self)
    public consuming func map<NewLeft: ~Copyable, E: Swift.Error>(
        left transform: (consuming Left) throws(E) -> NewLeft
    ) throws(E) -> Either<NewLeft, Right> {
        try Self.map(self, left: transform)
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public consuming func map<
        NewLeft: ~Copyable,
        NewRight: ~Copyable,
        E: Swift.Error
    >(
        left leftTransform: (consuming Left) throws(E) -> NewLeft,
        right rightTransform: (consuming Right) throws(E) -> NewRight
    ) throws(E) -> Either<NewLeft, NewRight> {
        try Self.map(self, left: leftTransform, right: rightTransform)
    }
}

extension Either where Left == Right, Left: ~Copyable {

    @inlinable
    public consuming func map<NewBoth: ~Copyable, E: Swift.Error>(
        _ transform: (consuming Left) throws(E) -> NewBoth
    ) throws(E) -> Either<NewBoth, NewBoth> {
        try Self.map(self, transform)
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public static func flatMap<NewRight: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        right transform: (consuming Right) throws(E) -> Either<Left, NewRight>
    ) throws(E) -> Either<Left, NewRight> {
        switch consume either {
        case .left(let left):
            .left(consume left)

        case .right(let right):
            try transform(consume right)
        }
    }

    @inlinable
    public static func flatMap<NewLeft: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        left transform: (consuming Left) throws(E) -> Either<NewLeft, Right>
    ) throws(E) -> Either<NewLeft, Right> {
        switch consume either {
        case .left(let left):
            try transform(consume left)

        case .right(let right):
            .right(consume right)
        }
    }
}

extension Either where Left == Right, Left: ~Copyable {

    @inlinable
    public static func flatMap<NewBoth: ~Copyable, E: Swift.Error>(
        _ either: consuming Either,
        _ transform: (consuming Left) throws(E) -> Either<NewBoth, NewBoth>
    ) throws(E) -> Either<NewBoth, NewBoth> {
        switch consume either {
        case .left(let value):
            try transform(consume value)

        case .right(let value):
            try transform(consume value)
        }
    }
}

extension Either where Left: ~Copyable, Right: ~Copyable {

    @inlinable
    public consuming func flatMap<NewRight: ~Copyable, E: Swift.Error>(
        right transform: (consuming Right) throws(E) -> Either<Left, NewRight>
    ) throws(E) -> Either<Left, NewRight> {
        try Self.flatMap(self, right: transform)
    }

    @inlinable
    public consuming func flatMap<NewLeft: ~Copyable, E: Swift.Error>(
        left transform: (consuming Left) throws(E) -> Either<NewLeft, Right>
    ) throws(E) -> Either<NewLeft, Right> {
        try Self.flatMap(self, left: transform)
    }
}

extension Either where Left == Right, Left: ~Copyable {

    @inlinable
    public consuming func flatMap<NewBoth: ~Copyable, E: Swift.Error>(
        _ transform: (consuming Left) throws(E) -> Either<NewBoth, NewBoth>
    ) throws(E) -> Either<NewBoth, NewBoth> {
        try Self.flatMap(self, transform)
    }
}

extension Either where Left == Never {

    @inlinable
    public var value: Right {
        switch self {
        case .right(let right): right
        }
    }
}

extension Either where Right == Never {

    @inlinable
    public var value: Left {
        switch self {
        case .left(let left): left
        }
    }
}

@inlinable
@_lifetime(copy either)
public func value<Right: ~Copyable & ~Escapable>(
    of either: consuming Either<Never, Right>
) -> Right {
    switch consume either {
    case .right(let right): right
    }
}

@inlinable
@_lifetime(copy either)
public func value<Left: ~Copyable & ~Escapable>(
    of either: consuming Either<Left, Never>
) -> Left {
    switch consume either {
    case .left(let left): left
    }
}

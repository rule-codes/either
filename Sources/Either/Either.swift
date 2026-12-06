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

extension Either: Swift.BitwiseCopyable where Left: Swift.BitwiseCopyable, Right: Swift.BitwiseCopyable {}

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

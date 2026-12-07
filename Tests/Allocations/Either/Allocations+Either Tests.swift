#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Either
    import Testing

    extension Allocations {
        static let values: [Int] = [1, 2, 3]

        @Test
        func `Either.left`() {
            Self.record("Either.left", expected: 0) {
                let either = Either<Span<Int>, Int>.left(Self.values.span)
                Benchmark.consume(either.left?.count)
            }
        }

        @Test
        func `Either.right`() {
            Self.record("Either.right", expected: 0) {
                let either = Either<Int, Span<Int>>.right(Self.values.span)
                Benchmark.consume(either.right?.count)
            }
        }
    }
#endif

@frozen
public struct Radix {

    public let digits: [Unicode.Scalar]

    public let casing: Casing

    package init(_ digits: [Unicode.Scalar], casing: Casing) {
        self.digits = digits
        self.casing = casing
    }
}

extension Radix: Swift::Sendable {}

extension Radix {

    public init(digits: [Unicode.Scalar], casing: Casing = .sensitive) throws(Self.Error) {
        guard digits.count >= 2 else {
            throw .insufficientDigits(count: digits.count)
        }

        var seen: Set<UInt32> = []
        seen.reserveCapacity(digits.count)
        for glyph in digits {
            let key: UInt32
            switch casing {
            case .sensitive:
                key = glyph.value

            case .insensitive:
                key = Self.folded(glyph).value
            }
            guard seen.insert(key).inserted else {
                throw .duplicateDigit(glyph)
            }
        }

        self.init(digits, casing: casing)
    }

    @usableFromInline
    static func folded(_ glyph: Unicode.Scalar) -> Unicode.Scalar {
        guard glyph.value >= 0x41, glyph.value <= 0x5A else { return glyph }
        return Unicode.Scalar(UInt8(glyph.value + 0x20))
    }
}

extension Radix {

    @inlinable
    public var base: Int { digits.count }

    @inlinable
    public func digit(at position: Ordinal) -> Unicode.Scalar? {
        guard let index = Int(exactly: position), index < digits.count else { return nil }
        return digits[index]
    }

    @inlinable
    public func position(of glyph: Unicode.Scalar) -> Ordinal? {
        let index: Int?
        switch casing {
        case .sensitive:
            index = digits.firstIndex(of: glyph)

        case .insensitive:
            let target = Self.folded(glyph)
            index = digits.firstIndex { Self.folded($0) == target }
        }
        return index.flatMap { Ordinal(exactly: $0) }
    }
}

extension Radix {

    @available(*, deprecated, message: "rewrite: digit(at: Ordinal(UInt(bitPattern: $0)))")
    @inlinable
    public func digit(for value: Int) -> Unicode.Scalar? {
        digit(at: Ordinal(UInt(bitPattern: value)))
    }

    @available(*, deprecated, message: "rewrite: position(of: $0).map(Int.init(bitPattern:))")
    @inlinable
    public func value(of glyph: Unicode.Scalar) -> Int? {
        position(of: glyph).map(Int.init(bitPattern:))
    }
}

extension Radix {

    public static let binary = Radix(
        ["0", "1"],
        casing: .sensitive
    )

    public static let octal = Radix(
        ["0", "1", "2", "3", "4", "5", "6", "7"],
        casing: .sensitive
    )

    public static let decimal = Radix(
        ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
        casing: .sensitive
    )

    public static let hexadecimal = Radix(
        ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"],
        casing: .insensitive
    )
}

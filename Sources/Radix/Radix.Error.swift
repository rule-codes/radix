extension Radix {

    public enum Error: Swift::Error, Equatable, Hashable {

        case insufficientDigits(count: Int)

        case duplicateDigit(Unicode.Scalar)
    }
}

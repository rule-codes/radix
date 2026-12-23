import Radix
import Testing

enum `Radix Tests` {}

extension `Radix Tests` {
    @Suite struct `Radices map validated alphabets to positional digit values` {}
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values` {
    @Suite struct `Standard radices expose their expected bases and alphabets` {}
    @Suite struct `Radix lookup maps values and glyphs in both directions` {}
    @Suite struct `Radix construction validates alphabets and case folding rules` {}
    @Suite struct `Radices preserve nonletter glyphs and satisfy sendability` {}
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values`.`Standard radices expose their expected bases and alphabets` {
    @Test
    func `binary has base two`() {
        #expect(Radix.binary.base == 2)
        #expect(Radix.binary.digits == ["0", "1"])
    }

    @Test
    func `octal has base eight`() {
        #expect(Radix.octal.base == 8)
        #expect(Radix.octal.digit(at: 7) == "7")
    }

    @Test
    func `decimal has base ten`() {
        #expect(Radix.decimal.base == 10)
        #expect(Radix.decimal.digit(at: 9) == "9")
    }

    @Test
    func `binary, octal and decimal are case sensitive`() {
        #expect(Radix.binary.casing == .sensitive)
        #expect(Radix.octal.casing == .sensitive)
        #expect(Radix.decimal.casing == .sensitive)
        #expect(Radix.hexadecimal.casing == .insensitive)
    }

    @Test
    func `hexadecimal has base sixteen with lowercase alphabet`() {
        #expect(Radix.hexadecimal.base == 16)
        #expect(Radix.hexadecimal.digit(at: 10) == "a")
        #expect(Radix.hexadecimal.digit(at: 15) == "f")
    }
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values`.`Radix lookup maps values and glyphs in both directions` {
    @Test
    func `digit at a position returns the glyph`() {
        #expect(Radix.decimal.digit(at: 0) == "0")
        #expect(Radix.hexadecimal.digit(at: 12) == "c")
    }

    @Test
    func `Every position at or above the base has no digit`() {
        #expect(Radix.decimal.digit(at: 10) == nil)
        #expect(Radix.decimal.digit(at: Ordinal(UInt.max)) == nil)
        #expect(Radix.hexadecimal.digit(at: Ordinal(UInt.max)) == nil)
    }

    @Test
    func `digit at an out of range position is nil`() {
        #expect(Radix.binary.digit(at: 2) == nil)
        #expect(Radix.hexadecimal.digit(at: 16) == nil)
    }

    @Test
    func `position of a glyph is its digit value`() {
        #expect(Radix.decimal.position(of: "7") == 7)
        #expect(Radix.hexadecimal.position(of: "a") == 10)
        #expect(Radix.hexadecimal.position(of: "f") == 15)
    }

    @Test
    func `position of an unknown glyph is nil`() {
        #expect(Radix.binary.position(of: "2") == nil)
        #expect(Radix.hexadecimal.position(of: "g") == nil)
    }

    @Test
    func `hexadecimal position lookup is case insensitive`() {
        #expect(Radix.hexadecimal.position(of: "A") == 10)
        #expect(Radix.hexadecimal.position(of: "F") == 15)
        #expect(Radix.hexadecimal.position(of: "a") == Radix.hexadecimal.position(of: "A"))
    }

    @Test
    func `Every position below the base round trips through its digit`() throws(Radix.Error) {
        let custom = try Radix(digits: ["w", "X", "y", "Z"], casing: .insensitive)
        for radix in [Radix.binary, .octal, .decimal, .hexadecimal, custom] {
            for index in 0..<radix.base {
                let position = Ordinal(UInt(index))
                let glyph = radix.digit(at: position)
                #expect(glyph != nil)
                if let glyph {
                    #expect(radix.position(of: glyph) == position)
                }
            }
            #expect(radix.digit(at: Ordinal(UInt(radix.base))) == nil)
        }
    }

    @Test
    func `Radix digit values round trip through their glyphs`() {
        let radix = Radix.hexadecimal
        for glyph in radix.digits {
            let position = radix.position(of: glyph)
            #expect(position != nil)
            if let position {
                #expect(radix.digit(at: position) == glyph)
            }
        }
    }
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values`.`Radix construction validates alphabets and case folding rules` {
    @Test
    func `custom radix maps by alphabet position`() throws(Radix.Error) {
        let base4 = try Radix(digits: ["w", "x", "y", "z"])
        #expect(base4.base == 4)
        #expect(base4.digit(at: 2) == "y")
        #expect(base4.position(of: "z") == 3)
    }

    @Test
    func `case sensitive radix distinguishes letter case`() throws(Radix.Error) {
        let radix = try Radix(digits: ["a", "A"], casing: .sensitive)
        #expect(radix.position(of: "a") == 0)
        #expect(radix.position(of: "A") == 1)
    }

    @Test
    func `case insensitive radix folds letter case`() throws(Radix.Error) {
        let radix = try Radix(digits: ["a", "b", "c"], casing: .insensitive)
        #expect(radix.position(of: "B") == 1)
    }

    @Test
    func `Radix construction rejects alphabets with too few digits`() {
        #expect(throws: Radix.Error.insufficientDigits(count: 1)) {
            _ = try Radix(digits: ["0"])
        }
    }

    @Test
    func `Radix construction rejects duplicate alphabet digits`() {
        #expect(throws: Radix.Error.duplicateDigit("x")) {
            _ = try Radix(digits: ["x", "y", "x"])
        }
    }

    @Test
    func `The duplicate error names the first glyph that repeats an earlier one, as spelled`() {
        #expect(throws: Radix.Error.duplicateDigit("B")) {
            _ = try Radix(digits: ["a", "b", "B", "a"], casing: .insensitive)
        }
        #expect(throws: Radix.Error.duplicateDigit("b")) {
            _ = try Radix(digits: ["x", "B", "b", "x"], casing: .insensitive)
        }
    }

    @Test
    func `case insensitive duplicate is detected across letter case`() {
        #expect(throws: Radix.Error.duplicateDigit("A")) {
            _ = try Radix(digits: ["a", "A"], casing: .insensitive)
        }
    }
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values`.`Radices preserve nonletter glyphs and satisfy sendability` {
    @Test
    func `non letter glyphs are unaffected by case folding`() throws(Radix.Error) {
        let radix = try Radix(digits: ["!", "@", "#"], casing: .insensitive)
        #expect(radix.position(of: "@") == 1)
        #expect(radix.position(of: "?") == nil)
    }

    @Test
    func `case folding covers ASCII letters only`() throws(Radix.Error) {
        let radix = try Radix(digits: ["é", "É", "z"], casing: .insensitive)
        #expect(radix.position(of: "é") == 0)
        #expect(radix.position(of: "É") == 1)
        #expect(radix.position(of: "Z") == 2)
    }

    @Test
    func `case insensitive radix keeps its glyphs as given`() throws(Radix.Error) {
        let radix = try Radix(digits: ["A", "b", "C"], casing: .insensitive)
        #expect(radix.digits == ["A", "b", "C"])
        #expect(radix.digit(at: 0) == "A")
        #expect(radix.digit(at: 2) == "C")
        #expect(radix.position(of: "a") == 0)
        #expect(radix.position(of: "B") == 1)
    }

    @Test
    func `radix is sendable value type`() {
        let copy = Radix.hexadecimal
        #expect(copy.base == 16)
    }
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values` {
    @Suite struct `Every base from two to thirty six has the standard alphabet` {}
}

extension `Radix Tests`.`Radices map validated alphabets to positional digit values`.`Every base from two to thirty six has the standard alphabet` {
    @Test(arguments: 2...36)
    func `takes its largest digit and no digit beyond it`(_ base: Int) throws {
        let radix = try #require(Radix(base: base))
        let glyphs = "0123456789abcdefghijklmnopqrstuvwxyz".utf8.map { Unicode.Scalar($0) }
        #expect(radix.base == base)
        #expect(radix.position(of: glyphs[base - 1]).flatMap(Int.init(exactly:)) == base - 1)
        #expect(base == 36 || radix.position(of: glyphs[base]) == nil)
    }

    @Test
    func `equals the named radices`() {
        #expect(Radix(base: 2) == .binary)
        #expect(Radix(base: 8) == .octal)
        #expect(Radix(base: 10) == .decimal)
        #expect(Radix(base: 16) == .hexadecimal)
    }

    @Test(arguments: [Int.min, -1, 0, 1, 37, Int.max])
    func `does not exist outside two to thirty six`(_ base: Int) {
        #expect(Radix(base: base) == nil)
    }
}

# radix

Use this package when you need to turn single digit values into glyphs and back for a positional numeral system: one of the standard bases (Radix.binary, Radix.octal, Radix.decimal, Radix.hexadecimal) or your own alphabet built with Radix(digits:casing:).

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/radix", branch: "main")`
- `.product(name: "Radix", package: "radix")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Radix` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Radix

- `Radix` (struct)
- `Radix.Casing` (enum)
- `Radix.Error` (enum)

/// The unsigned LEB128 numbers that frame lengths and counts: seven bits a byte, least
/// significant group first, the high bit set on every byte but the last.
public enum ULEB128 {}
extension ULEB128 {
    /// The number of bytes `value` takes: one up to 127, two up to 16,383.
    @inlinable public static func size(_ value: UInt) -> Int {
        let value: UInt = value | 1
        return (UInt.bitWidth - value.leadingZeroBitCount + 6) / 7
    }

    /// The number of bytes a count or a length takes, which is never negative. Transparent, as the
    /// writer’s `append(uleb128:)` of an `Int` is, so that it adds nothing to its caller.
    @_transparent public static func size(_ value: Int) -> Int {
        Self.size(UInt.init(value))
    }
}
extension [UInt8] {
    /// Appends `value` as a ULEB128 number, the bytes ``TransferWriter/append(uleb128:)-(UInt)``
    /// writes, for bytes built in an array rather than in a transport's frame.
    @inlinable public mutating func append(uleb128 value: UInt) {
        var value: UInt = value
        while value >= 0x80 {
            self.append(UInt8.init(truncatingIfNeeded: value) | 0x80)
            value >>= 7
        }
        self.append(UInt8.init(truncatingIfNeeded: value))
    }

    /// Appends a count or a length, which is never negative, as a ULEB128 number.
    @_transparent public mutating func append(uleb128 value: Int) {
        self.append(uleb128: UInt.init(value))
    }
}

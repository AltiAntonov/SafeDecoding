import Testing
import SafeDecoding

@Test
func standardTypesProvideNeutralSafeDecodingDefaults() {
    #expect(String.safeDecodingDefaultValue == "")
    #expect(Array<Int>.safeDecodingDefaultValue == [])
    #expect(Bool.safeDecodingDefaultValue == false)
    #expect(Int.safeDecodingDefaultValue == 0)
    #expect(Int8.safeDecodingDefaultValue == 0)
    #expect(Int16.safeDecodingDefaultValue == 0)
    #expect(Int32.safeDecodingDefaultValue == 0)
    #expect(Int64.safeDecodingDefaultValue == 0)
    #expect(UInt.safeDecodingDefaultValue == 0)
    #expect(UInt8.safeDecodingDefaultValue == 0)
    #expect(UInt16.safeDecodingDefaultValue == 0)
    #expect(UInt32.safeDecodingDefaultValue == 0)
    #expect(UInt64.safeDecodingDefaultValue == 0)
    #expect(Float.safeDecodingDefaultValue == 0)
    #expect(Double.safeDecodingDefaultValue == 0)
}

// Adapted from Prof. 9's PassConqueror 1.1.2
// Available at https://gbatemp.net/threads/pokemon-conquest-password-generator.329260/
// Download at https://web.archive.org/web/20190314144451/https://s4.filetrip.net/p/778/191815-PokemonConquestPasswordGenerator112.zip
// See readme in Acknowledgements/PassConqueror-1.1.2-README

import Foundation

fileprivate let northAmericanPasswordCharacters: [Character] = Array(
  "RJ8XB2cCmkZnDVqExFgGHraK3LwMN1ApW5iPUQzuS4TtvYb6de9fhjsy7"
)

fileprivate let japanesePasswordCharacters: [Character] = Array(
  "カイドタホ０トハミロオ２キセテナフヘマルメリレビエゼボクネガズサウヒノ６ニチ４ダケゴグバデコモヨ７ギ１ゲ９ヲ３ザ５ヤラブゾム８アヂベ"
)

fileprivate let northAmericanScramblePatterns: [Int] = [
  0x012453, 0x302541, 0x352041, 0x342501, 0x542301, 0x132540, 0x512403, 0x142530,
  0x032451, 0x102435, 0x142350, 0x402531, 0x402351, 0x542103, 0x052143, 0x312054,
  0x342015, 0x402315, 0x432150, 0x412530, 0x312405, 0x312540, 0x142503, 0x352041,
  0x432051, 0x352014, 0x152043, 0x412503, 0x102543, 0x302415, 0x032451, 0x012354,
]

fileprivate let japaneseScramblePatterns: [Int] = [
  0x302154, 0x142053, 0x342501, 0x452310, 0x542310, 0x452301, 0x132045, 0x452301,
  0x512403, 0x142305, 0x142503, 0x302415, 0x312504, 0x142503, 0x432105, 0x532041,
  0x352410, 0x012543, 0x012345, 0x042135, 0x542013, 0x302514, 0x142503, 0x052431,
  0x142305, 0x412035, 0x452310, 0x512304, 0x042513, 0x152340, 0x132540, 0x302415,
]

fileprivate let disallowedPokémonGalleryIndices: [Int] = [
  0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x0A, 0x0B, 0x10, 0x15, 0x26, 0x29, 0x40, 0x46, 0x4C,
  0x4D, 0x53, 0x56, 0x5B, 0x5E, 0x63, 0x66, 0x6A, 0x6B, 0x6D, 0x6E, 0x71, 0x73, 0x74, 0x76, 0x77,
  0x79, 0x7A, 0x80, 0x82, 0x83, 0x85, 0x86, 0x88, 0x8A, 0x8C, 0x91, 0x96, 0xA1, 0xAB, 0xAD, 0xAF,
  0xB2, 0xB7, 0xBA, 0xBC, 0xBE, 0xBF, 0xC0, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7,
]

fileprivate func flagRange(given mode: PokémonConquestPassword.Mode) -> Range<UInt8> {
  switch mode {
  case .pokémon:
    00..<64
  case .event:
    00..<05
  }
}

fileprivate extension ConquestPokémonGallery.GalleryNumber {
  var byteValue: UInt8 { UInt8(self.rawValue - 1) }
}

fileprivate func checksum(bytes: [UInt8]) -> Int {
  let digitMask:   UInt8 = 0x03F
  let checksumMask: Int  = 0x3FF

  var checksum = Int(bytes[5])

  for byte in bytes[0..<5] {
    checksum += Int(byte & digitMask)
  }

  return checksum & checksumMask
}

fileprivate func applyChecksum(to bytes: [UInt8]) -> [UInt8] {
  let checksum = checksum(bytes: bytes)

  var bytes = bytes

  for index in 0..<5 {
    bytes[index] |= UInt8(((checksum >> (index * 2)) & 0x3) << 6)
  }

  return bytes
}

public func eeveePassword() -> String {
  let eeveePasswordNA = "2rz3XFCKmR"
  let eeveePasswordJP = "０エレフレ８カ０"

  var bestMatch = ""
  var bestCount = 0

  for flag in flagRange(given: .pokémon) {
    for scramblePatternIndex in 0x00..<0x20 {
      let passwordString = PokémonConquestPassword(
        mode: .pokémon,
        flag: flag,
        pokémon: .init(rawValue: 1)!,
        scramblePatternIndex: UInt8(scramblePatternIndex)
      )!
        .description

      if passwordString == eeveePasswordJP {
        return "match found: \(passwordString)"
      } else {
        let pref = passwordString.commonPrefix(with: eeveePasswordJP)

        if pref.count > bestCount {
          bestCount = pref.count
          bestMatch = passwordString
        }
      }
    }
  }

  return "no match found, best: \(bestMatch) for \(eeveePasswordJP)"
}

struct PokémonConquestPassword: CustomStringConvertible {

  var description: String {
    stringValue(region: .japan)
  }

  enum Region {
    case northAmerica
    case japan
  }

  enum Mode: UInt8, RawRepresentable {
    case pokémon = 0
    case event = 1
  }

  let mode: Mode
  let flag: UInt8
  let pokémon: ConquestPokémonGallery.GalleryNumber
  let scramblePatternIndex: UInt8

  init?(
    mode: Mode,
    flag: UInt8,
    pokémon: ConquestPokémonGallery.GalleryNumber,
    scramblePatternIndex: UInt8
  ) {
    self.mode = mode

    guard
      flagRange(given: mode).contains(flag)
    else {
      return nil
    }

    self.flag = flag
    self.pokémon = pokémon

    guard
      scramblePatternIndex < 32
    else {
      return nil
    }

    self.scramblePatternIndex = scramblePatternIndex
  }

  // TODO: Update to [6 of UInt8] come 6.2
  var rawBytes: [UInt8] {
    [
      mode.rawValue,
      flag,
      scramblePatternIndex,
      scramblePatternIndex + 1,
      scramblePatternIndex + 2,
      pokémon.byteValue,
    ]
  }

  func scramblePattern(_ index: UInt8, region: Region) -> Int {
    switch region {
    case .northAmerica:
      northAmericanScramblePatterns[Int(index)]
    case .japan:
      japaneseScramblePatterns[Int(index)]
    }
  }

  // TODO: Update to [6 of UInt8] come 6.2
  func scrambledBytes(region: Region) -> [UInt8] {
    func extractTargetIndex(_ pattern: Int, index: Int) -> [UInt8].Index {
      (pattern >> (4 * (5 - index))) & 0xF
    }

    let digitMask: UInt8 = 0x3F

    let rawBytes = applyChecksum(to: self.rawBytes)
    var scrambledBytes = [UInt8](repeating: 0, count: 6)
    let scramblePattern = scramblePattern(rawBytes[2] & digitMask, region: region)

    let indexRange: Range<[UInt8].Index> = 0..<6

    for index in indexRange {
      let targetIndex = extractTargetIndex(scramblePattern, index: index)
      scrambledBytes[targetIndex] = rawBytes[index] ^ UInt8(index)
    }

    return scrambledBytes
  }

  var expandedBytesJapan: [UInt8] {
    let passwordLength = 8
    var expandedBytes = [UInt8](repeating: 0, count: passwordLength)
    let scrambledBytes = scrambledBytes(region: .japan)

    for n in 0..<2 {
      for m in 0..<3 {
        expandedBytes[n * 4 + m]  =  scrambledBytes[n * 3 + m] % 0x42
        expandedBytes[n * 4 + 3] |= (scrambledBytes[n * 3 + m] / 0x42) << (2 * m)
      }
    }

    return expandedBytes
  }

  var expandedBytesNorthAmerica: [UInt8] {
    let passwordLength = 10
    var expandedBytes = [UInt8](repeating: 0, count: passwordLength)
    let scrambledBytes = scrambledBytes(region: .northAmerica)

    for n in 0..<2 {

      expandedBytes[n * 5 + 0]  =  scrambledBytes[n * 3 + 0] % 0x39
      expandedBytes[n * 5 + 3] |=  scrambledBytes[n * 3 + 0] / 0x39
      expandedBytes[n * 5 + 1]  =  scrambledBytes[n * 3 + 1] % 0x39
      expandedBytes[n * 5 + 3] |= (scrambledBytes[n * 3 + 1] / 0x39) << 3
      expandedBytes[n * 5 + 2]  =  scrambledBytes[n * 3 + 2] % 0x39
      expandedBytes[n * 5 + 4] |=  scrambledBytes[n * 3 + 2] / 0x39

      let mesh = Int(
         (scrambledBytes[n * 3 + 0] & 0xF)       |
        ((scrambledBytes[n * 3 + 1] & 0xF) << 4)
      )
      let preMesh = (mesh * 0x1F7047DD) >> 0x20
      let primaryChecksum: Int = ( preMesh + (mesh - preMesh) / 2 ) >> 5;

      expandedBytes[n * 5 + 4] |= UInt8((primaryChecksum & 0x7) << 3);
    }

    return expandedBytes
  }

  func expandedBytes(region: Region) -> [UInt8] {
    switch region {
    case .northAmerica:
      expandedBytesNorthAmerica
    case .japan:
      expandedBytesJapan
    }
  }

  func stringValue(region: Region) -> String {
    let expandedBytes = expandedBytes(region: region)
    let characterTable = switch region {
    case .northAmerica:
      northAmericanPasswordCharacters
    case .japan:
      japanesePasswordCharacters
    }

    return String(
      expandedBytes
        .map { characterTable[Int($0)] }
    )
  }

}

public let passwordGeneratorDisclaimer: String = """
  Passwords generated with this utility should be clearly labeled as such.
  Please do NOT submit passwords generated with this to sites like GameFAQs.
  PokéTools v0.0.1
  """

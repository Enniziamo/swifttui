// MARK: - Terminal Input Parser (Feature 3: Raw Key & Event Decoding)

import Foundation

/// Decodes raw terminal input (UTF-8 bytes containing control characters and
/// ANSI escape sequences) into `swifttui` `Key` and `Event` values.
///
/// Supported sequences:
/// - Control bytes: Enter (CR/LF), Tab, Backspace (BS/DEL), Esc
/// - CSI arrows: `ESC [ A/B/C/D`, plus SS3 application-mode arrows `ESC O A/B/C/D`
/// - CSI Home/End: `ESC [ H`, `ESC [ F`, `ESC [ 1~`, `ESC [ 4~`, `ESC [ 7~`, `ESC [ 8~`
/// - CSI Delete: `ESC [ 3~`
/// - Window size report: `ESC [ 8 ; <cols> ; <rows> t`
/// - Printable ASCII and multi-byte UTF-8 characters
public enum TerminalInput {
    /// Parses raw bytes read from a terminal into events.
    public static func parse(_ bytes: [UInt8]) -> [Event] {
        var events: [Event] = []
        var index = 0

        while index < bytes.count {
            let byte = bytes[index]

            if byte == 0x1B { // ESC
                let result = parseEscape(bytes, at: index)
                if let event = result.event {
                    events.append(event)
                }
                index = result.nextIndex
            } else if let controlKey = parseControlByte(byte) {
                events.append(.key(controlKey))
                index += 1
            } else if byte < 0x80 {
                events.append(.key(.char(Character(UnicodeScalar(byte)))))
                index += 1
            } else if let decoded = decodeUTF8(bytes, at: index) {
                events.append(.key(.char(Character(decoded.scalar))))
                index += decoded.length
            } else {
                // Skip malformed UTF-8 bytes instead of losing the rest of the stream.
                index += 1
            }
        }

        return events
    }

    /// Parses terminal input text into events.
    public static func parse(_ input: String) -> [Event] {
        parse(Array(input.utf8))
    }

    /// Parses raw bytes into key presses, omitting non-key events such as resize reports.
    public static func parseKeys(_ bytes: [UInt8]) -> [Key] {
        parse(bytes).compactMap {
            if case .key(let key) = $0 { return key }
            return nil
        }
    }

    /// Parses terminal input text into key presses.
    public static func parseKeys(_ input: String) -> [Key] {
        parseKeys(Array(input.utf8))
    }

    // MARK: - Private Helpers

    private static func parseControlByte(_ byte: UInt8) -> Key? {
        switch byte {
        case 0x0A, 0x0D: return .enter      // LF, CR
        case 0x09:       return .tab        // HT
        case 0x08, 0x7F: return .backspace  // BS, DEL
        default:         return nil
        }
    }

    /// Parses an escape sequence starting at `index` (which must point to ESC).
    private static func parseEscape(_ bytes: [UInt8], at index: Int) -> (event: Event?, nextIndex: Int) {
        guard index + 1 < bytes.count else {
            return (.key(.esc), index + 1)
        }

        let introducer = bytes[index + 1]

        switch introducer {
        case 0x5B: // '[' - CSI sequence
            var cursor = index + 2
            var parameters: [UInt8] = []

            while cursor < bytes.count, (0x30...0x3F).contains(bytes[cursor]) {
                parameters.append(bytes[cursor])
                cursor += 1
            }
            // Skip intermediate bytes (0x20...0x2F) before the final byte.
            while cursor < bytes.count, (0x20...0x2F).contains(bytes[cursor]) {
                cursor += 1
            }

            guard cursor < bytes.count, (0x40...0x7E).contains(bytes[cursor]) else {
                // Incomplete CSI sequence: emit Esc and consume the dangling sequence bytes.
                return (.key(.esc), bytes.count)
            }

            let finalByte = bytes[cursor]
            let nextIndex = cursor + 1
            let event = csiEvent(parameters: parameters, finalByte: finalByte)
            return (event, nextIndex)

        case 0x4F: // 'O' - SS3 sequence (application cursor keys)
            guard index + 2 < bytes.count else {
                return (.key(.esc), index + 1)
            }
            let code = bytes[index + 2]
            return (csiEvent(parameters: [], finalByte: code), index + 3)

        default:
            // ESC followed by another character (e.g. Alt+key): emit Esc, then parse normally.
            return (.key(.esc), index + 1)
        }
    }

    private static func csiEvent(parameters: [UInt8], finalByte: UInt8) -> Event {
        let paramString = String(bytes: parameters, encoding: .utf8) ?? ""
        let parts = paramString.split(separator: ";")
        let firstParam = parts.first.flatMap { Int($0) } ?? 0

        switch finalByte {
        case 0x41: return .key(.up)
        case 0x42: return .key(.down)
        case 0x43: return .key(.right)
        case 0x44: return .key(.left)
        case 0x48, 0x46: return .key(finalByte == 0x48 ? .home : .end)
        case 0x7E: // '~' - keypad sequences
            switch firstParam {
            case 1, 7: return .key(.home)
            case 3:    return .key(.delete)
            case 4, 8: return .key(.end)
            default:   return .key(.unknown(firstParam))
            }
        case 0x74: // 't' - window manipulation report, e.g. ESC[8;80;24t
            if parts.count >= 3, parts[0] == "8",
               let columns = Int(parts[1]), let rows = Int(parts[2]) {
                return .resize(columns, rows)
            }
            return .key(.unknown(Int(finalByte)))
        default:
            return .key(.unknown(Int(finalByte)))
        }
    }

    private static func decodeUTF8(_ bytes: [UInt8], at index: Int) -> (scalar: UnicodeScalar, length: Int)? {
        let first = bytes[index]
        let length: Int
        switch first {
        case 0xC2...0xDF: length = 2
        case 0xE0...0xEF: length = 3
        case 0xF0...0xF4: length = 4
        default: return nil
        }

        guard index + length <= bytes.count else { return nil }
        for offset in 1..<length {
            let continuation = bytes[index + offset]
            guard (0x80...0xBF).contains(continuation) else { return nil }
        }

        guard let scalar = String(bytes: bytes[index..<(index + length)], encoding: .utf8)?.unicodeScalars.first,
              scalar.value != 0xFFFD else {
            return nil
        }
        return (scalar, length)
    }
}

/** macOS virtual key codes mapped to the PC scancodes that Mechvibes `config.json` files use as keys. */
enum KeyCodeMap {
    static func mechvibesCode(for macKeyCode: Int64) -> String? {
        table[macKeyCode]
    }

    /** Mechvibes 3 packs name keys the way browsers do, e.g. `KeyA`. */
    static func mechvibesCode(named name: String) -> String? {
        names[name]
    }

    /** Another code for the same key, for packs that don't use the one in `table`. */
    static func alternative(to code: String) -> String? {
        alternatives[code]
    }

    /** Where a key sits on the keyboard, from -1 at the left edge to 1 at the right. */
    static func position(of code: String) -> Float {
        // Everything outside the main block, such as arrows and the number pad, is to its right.
        positions[code] ?? 1
    }

    private static let table: [Int64: String] = [
        0: "30", 1: "31", 2: "32", 3: "33", 4: "35", 5: "34",
        6: "44", 7: "45", 8: "46", 9: "47", 11: "48", 12: "16",
        13: "17", 14: "18", 15: "19", 16: "21", 17: "20", 18: "2",
        19: "3", 20: "4", 21: "5", 22: "7", 23: "6", 24: "13",
        25: "10", 26: "8", 27: "12", 28: "9", 29: "11", 30: "27",
        31: "24", 32: "22", 33: "26", 34: "23", 35: "25", 36: "28",
        37: "38", 38: "36", 39: "40", 40: "37", 41: "39", 42: "43",
        43: "51", 44: "53", 45: "49", 46: "50", 47: "52", 48: "15",
        49: "57", 50: "41", 51: "14", 53: "1", 54: "3676", 55: "3675",
        56: "42", 57: "58", 58: "56", 59: "29", 60: "54", 61: "3640",
        62: "3613", 65: "83", 67: "55", 69: "78", 71: "3666", 75: "3653",
        76: "3612", 78: "74", 81: "3677", 82: "61010", 83: "61007", 84: "61008",
        85: "61009", 86: "61003", 87: "61000", 88: "61001", 89: "60999", 91: "61005",
        92: "61011", 96: "63", 97: "64", 98: "65", 99: "61", 100: "66",
        101: "67", 103: "87", 109: "68", 111: "88", 115: "3655", 116: "3657",
        117: "3667", 118: "62", 119: "3663", 120: "60", 121: "3665", 122: "59",
        123: "57419", 124: "57421", 125: "57424", 126: "57416",
        63: "29", // fn sits where PC keyboards have left Control
        131: "62", 160: "61", 176: "63", 177: "62", 178: "64", // Apple top-row keys: the F key in the same spot
    ]

    private static let names: [String: String] = {
        var names = [
            "Escape": "1", "Minus": "12", "Equal": "13", "Backspace": "14", "Tab": "15",
            "BracketLeft": "26", "BracketRight": "27", "Enter": "28", "ControlLeft": "29",
            "Semicolon": "39", "Quote": "40", "Backquote": "41", "ShiftLeft": "42", "Backslash": "43",
            "Comma": "51", "Period": "52", "Slash": "53", "ShiftRight": "54", "AltLeft": "56",
            "Space": "57", "CapsLock": "58", "F11": "87", "F12": "88", "ControlRight": "3613", "AltRight": "3640",
            "Home": "3655", "PageUp": "3657", "End": "3663", "PageDown": "3665", "Insert": "3666", "Delete": "3667",
            "MetaLeft": "3675", "MetaRight": "3676",
            "ArrowUp": "57416", "ArrowLeft": "57419", "ArrowRight": "57421", "ArrowDown": "57424",
            "NumLock": "69", "NumpadMultiply": "55", "NumpadDivide": "3637", "NumpadSubtract": "74", "NumpadAdd": "78",
            "NumpadEnter": "3612", "NumpadEqual": "3597", "NumpadDecimal": "83", "Numpad0": "82",
            "Numpad1": "79", "Numpad2": "80", "Numpad3": "81", "Numpad4": "75", "Numpad5": "76",
            "Numpad6": "77", "Numpad7": "71", "Numpad8": "72", "Numpad9": "73",
        ]
        for (first, letters) in [(16, "QWERTYUIOP"), (30, "ASDFGHJKL"), (44, "ZXCVBNM")] {
            for (index, letter) in letters.enumerated() { names["Key\(letter)"] = String(first + index) }
        }
        for (index, digit) in "1234567890".enumerated() { names["Digit\(digit)"] = String(2 + index) }
        for number in 1...10 { names["F\(number)"] = String(58 + number) }
        return names
    }()

    private static let alternatives = [
        "61010": "82", "61007": "79", "61008": "80", "61009": "81", "61003": "75", "61000": "76", "61001": "77",
        "60999": "71", "61005": "72", "61011": "73", "3653": "3637", "3677": "3597", "3666": "69",
    ]

    /** The main block's rows from left to right, as macOS key codes. */
    private static let rows: [[Int64]] = [
        [53, 122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111],
        [50, 18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24, 51],
        [48, 12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33, 30, 42],
        [57, 0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39, 36],
        [56, 6, 7, 8, 9, 11, 45, 46, 43, 47, 44, 60],
        [63, 58, 55, 49, 54, 61, 62],
    ]

    private static let positions: [String: Float] = {
        var positions: [String: Float] = [:]
        for row in rows {
            for (index, key) in row.enumerated() {
                guard let code = table[key] else { continue }
                positions[code] = Float(index) / Float(row.count - 1) * 2 - 1
            }
        }
        return positions
    }()
}

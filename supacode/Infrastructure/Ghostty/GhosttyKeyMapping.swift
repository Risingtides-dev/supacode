import GhosttyKit

/// Maps W3C-style key name strings to Ghostty `ghostty_input_key_s` structs.
/// Key names follow the W3C UI Events `KeyboardEvent.key` convention.
enum GhosttyKeyMapping {
  static func from(name: String) -> ghostty_input_key_s? {
    guard let raw = keyCode(for: name) else { return nil }
    // Key-specific text byte: Enter→\r, Tab→\t, Escape→\x1b.
    let txt: [CChar]? = {
      switch raw {
      case GHOSTTY_KEY_ENTER.rawValue:  return [0x1b, 0x5b, 0x31, 0x33, 0x75, 0]  // CSI u: \x1b[13u
      case GHOSTTY_KEY_TAB.rawValue:    return [0x09, 0]                        // \t
      case GHOSTTY_KEY_ESCAPE.rawValue: return [0x1b, 0]       // ESC
      case GHOSTTY_KEY_BACKSPACE.rawValue: return [0x7f, 0]    // DEL
      default: return nil
      }
    }()
    let textPtr: UnsafePointer<CChar>? = txt?.withUnsafeBufferPointer { $0.baseAddress }
    return ghostty_input_key_s(
      action: GHOSTTY_ACTION_PRESS,
      mods: GHOSTTY_MODS_NONE,
      consumed_mods: GHOSTTY_MODS_NONE,
      keycode: raw,
      text: textPtr,
      unshifted_codepoint: 0,
      composing: false
    )
  }

  private static func keyCode(for name: String) -> UInt32? {
    switch name {
    case "Enter", "Return":       return GHOSTTY_KEY_ENTER.rawValue
    case "Tab":                   return GHOSTTY_KEY_TAB.rawValue
    case "Escape", "Esc":         return GHOSTTY_KEY_ESCAPE.rawValue
    case "Backspace":             return GHOSTTY_KEY_BACKSPACE.rawValue
    case "Delete":                return GHOSTTY_KEY_DELETE.rawValue
    case "Space":                 return GHOSTTY_KEY_SPACE.rawValue
    case "ArrowUp":               return GHOSTTY_KEY_ARROW_UP.rawValue
    case "ArrowDown":             return GHOSTTY_KEY_ARROW_DOWN.rawValue
    case "ArrowLeft":             return GHOSTTY_KEY_ARROW_LEFT.rawValue
    case "ArrowRight":            return GHOSTTY_KEY_ARROW_RIGHT.rawValue
    case "Home":                  return GHOSTTY_KEY_HOME.rawValue
    case "End":                   return GHOSTTY_KEY_END.rawValue
    case "PageUp":                return GHOSTTY_KEY_PAGE_UP.rawValue
    case "PageDown":              return GHOSTTY_KEY_PAGE_DOWN.rawValue
    case "F1":  return GHOSTTY_KEY_F1.rawValue
    case "F2":  return GHOSTTY_KEY_F2.rawValue
    case "F3":  return GHOSTTY_KEY_F3.rawValue
    case "F4":  return GHOSTTY_KEY_F4.rawValue
    case "F5":  return GHOSTTY_KEY_F5.rawValue
    case "F6":  return GHOSTTY_KEY_F6.rawValue
    case "F7":  return GHOSTTY_KEY_F7.rawValue
    case "F8":  return GHOSTTY_KEY_F8.rawValue
    case "F9":  return GHOSTTY_KEY_F9.rawValue
    case "F10": return GHOSTTY_KEY_F10.rawValue
    case "F11": return GHOSTTY_KEY_F11.rawValue
    case "F12": return GHOSTTY_KEY_F12.rawValue
    default:
      // KeyA–KeyZ
      if name.count == 4, name.hasPrefix("Key"), let char = name.last,
         char.isASCII, char.isLetter {
        return GHOSTTY_KEY_A.rawValue + UInt32(char.asciiValue! - Character("A").asciiValue!)
      }
      // Digit0–Digit9
      if name.count == 6, name.hasPrefix("Digit"), let char = name.last,
         char.isASCII, char.isNumber {
        return GHOSTTY_KEY_DIGIT_0.rawValue + UInt32(char.asciiValue! - Character("0").asciiValue!)
      }
      return nil
    }
  }

  /// Builds a key-release event for the same key.
  static func releaseKey(_ keycode: UInt32) -> ghostty_input_key_s {
    ghostty_input_key_s(
      action: GHOSTTY_ACTION_RELEASE,
      mods: GHOSTTY_MODS_NONE,
      consumed_mods: GHOSTTY_MODS_NONE,
      keycode: keycode,
      text: nil,
      unshifted_codepoint: 0,
      composing: false
    )
  }
}

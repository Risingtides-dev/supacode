import GhosttyKit

/// Maps W3C-style key name strings to Ghostty `ghostty_input_key_s` structs.
/// Key names follow the W3C UI Events `KeyboardEvent.key` convention.
///
/// NOTE: text byte (\\r for Enter) is NOT set in the key struct. The caller
/// (GhosttySurfaceBridge.sendKey) sends text separately via ghostty_surface_text
/// to avoid dangling CChar pointer issues. The key event only carries keycode.
enum GhosttyKeyMapping {
  static func from(name: String) -> ghostty_input_key_s? {
    guard let keycode = keyCode(for: name) else { return nil }
    return ghostty_input_key_s(
      action: GHOSTTY_ACTION_PRESS,
      mods: GHOSTTY_MODS_NONE,
      consumed_mods: GHOSTTY_MODS_NONE,
      keycode: keycode,
      text: nil,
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
      if name.count == 4, name.hasPrefix("Key"), let char = name.last,
         char.isASCII, char.isLetter {
        return GHOSTTY_KEY_A.rawValue + UInt32(char.asciiValue! - Character("A").asciiValue!)
      }
      if name.count == 6, name.hasPrefix("Digit"), let char = name.last,
         char.isASCII, char.isNumber {
        return GHOSTTY_KEY_DIGIT_0.rawValue + UInt32(char.asciiValue! - Character("0").asciiValue!)
      }
      return nil
    }
  }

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

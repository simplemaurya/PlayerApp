//
//  UserDefaultManager.swift
//  MUVI-iOS
//
//  Created by Muvi on 26/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

final class UserDefaultsManager{
  
  static let shared = UserDefaultsManager()
  
  var isMuted: Bool {
      get { UserDefaults.standard.bool(forKey: UDKey.IS_MUTED) }
      set { UserDefaults.standard.set(newValue, forKey: UDKey.IS_MUTED) }
  }
  
  var isAutoPlayEnabled: Bool {
      get { UserDefaults.standard.value(forKey: UDKey.AUTO_PLAY_ENABLED) as? Bool ?? true }
      set { UserDefaults.standard.set(newValue, forKey: UDKey.AUTO_PLAY_ENABLED) }
  }
  
  var isShortsEnabled: Bool {
      get { UserDefaults.standard.value(forKey: UDKey.MINI_ACCESS) as? Bool ?? true }
      set { UserDefaults.standard.set(newValue, forKey: UDKey.MINI_ACCESS) }
  }
  
  var requireRegistration: String{
    get { UserDefaults.standard.string(forKey: UDKey.REQUIRE_REGISTRATION) ?? "" }
    set { UserDefaults.standard.set(newValue, forKey: UDKey.REQUIRE_REGISTRATION) }
  }
}

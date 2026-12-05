//
//  SceneDelegate.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 08/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        self.window = window

        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        appDelegate.window = window

        appDelegate.goToPhoenixApp()

        window.makeKeyAndVisible()

        for userActivity in connectionOptions.userActivities {
            self.scene(scene, continue: userActivity)
        }
        self.scene(scene, openURLContexts: connectionOptions.urlContexts)

        print("Scene window:", window)
        print("Root VC:", window.rootViewController as Any)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }

        _ = appDelegate.application(
            UIApplication.shared,
            continue: userActivity,
            restorationHandler: { _ in }
        )
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }

        for context in URLContexts {
            var options: [UIApplication.OpenURLOptionsKey: Any] = [
                .openInPlace: context.options.openInPlace
            ]
            options[.sourceApplication] = context.options.sourceApplication
            options[.annotation] = context.options.annotation

            _ = appDelegate.application(UIApplication.shared, open: context.url, options: options)
        }
    }
}

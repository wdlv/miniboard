//
//  miniboardApp.swift
//  miniboard
//
//  Created by Hongwei Liu on 12/4/26.
//

import SwiftUI

@main
struct miniboardApp: App {
    var body: some Scene {
        MenuBarExtra("miniboard", systemImage: "rectangle.split.2x1") {
            ContentView()
        }
        .menuBarExtraStyle(.window)
    }
}

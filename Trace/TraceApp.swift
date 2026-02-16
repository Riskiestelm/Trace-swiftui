//
//  TraceApp.swift
//  Trace
//
//  Created by Hemant chhabria on 16/02/26.
//

import SwiftUI
import CoreData

@main
struct TraceApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

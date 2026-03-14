//
//  GolfTraxApp.swift
//  GolfTrax
//
//  Created by Matt Casson on 3/6/26.
//

import SwiftUI
import SwiftData

@main
struct GolfTraxApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Course.self,
            Tee.self,
            Round.self,
            NineHoleSet.self,
            TeeYardage.self,
            UserProfile.self,
            EarnedAchievement.self,
            Friend.self,
            PracticeSession.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false, cloudKitDatabase: .none)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(sharedModelContainer)
    }
}

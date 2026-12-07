//
//  ActivitiesListView.swift
//  RunTracker
//
//  Created by Michael Callahan on 12/6/26.
//

import SwiftUI
import Foundation

struct ActivitiesListView: View {
    let usersService: UsersService

    init(
        usersService: UsersService
    ) {
        self.usersService = usersService
    }

    @State private var activities = [Activity]()
    @State private var isFetchingData = true

    var body: some View {
        VStack {
            List {
                if isFetchingData {
                    ProgressView("Loading")
                } else {
                    ForEach(activities) { activity in
                        ActivityListItem(activity: activity)
                    }
                }
            }
            Spacer()
        }
        .task {
            do {
                activities = try await usersService.fetchAthleteActivities()
            } catch {
                print("Error fetching")
            }
            isFetchingData = false
        }
    }
}

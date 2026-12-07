//
//  DetailedActivityView.swift
//  RunTracker
//
//  Created by Michael Callahan on 12/6/26.
//

import SwiftUI
import Foundation

struct DetailedActivityView: View {
    let activity: Activity
    let usersService: UsersService
    
    init(activity: Activity, userService: UsersService) {
        self.activity = activity
        self.usersService = userService
    }
    
    @State private var detailedActivity: DetailedActivity?
    @State private var isFetchingData = true

    var body: some View {
        VStack {
            if isFetchingData {
                Text("Fetching")
            } else {
                Text("\(detailedActivity?.name)")
            }
        }
        .task {
            do {
                detailedActivity = try await usersService.fetchDetailedActivity(activityId: activity.id)
            } catch {
                print("Error fetching")
            }
            isFetchingData = false
        }
    }
}

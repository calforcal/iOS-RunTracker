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
        NavigationStack {
            VStack {
                List {
                    if isFetchingData {
                        ProgressView("Loading")
                    } else {
                        ForEach(activities) { activity in
                            NavigationLink {
                                DetailedActivityView(activity: activity, userService: usersService)
                            } label: {
                                ActivityListItem(activity: activity)
                            }
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .scrollContentBackground(.hidden)         // hide the List's default background
                .background(Color(red: 1.0, green: 0.89, blue: 0.88))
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
}

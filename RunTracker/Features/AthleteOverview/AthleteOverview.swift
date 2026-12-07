//
//  AthleteOverview.swift
//  RunTracker
//
//  Created by Michael Callahan on 11/3/26.
//

import SwiftUI

struct AthleteOverview: View {
    let athlete: Athlete
    let usersService: UsersService
    
    init(
        athlete: Athlete,
        usersService: UsersService
    ) {
        self.athlete = athlete
        self.usersService = usersService
    }
    
    var body: some View {
        Text("Hello \(athlete.firstName)")
        TabView {
            Tab("Music", systemImage: "music.pages.fill") {
                ListeningHistoryView(usersService: usersService)
                }
            Tab("Activities", systemImage: "figure.run.square.stack.fill") {
                ActivitiesListView(usersService: usersService)
            }
        }
    }
}

#Preview {
    let athlete = Athlete(Components.Schemas.AthleteResponse(id: 1, firstname: "Michael", lastname: "Callahan", is_spotify_connected: false))!
    AthleteOverview(athlete: athlete, usersService: UsersService(client: APIClient.shared))
}

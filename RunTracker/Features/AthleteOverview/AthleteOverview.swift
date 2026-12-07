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
        VStack(spacing: 0) {
            Text("hi \(athlete.firstName)!")
                .padding(.horizontal)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 1.0, green: 0.89, blue: 0.88))
                .font(.headline)
            TabView {
                Tab("Music", systemImage: "music.pages.fill") {
                    ListeningHistoryView(usersService: usersService)
                }
                Tab("Activities", systemImage: "figure.run.square.stack.fill") {
                    ActivitiesListView(usersService: usersService)
                }
            }
            .tint(.pink)
        }
        .padding(.top)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 1.0, green: 0.89, blue: 0.88))
    }
}

#Preview {
    let athlete = Athlete(Components.Schemas.AthleteResponse(id: 1, firstname: "Michael", lastname: "Callahan", is_spotify_connected: false))!
    AthleteOverview(athlete: athlete, usersService: UsersService(client: APIClient.shared))
}

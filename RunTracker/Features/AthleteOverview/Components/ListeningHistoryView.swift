//
//  ListeningHistoryView.swift
//  RunTracker
//
//  Created by Michael Callahan on 11/8/26.
//

import SwiftUI

struct ListeningHistoryView: View {
    let usersService: UsersService

    init(
        usersService: UsersService
    ) {
        self.usersService = usersService
    }

    @State private var listeningHistory = ListeningHistory(items: [])
    @State private var isFetchingData = true

    var body: some View {
        VStack {
            List {
                if isFetchingData {
                    ProgressView("Loading")
                } else {
                    ForEach(listeningHistory.items) { song in
                        SongItem(listeningHistoryItem: song)
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .scrollContentBackground(.hidden)         // hide the List's default background
            .background(Color(red: 1.0, green: 0.89, blue: 0.88))
        }
        .task {
            do {
                listeningHistory = try await usersService.fetchListeningHistory()
            } catch {
                print("Error fetching")
            }
            isFetchingData = false
        }
    }
}

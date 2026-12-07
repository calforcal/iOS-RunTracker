//
//  ActivityListItem.swift
//  RunTracker
//
//  Created by Michael Callahan on 11/8/26.
//

import SwiftUI

struct ActivityListItem: View {
    let activity: Activity
    
    var body: some View {
        let distanceKilometers = (activity.distance / 1000)
        let duration = Duration.seconds(activity.movingTime)
        let formattedDuration = duration.formatted(
            .time(pattern: .hourMinuteSecond(padHourToLength: 2))
        )

        HStack {
            VStack(alignment: .leading) {
                Text("\(activity.name)")
                Text("\(activity.sportType)")
                Text("Distance: \(distanceKilometers, format: .number.precision(.fractionLength(2))) KM")
                Text("Time: \(formattedDuration)")
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 25))
                .foregroundStyle(.white)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.pink.ignoresSafeArea())
        .cornerRadius(10)
    }
}

#Preview {
    List {
        ActivityListItem(activity: Activity(
            id: 1,
            athleteId: nil,
            name: "Mr Magoo",
            sportType: .run,
            workoutType: nil,
            startDate: .now,
            startDateLocal: nil,
            timeZone: nil,
            movingTime: 3_600,
            elapsedTime: 3_700,
            distance: 100000,
            totalElevationGain: 0,
            startCoordinate: nil,
            endCoordinate: nil,
            city: nil,
            state: nil,
            country: nil,
            summaryPolyline: nil,
            averageSpeed: nil,
            maxSpeed: nil,
            averageCadence: nil,
            averageWatts: nil,
            weightedAverageWatts: nil,
            maxWatts: nil,
            kilojoules: nil,
            hasPowerMeter: false,
            averageHeartRate: nil,
            maxHeartRate: nil,
            sufferScore: nil,
            kudosCount: 0,
            commentCount: 0,
            achievementCount: 0,
            prCount: 0,
            athleteCount: 1,
            photoCount: 0,
            hasKudoed: false,
            isTrainer: false,
            isCommute: false,
            isManual: false,
            isPrivate: false,
            isFlagged: false,
            gearId: nil,
            externalId: nil,
            uploadId: nil
        ))
            .listRowBackground(Color.clear)
    }
    .scrollContentBackground(.hidden)         // hide the List's default background
    .background(Color(red: 1.0, green: 0.89, blue: 0.88))
}

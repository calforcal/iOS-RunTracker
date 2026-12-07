//
//  DetailedActivity.swift
//  RunTracker
//
//  Created by Michael Callahan on 12/6/26.
//

import Foundation

// Reuses Coordinate and SportType from Activity.swift,
// and ListeningHistoryItem from ListeningHistory.swift.

// MARK: - Map

struct ActivityMap: Hashable, Sendable {
    let id: String?
    /// Lower-resolution route, good for thumbnails and list rows.
    let summaryPolyline: String?
    /// Full-resolution route, good for a detail map.
    let polyline: String?

    /// The best polyline available.
    var bestPolyline: String? {
        if let polyline, !polyline.isEmpty { return polyline }
        if let summaryPolyline, !summaryPolyline.isEmpty { return summaryPolyline }
        return nil
    }
}

extension ActivityMap {
    init(_ response: Components.Schemas.PolylineMapResponse) {
        // `allOf` schemas are generated as `value1` (ActivityMapResponse)
        // and `value2` (the extra `polyline` property).
        self.init(
            id: response.value1.id,
            summaryPolyline: response.value1.summary_polyline,
            polyline: response.value2.polyline
        )
    }
}

// MARK: - DetailedActivity

struct DetailedActivity: Identifiable, Hashable, Sendable {
    let id: Int64
    let name: String
    let description: String?
    let sportType: SportType
    let workoutType: Int?

    // Time
    let startDate: Date
    let startDateLocal: Date?
    let timeZone: TimeZone?
    let movingTime: TimeInterval      // seconds
    let elapsedTime: TimeInterval     // seconds

    // Distance & elevation (meters)
    let distance: Double
    let totalElevationGain: Double
    let elevationHigh: Double?
    let elevationLow: Double?

    // Location & route
    let startCoordinate: Coordinate?
    let endCoordinate: Coordinate?
    let map: ActivityMap?

    // Speed (meters/second)
    let averageSpeed: Double?
    let maxSpeed: Double?

    // Power & energy
    let averageWatts: Double?
    let weightedAverageWatts: Int?
    let maxWatts: Int?
    let kilojoules: Double?
    let calories: Double?
    let hasPowerMeter: Bool

    // Social
    let kudosCount: Int
    let commentCount: Int
    let achievementCount: Int
    let athleteCount: Int
    let photoCount: Int
    let hasKudoed: Bool

    // Flags
    let isTrainer: Bool
    let isCommute: Bool
    let isManual: Bool
    let isPrivate: Bool
    let isFlagged: Bool
    let isHiddenFromHome: Bool

    // Gear, device & sync
    let gearId: String?
    let deviceName: String?
    let externalId: String?
    let uploadId: Int64?
    let embedToken: String?

    // Music
    /// Songs played during this activity, oldest first. Empty when none were found.
    let songs: [ListeningHistoryItem]
}

// MARK: - Helpers

extension DetailedActivity {
    var endDate: Date { startDate.addingTimeInterval(elapsedTime) }

    var hasGPS: Bool { startCoordinate != nil }
    var hasSongs: Bool { !songs.isEmpty }

    var distanceInKilometers: Double { distance / 1_000 }
    var distanceInMiles: Double { distance / 1_609.344 }

    var distanceMeasurement: Measurement<UnitLength> {
        Measurement(value: distance, unit: .meters)
    }

    var elevationMeasurement: Measurement<UnitLength> {
        Measurement(value: totalElevationGain, unit: .meters)
    }

    /// Seconds per kilometer, based on moving time.
    var paceSecondsPerKilometer: TimeInterval? {
        distance > 0 ? movingTime / distanceInKilometers : nil
    }

    /// Seconds per mile, based on moving time.
    var paceSecondsPerMile: TimeInterval? {
        distance > 0 ? movingTime / distanceInMiles : nil
    }

    /// "1:02:15" or "42:10".
    var formattedMovingTime: String {
        let pattern: Duration.TimeFormatStyle.Pattern =
            movingTime >= 3_600 ? .hourMinuteSecond : .minuteSecond
        return Duration.seconds(movingTime).formatted(.time(pattern: pattern))
    }
}

// MARK: - Mapping

extension DetailedActivity {
    /// Returns nil if the response has no id or start date.
    init?(_ response: Components.Schemas.DetailedActivityResponse) {
        guard let id = response.id, let startDate = response.start_date else { return nil }

        let description = response.Description?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        self.init(
            id: id,
            name: response.name ?? "Untitled activity",
            description: (description?.isEmpty ?? true) ? nil : description,
            sportType: SportType(response.sport_type ?? response._type),
            workoutType: response.workout_type,
            startDate: startDate,
            startDateLocal: response.start_date_local,
            timeZone: TimeZone(stravaString: response.timezone),
            movingTime: TimeInterval(response.moving_time ?? 0),
            elapsedTime: TimeInterval(response.elapsed_time ?? 0),
            distance: response.distance ?? 0,
            totalElevationGain: response.total_elevation_gain ?? 0,
            elevationHigh: response.elev_high,
            elevationLow: response.elev_low,
            startCoordinate: Coordinate(response.start_latlng),
            endCoordinate: Coordinate(response.end_latlng),
            map: response.map.map(ActivityMap.init),
            averageSpeed: response.average_speed,
            maxSpeed: response.max_speed,
            averageWatts: response.average_watts,
            weightedAverageWatts: response.weighted_average_watts,
            maxWatts: response.max_watts,
            kilojoules: response.kilojoules,
            calories: response.calories,
            hasPowerMeter: response.device_watts ?? false,
            kudosCount: response.kudos_count ?? 0,
            commentCount: response.comment_count ?? 0,
            achievementCount: response.achievement_count ?? 0,
            athleteCount: response.athlete_count ?? 1,
            photoCount: response.total_photo_count ?? response.photo_count ?? 0,
            hasKudoed: response.has_kudoed ?? false,
            isTrainer: response.trainer ?? false,
            isCommute: response.commute ?? false,
            isManual: response.manual ?? false,
            isPrivate: response._private ?? false,
            isFlagged: response.flagged ?? false,
            isHiddenFromHome: response.hide_from_home ?? false,
            gearId: response.gear_id,
            deviceName: response.device_name,
            externalId: response.external_id,
            uploadId: response.upload_id ?? response.upload_id_str.flatMap { Int64($0) },
            embedToken: response.embed_token,
            songs: (response.songs ?? [])
                .compactMap(ListeningHistoryItem.init)
                .sorted { $0.playedAt < $1.playedAt }
        )
    }
}

// MARK: - TimeZone parsing

extension TimeZone {
    /// Parses Strava's "(GMT-07:00) America/Denver" format.
    init?(stravaString: String?) {
        guard let identifier = stravaString?.split(separator: " ").last else { return nil }
        self.init(identifier: String(identifier))
    }
}

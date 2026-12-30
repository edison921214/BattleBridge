import Foundation
import SwiftData

@Model
final class JournalEntry {
    var date: Date
    var title: String
    var observation: String
    var reflection: String
    var mediaLink: String
    var taiwanComparison: String
    var futureIdea: String
    @Attribute(.externalStorage) var photoData: Data?

    init(
        date: Date = .now,
        title: String = "",
        observation: String = "",
        reflection: String = "",
        mediaLink: String = "",
        taiwanComparison: String = "",
        futureIdea: String = "",
        photoData: Data? = nil
    ) {
        self.date = date
        self.title = title
        self.observation = observation
        self.reflection = reflection
        self.mediaLink = mediaLink
        self.taiwanComparison = taiwanComparison
        self.futureIdea = futureIdea
        self.photoData = photoData
    }
}

@Model
final class FavoriteItem {
    var targetID: String
    var kind: String
    var title: String
    var subtitle: String
    var createdAt: Date

    init(
        targetID: String,
        kind: String,
        title: String,
        subtitle: String,
        createdAt: Date = .now
    ) {
        self.targetID = targetID
        self.kind = kind
        self.title = title
        self.subtitle = subtitle
        self.createdAt = createdAt
    }
}

@Model
final class ImpactRecord {
    var eventName: String
    var date: Date
    var registrationCount: Int
    var checkInCount: Int
    var averageCheckInMinutes: Double
    var staffCount: Int
    var plannedDurationMinutes: Int
    var actualDurationMinutes: Int
    var satisfactionScore: Double
    var feedback: String

    init(
        eventName: String = "",
        date: Date = .now,
        registrationCount: Int = 0,
        checkInCount: Int = 0,
        averageCheckInMinutes: Double = 0,
        staffCount: Int = 0,
        plannedDurationMinutes: Int = 0,
        actualDurationMinutes: Int = 0,
        satisfactionScore: Double = 0,
        feedback: String = ""
    ) {
        self.eventName = eventName
        self.date = date
        self.registrationCount = registrationCount
        self.checkInCount = checkInCount
        self.averageCheckInMinutes = averageCheckInMinutes
        self.staffCount = staffCount
        self.plannedDurationMinutes = plannedDurationMinutes
        self.actualDurationMinutes = actualDurationMinutes
        self.satisfactionScore = satisfactionScore
        self.feedback = feedback
    }

    var delayMinutes: Int {
        max(0, actualDurationMinutes - plannedDurationMinutes)
    }

    var checkInRate: Double {
        guard registrationCount > 0 else { return 0 }
        return Double(checkInCount) / Double(registrationCount)
    }
}

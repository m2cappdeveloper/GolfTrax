import Foundation
import SwiftData

@Model
final class Tee {
    var id: UUID
    var name: String
    var color: String
    var courseRating: Double?
    var slopeRating: Int?

    var course: Course?

    @Relationship(deleteRule: .cascade, inverse: \TeeYardage.tee)
    var teeYardages: [TeeYardage]

    init(
        name: String,
        color: String = "#FFFFFF",
        courseRating: Double? = nil,
        slopeRating: Int? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.color = color
        self.courseRating = courseRating
        self.slopeRating = slopeRating
        self.teeYardages = []
    }

    var totalYardage: Int {
        teeYardages.reduce(0) { $0 + $1.yardage }
    }

    var totalPar: Int {
        course?.totalPar ?? 0
    }

    func yardage(for nineHoleSet: NineHoleSet) -> Int? {
        teeYardages.first { $0.nineHoleSet?.id == nineHoleSet.id }?.yardage
    }
}

import Foundation
import SwiftData

@Model
final class Tee {
    var id: UUID
    var name: String
    var color: String
    var courseRating: Double?
    var slopeRating: Int?
    var totalPar: Int
    var totalYardage: Int
    var front9Par: Int?
    var back9Par: Int?
    var front9Yardage: Int?
    var back9Yardage: Int?

    var course: Course?

    init(
        name: String,
        color: String = "#FFFFFF",
        totalPar: Int,
        totalYardage: Int,
        courseRating: Double? = nil,
        slopeRating: Int? = nil,
        front9Par: Int? = nil,
        back9Par: Int? = nil,
        front9Yardage: Int? = nil,
        back9Yardage: Int? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.color = color
        self.totalPar = totalPar
        self.totalYardage = totalYardage
        self.courseRating = courseRating
        self.slopeRating = slopeRating
        self.front9Par = front9Par
        self.back9Par = back9Par
        self.front9Yardage = front9Yardage
        self.back9Yardage = back9Yardage
    }
}

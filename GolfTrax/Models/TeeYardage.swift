import Foundation
import SwiftData

@Model
final class TeeYardage {
    var id: UUID
    var yardage: Int
    var courseRating: Double?
    var slopeRating: Int?

    var tee: Tee?
    var nineHoleSet: NineHoleSet?

    init(yardage: Int, courseRating: Double? = nil, slopeRating: Int? = nil) {
        self.id = UUID()
        self.yardage = yardage
        self.courseRating = courseRating
        self.slopeRating = slopeRating
    }
}

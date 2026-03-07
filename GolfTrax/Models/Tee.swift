import Foundation
import SwiftData

@Model
final class Tee {
    var id: UUID
    var name: String
    var color: String

    var course: Course?

    @Relationship(deleteRule: .cascade, inverse: \TeeYardage.tee)
    var teeYardages: [TeeYardage]

    init(
        name: String,
        color: String = "#FFFFFF"
    ) {
        self.id = UUID()
        self.name = name
        self.color = color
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

    func teeYardage(for nineHoleSet: NineHoleSet) -> TeeYardage? {
        teeYardages.first { $0.nineHoleSet?.id == nineHoleSet.id }
    }
}

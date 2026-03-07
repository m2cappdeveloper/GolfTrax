import Foundation
import SwiftData

@Model
final class NineHoleSet {
    var id: UUID
    var name: String
    var sortOrder: Int
    var par: Int

    var course: Course?

    @Relationship(deleteRule: .cascade, inverse: \TeeYardage.nineHoleSet)
    var teeYardages: [TeeYardage]

    init(name: String, sortOrder: Int, par: Int = 36) {
        self.id = UUID()
        self.name = name
        self.sortOrder = sortOrder
        self.par = par
        self.teeYardages = []
    }
}

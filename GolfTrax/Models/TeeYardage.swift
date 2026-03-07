import Foundation
import SwiftData

@Model
final class TeeYardage {
    var id: UUID
    var yardage: Int

    var tee: Tee?
    var nineHoleSet: NineHoleSet?

    init(yardage: Int) {
        self.id = UUID()
        self.yardage = yardage
    }
}

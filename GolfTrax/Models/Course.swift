import Foundation
import SwiftData

@Model
final class Course {
    var id: UUID
    var name: String
    var city: String
    var state: String
    var country: String
    var isSimulatorCourse: Bool
    var isUserCreated: Bool
    var externalID: String?

    @Relationship(deleteRule: .cascade, inverse: \Tee.course)
    var tees: [Tee]

    @Relationship(deleteRule: .cascade, inverse: \Round.course)
    var rounds: [Round]

    @Relationship(deleteRule: .cascade, inverse: \NineHoleSet.course)
    var nineHoleSets: [NineHoleSet]

    init(
        name: String,
        city: String = "",
        state: String = "",
        country: String = "",
        isSimulatorCourse: Bool = false,
        isUserCreated: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.city = city
        self.state = state
        self.country = country
        self.isSimulatorCourse = isSimulatorCourse
        self.isUserCreated = isUserCreated
        self.tees = []
        self.rounds = []
        self.nineHoleSets = []
    }

    var location: String {
        if city.isEmpty && state.isEmpty {
            return country
        }
        if city.isEmpty {
            return "\(state), \(country)"
        }
        return "\(city), \(state)"
    }

    var sortedNineHoleSets: [NineHoleSet] {
        nineHoleSets.sorted { $0.sortOrder < $1.sortOrder }
    }

    var totalPar: Int {
        nineHoleSets.reduce(0) { $0 + $1.par }
    }

    var numberOfHoles: Int {
        nineHoleSets.count * 9
    }

    var setCount: Int {
        nineHoleSets.count
    }
}

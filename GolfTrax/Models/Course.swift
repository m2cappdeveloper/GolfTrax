import Foundation
import SwiftData

@Model
final class Course {
    var id: UUID
    var name: String
    var city: String
    var state: String
    var country: String
    var numberOfHoles: Int
    var isSimulatorCourse: Bool
    var isUserCreated: Bool
    var externalID: String?

    @Relationship(deleteRule: .cascade, inverse: \Tee.course)
    var tees: [Tee]

    @Relationship(deleteRule: .cascade, inverse: \Round.course)
    var rounds: [Round]

    init(
        name: String,
        city: String = "",
        state: String = "",
        country: String = "USA",
        numberOfHoles: Int = 18,
        isSimulatorCourse: Bool = false,
        isUserCreated: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.city = city
        self.state = state
        self.country = country
        self.numberOfHoles = numberOfHoles
        self.isSimulatorCourse = isSimulatorCourse
        self.isUserCreated = isUserCreated
        self.tees = []
        self.rounds = []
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
}

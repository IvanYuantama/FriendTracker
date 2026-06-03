import Foundation
import CoreLocation

struct FriendLocation: Identifiable, Codable {
    let id: String
    let username: String
    let phone_number: String
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct FriendsResponse: Codable {
    let friends: [FriendLocation]?
    let members: [FriendLocation]?
}

struct PendingRequest: Identifiable, Codable {
    var id: String { phone_number }
    let username: String
    let phone_number: String
}

struct PendingRequestsResponse: Codable {
    let requests: [PendingRequest]
}

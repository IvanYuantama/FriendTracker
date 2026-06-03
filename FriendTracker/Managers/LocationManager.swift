import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    @Published var location: CLLocationCoordinate2D?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latestLocation = locations.first else { return }
        location = latestLocation.coordinate
        
        sendLocationToVercel(latitude: latestLocation.coordinate.latitude, longitude: latestLocation.coordinate.longitude)
    }
    
    private func sendLocationToVercel(latitude: Double, longitude: Double) {
        let phone = UserDefaults.standard.string(forKey: "phoneNumber") ?? ""
        guard !phone.isEmpty else { return }
        
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/update_location") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "phone_number": phone,
            "latitude": latitude,
            "longitude": longitude
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request).resume()
    }
}

import SwiftUI

struct ContentView: View {
    @AppStorage("isAuthenticated") var isAuthenticated: Bool = false
    
    var body: some View {
        if isAuthenticated {
            TrackerMapView()
        } else {
            AuthView()
        }
    }
}

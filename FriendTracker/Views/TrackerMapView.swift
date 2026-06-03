import SwiftUI
import MapKit

struct TrackerMapView: View {
    @AppStorage("isAuthenticated") var isAuthenticated: Bool = true
    @AppStorage("phoneNumber") var myPhoneNumber: String = ""
    
    @StateObject private var locationManager = LocationManager()
    @State private var trackedUsers: [FriendLocation] = []
    @State private var currentGroupCode: String = ""
    
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: -8.7989, longitude: 115.1706),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    ))
    
    @State private var isFirstLocationSet = false
    @State private var showFriendSheet = false
    @State private var showGroupSheet = false

    var body: some View {
        ZStack {
            Map(position: $position) {
                UserAnnotation()
                
                ForEach(trackedUsers) { user in
                    Annotation(user.username, coordinate: user.coordinate) {
                        VStack {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .foregroundColor(currentGroupCode.isEmpty ? .blue : .orange)
                                .frame(width: 35, height: 35)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 3)
                            
                            Text("\(user.username) • \(calculateDistance(to: user))")
                                .font(.caption2)
                                .bold()
                                .padding(5)
                                .background(Color.white.opacity(0.8))
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .ignoresSafeArea()
            
            VStack {
                Text(currentGroupCode.isEmpty ? "Showing: Friends" : "Showing Group: \(currentGroupCode)")
                    .font(.caption).bold().padding(8)
                    .background(Color.black.opacity(0.6)).foregroundColor(.white).cornerRadius(10)
                    .padding(.top, 50)
                Spacer()
            }
            
            VStack {
                HStack {
                    Button(action: {
                        UserDefaults.standard.set("", forKey: "phoneNumber")
                        isAuthenticated = false
                    }) {
                        Text("Log Out").font(.caption).bold().padding(8).background(Color.red).foregroundColor(.white).cornerRadius(8)
                    }
                    .padding(.leading).padding(.top, 10)
                    Spacer()
                }
                Spacer()
                
                HStack {
                    Button(action: { showGroupSheet = true }) {
                        Image(systemName: "person.3.fill").font(.title2).foregroundColor(.white).frame(width: 50, height: 50).background(Color.orange).clipShape(Circle()).shadow(radius: 4)
                    }
                    .padding(.leading, 20).padding(.bottom, 20)
                    
                    Spacer()
                    
                    VStack(spacing: 15) {
                        Button(action: { showFriendSheet = true }) {
                            Image(systemName: "person.badge.plus").font(.title2).foregroundColor(.white).frame(width: 50, height: 50).background(Color.green).clipShape(Circle()).shadow(radius: 4)
                        }
                        
                        Button(action: { fetchData() }) {
                            Image(systemName: "arrow.clockwise").font(.title2).foregroundColor(.white).frame(width: 50, height: 50).background(Color.blue).clipShape(Circle()).shadow(radius: 4)
                        }
                    }
                    .padding(.trailing, 20).padding(.bottom, 20)
                }
            }
        }
        .onAppear { fetchData() }
        .onReceive(locationManager.$location) { newLocation in
            if let newLocation = newLocation, !isFirstLocationSet {
                position = .region(MKCoordinateRegion(center: newLocation, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)))
                isFirstLocationSet = true
            }
        }
        .sheet(isPresented: $showFriendSheet) {
            FriendSheetView(myPhone: myPhoneNumber, onRefresh: { fetchData() })
        }
        .sheet(isPresented: $showGroupSheet) {
            GroupSheetView(myPhone: myPhoneNumber, currentGroupCode: $currentGroupCode, onRefresh: { fetchData() })
        }
    }
    
    func calculateDistance(to friend: FriendLocation) -> String {
        guard let myLoc = locationManager.location else { return "..." }
        let friendLoc = CLLocation(latitude: friend.latitude, longitude: friend.longitude)
        let myCLLoc = CLLocation(latitude: myLoc.latitude, longitude: myLoc.longitude)
        let distanceInMeters = myCLLoc.distance(from: friendLoc)
        
        if distanceInMeters > 1000 {
            return String(format: "%.1f km", distanceInMeters / 1000)
        } else {
            return String(format: "%.0f m", distanceInMeters)
        }
    }
    
    func fetchData() {
        let endpoint = currentGroupCode.isEmpty ? "/my_friends/\(myPhoneNumber)" : "/group_locations/\(currentGroupCode)"
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app\(endpoint)") else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data {
                DispatchQueue.main.async {
                    if let responseData = try? JSONDecoder().decode(FriendsResponse.self, from: data) {
                        self.trackedUsers = (responseData.friends ?? responseData.members ?? []).filter { $0.phone_number != myPhoneNumber }
                    }
                }
            }
        }.resume()
    }
}

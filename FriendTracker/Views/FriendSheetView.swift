import SwiftUI

struct FriendSheetView: View {
    let myPhone: String
    let onRefresh: () -> Void
    @Environment(\.presentationMode) var presentationMode
    
    @State private var friendPhoneInput = ""
    @State private var pendingRequests: [PendingRequest] = []
    @State private var alertMessage = ""
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Add New Friend")) {
                    HStack {
                        TextField("Phone No (+628...)", text: $friendPhoneInput)
                            .keyboardType(.phonePad)
                        
                        Button("Request") {
                            sendFriendRequest()
                        }
                        .buttonStyle(BorderlessButtonStyle())
                        .foregroundColor(.blue)
                    }
                }
                
                Section(header: Text("Pending Requests")) {
                    if pendingRequests.isEmpty {
                        Text("No pending requests.")
                            .foregroundColor(.gray)
                    } else {
                        List(pendingRequests) { req in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(req.username).font(.headline)
                                    Text(req.phone_number).font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                Button("Accept") { respondRequest(reqPhone: req.phone_number, accept: true) }
                                    .foregroundColor(.green).padding(.trailing, 8)
                                    .buttonStyle(BorderlessButtonStyle())
                                
                                Button("Decline") { respondRequest(reqPhone: req.phone_number, accept: false) }
                                    .foregroundColor(.red)
                                    .buttonStyle(BorderlessButtonStyle())
                            }
                        }
                    }
                }
            }
            .navigationTitle("Manage Friends")
            .navigationBarItems(trailing: Button("Close") { presentationMode.wrappedValue.dismiss() })
            .onAppear { fetchPendingRequests() }
            .alert("Info", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    func fetchPendingRequests() {
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/pending_requests/\(myPhone)") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data {
                DispatchQueue.main.async {
                    if let response = try? JSONDecoder().decode(PendingRequestsResponse.self, from: data) {
                        self.pendingRequests = response.requests
                    }
                }
            }
        }.resume()
    }
    
    func sendFriendRequest() {
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/request_friend") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["my_phone": myPhone, "friend_phone": friendPhoneInput]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { _, response, _ in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    alertMessage = "Request sent successfully!"
                    friendPhoneInput = ""
                } else {
                    alertMessage = "Failed to send request. Check the phone number."
                }
                showAlert = true
            }
        }.resume()
    }
    
    func respondRequest(reqPhone: String, accept: Bool) {
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/respond_friend") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["my_phone": myPhone, "requester_phone": reqPhone, "accept": accept]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { _, _, _ in
            DispatchQueue.main.async {
                fetchPendingRequests()
                onRefresh()
            }
        }.resume()
    }
}

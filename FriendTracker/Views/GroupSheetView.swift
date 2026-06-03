import SwiftUI

struct GroupSheetView: View {
    let myPhone: String
    @Binding var currentGroupCode: String
    let onRefresh: () -> Void
    @Environment(\.presentationMode) var presentationMode
    
    @State private var groupNameInput = ""
    @State private var groupCodeInput = ""
    
    @State private var alertMessage = ""
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                if !currentGroupCode.isEmpty {
                    Section {
                        Button(action: {
                            currentGroupCode = ""
                            onRefresh()
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            HStack {
                                Image(systemName: "person.2.fill")
                                Text("Stop tracking group, return to Friends Mode")
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
                
                Section(header: Text("Create New Group")) {
                    TextField("Group Name (e.g., Family)", text: $groupNameInput)
                    Button("Create & Join Group") { createGroup() }
                        .foregroundColor(.blue)
                }
                
                Section(header: Text("Join Existing Group")) {
                    TextField("Enter Group Code (6 Characters)", text: $groupCodeInput)
                        .autocapitalization(.allCharacters)
                    Button("Join Group") { joinGroup() }
                        .foregroundColor(.green)
                }
            }
            .navigationTitle("Manage Groups")
            .navigationBarItems(trailing: Button("Close") { presentationMode.wrappedValue.dismiss() })
            .alert("Info", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    func createGroup() {
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/create_group") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["phone_number": myPhone, "group_name": groupNameInput]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, _ in
            DispatchQueue.main.async {
                if let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let code = json["group_code"] as? String {
                    alertMessage = "Group created! Your code: \(code)"
                    currentGroupCode = code
                    onRefresh()
                } else {
                    alertMessage = "Failed to create group."
                }
                showAlert = true
            }
        }.resume()
    }
    
    func joinGroup() {
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app/join_group") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["phone_number": myPhone, "group_code": groupCodeInput]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { _, response, _ in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    alertMessage = "Successfully joined group!"
                    currentGroupCode = groupCodeInput
                    onRefresh()
                    presentationMode.wrappedValue.dismiss()
                } else {
                    alertMessage = "Failed to join. Check group code."
                }
                showAlert = true
            }
        }.resume()
    }
}

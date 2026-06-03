import SwiftUI

struct AuthView: View {
    @AppStorage("isAuthenticated") var isAuthenticated: Bool = false
    @AppStorage("phoneNumber") var myPhoneNumber: String = ""
    @AppStorage("username") var myUsername: String = ""
    
    @State private var isRegisterMode = false
    @State private var inputUsername = ""
    @State private var inputPhone = ""
    @State private var inputPassword = ""
    
    @State private var isLoading = false
    @State private var alertMessage = ""
    @State private var showAlert = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)
            
            Text(isRegisterMode ? "Create Account" : "Welcome Back")
                .font(.largeTitle)
                .bold()

            if isRegisterMode {
                TextField("Full Name", text: $inputUsername)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            TextField("Phone Number (e.g., +628...)", text: $inputPhone)
                .keyboardType(.phonePad)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            SecureField("Password", text: $inputPassword)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Button(action: {
                isRegisterMode ? register() : login()
            }) {
                if isLoading {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(isRegisterMode ? "Sign Up" : "Log In")
                        .bold()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(isLoading)
            
            Button(action: { isRegisterMode.toggle() }) {
                Text(isRegisterMode ? "Already have an account? Log in" : "Don't have an account? Sign up")
                    .font(.subheadline)
            }
        }
        .padding()
        .alert("Info", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    func login() {
        sendAuthRequest(endpoint: "/login", body: ["phone_number": inputPhone, "password": inputPassword])
    }
    
    func register() {
        sendAuthRequest(endpoint: "/register", body: ["phone_number": inputPhone, "username": inputUsername, "password": inputPassword])
    }
    
    func sendAuthRequest(endpoint: String, body: [String: String]) {
        isLoading = true
        guard let url = URL(string: "https://friend-tracker-backend.vercel.app\(endpoint)") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                guard let httpResponse = response as? HTTPURLResponse, let data = data else {
                    alertMessage = "Network error."
                    showAlert = true
                    return
                }
                
                if httpResponse.statusCode == 200 {
                    myPhoneNumber = inputPhone
                    isAuthenticated = true
                } else {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let detail = json["detail"] as? String {
                        alertMessage = detail
                    } else {
                        alertMessage = "An error occurred."
                    }
                    showAlert = true
                }
            }
        }.resume()
    }
}

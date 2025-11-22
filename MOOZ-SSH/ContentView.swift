import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ConnectionViewModel()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Server Details")) {
                    TextField("Host / IP Address", text: $viewModel.host)
                        .keyboardType(.URL)
                        .autocapitalization(.none)

                    TextField("Port", text: $viewModel.port)
                        .keyboardType(.numberPad)
                }

                Section(header: Text("Authentication")) {
                    TextField("Username", text: $viewModel.username)
                        .autocapitalization(.none)

                    Picker("Auth Type", selection: $viewModel.authType) {
                        ForEach(SSHConfig.AuthType.allCases) { type in
                            Text(type.rawValue.capitalized).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())

                    if viewModel.authType == .password {
                        SecureField("Password", text: $viewModel.password)
                    } else {
                        TextEditor(text: $viewModel.privateKey)
                            .frame(height: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                    }
                }

                Section {
                    Button(action: viewModel.toggleConnection) {
                        HStack {
                            Spacer()
                            Text(viewModel.isConnected ? "Disconnect" : "Connect")
                                .foregroundColor(viewModel.isConnected ? .red : .blue)
                                .fontWeight(.bold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("MOOZ SSH")
        }
    }
}

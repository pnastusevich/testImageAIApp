import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var showActionSheet = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var showPermissionAlert = false
    @State private var permissionAlertMessage = ""
    
    private let permissionService = PermissionService()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Фото профиля")) {
                    HStack {
                        Spacer()
                        Button(action: {
                            showActionSheet = true
                        }) {
                            if let image = viewModel.profileImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 100))
                                    .foregroundColor(.gray)
                            }
                        }
                        Spacer()
                    }
                    .padding()
                }
                
                Section(header: Text("Информация")) {
                    TextField("Имя", text: Binding(
                        get: { viewModel.user.name },
                        set: { viewModel.updateName($0) }
                    ))
                    
                    TextField("Email", text: Binding(
                        get: { viewModel.user.email },
                        set: { viewModel.updateEmail($0) }
                    ))
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                }
                
                Section(header: Text("Цвет темы")) {
                    Picker("Цвет темы", selection: Binding(
                        get: { viewModel.user.themeColor },
                        set: { viewModel.updateThemeColor($0) }
                    )) {
                        ForEach(ThemeColor.allCases, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(color.color)
                                    .frame(width: 20, height: 20)
                                Text(color.displayName)
                            }
                            .tag(color)
                        }
                    }
                }
            }
            .navigationTitle("Профиль")
            .confirmationDialog("Выберите источник", isPresented: $showActionSheet, titleVisibility: .visible) {
                Button("Камера") {
                    checkAndRequestCameraPermission()
                }
                Button("Галерея") {
                    checkAndRequestPhotoLibraryPermission()
                }
                Button("Отмена", role: .cancel) {}
            }
            .alert("Разрешение необходимо", isPresented: $showPermissionAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(permissionAlertMessage)
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(
                    sourceType: imagePickerSourceType,
                    selectedImage: { image in
                        viewModel.updateProfileImage(image)
                    }
                )
            }
            .sheet(isPresented: $showCamera) {
                ImagePicker(
                    sourceType: imagePickerSourceType,
                    selectedImage: { image in
                        viewModel.updateProfileImage(image)
                    }
                )
            }
        }
    }
    
    private func checkAndRequestCameraPermission() {
        let status = permissionService.checkCameraPermission()
        
        switch status {
        case .authorized:
            imagePickerSourceType = .camera
            showCamera = true
        case .notDetermined:
            permissionService.requestCameraPermission { granted in
                if granted {
                    imagePickerSourceType = .camera
                    showCamera = true
                } else {
                    permissionAlertMessage = "Для выбора фото из камеры необходимо предоставить доступ к камере в настройках приложения."
                    showPermissionAlert = true
                }
            }
        case .denied, .restricted:
            permissionAlertMessage = "Для выбора фото из камеры необходимо предоставить доступ к камере в настройках приложения."
            showPermissionAlert = true
        }
    }
    
    private func checkAndRequestPhotoLibraryPermission() {
        let status = permissionService.checkPhotoLibraryPermission()
        
        switch status {
        case .authorized:
            imagePickerSourceType = .photoLibrary
            showImagePicker = true
        case .notDetermined:
            permissionService.requestPhotoLibraryPermission { granted in
                if granted {
                    imagePickerSourceType = .photoLibrary
                    showImagePicker = true
                } else {
                    permissionAlertMessage = "Для выбора фото из галереи необходимо предоставить доступ к фото библиотеке в настройках приложения."
                    showPermissionAlert = true
                }
            }
        case .denied, .restricted:
            permissionAlertMessage = "Для выбора фото из галереи необходимо предоставить доступ к фото библиотеке в настройках приложения."
            showPermissionAlert = true
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let selectedImage: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage(image)
            }
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}


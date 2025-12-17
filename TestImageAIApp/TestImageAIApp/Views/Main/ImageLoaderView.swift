import SwiftUI

struct ImageLoaderView: View {
    @ObservedObject var viewModel: ImageLoaderViewModel
    @State private var showDetail = false
    let onShowPaywall: (() -> Void)?
    
    init(viewModel: ImageLoaderViewModel, onShowPaywall: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onShowPaywall = onShowPaywall
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Button(action: {
                    if !viewModel.canDownload && !viewModel.userDefaultsService.hasActiveSubscription {
                        onShowPaywall?()
                    } else {
                        viewModel.downloadImage()
                    }
                }) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "arrow.down.circle.fill")
                            Text("Загрузить изображение")
                        }
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.canDownload ? Color.blue : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isLoading)
                .padding(.horizontal)
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
                
                if let image = viewModel.currentImage {
                    Button(action: {
                        showDetail = true
                    }) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 300)
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    
                    Button(action: {
                        viewModel.saveCurrentImage()
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("Сохранить")
                        }
                        .font(.system(size: 16))
                        .foregroundColor(.blue)
                        .padding()
                    }
                }
                
                if !viewModel.savedImages.isEmpty {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 10) {
                            ForEach(viewModel.savedImages, id: \.self) { imageId in
                                if let path = viewModel.getImagePath(for: imageId),
                                   let image = viewModel.fileManagerService.loadImage(fromPath: path) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 100, height: 100)
                                        .clipped()
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Загрузка изображений")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showDetail) {
                if let image = viewModel.currentImage {
                    ImageDetailView(image: image)
                }
            }
            .onAppear {
                viewModel.updateDownloadAvailability()
            }
            .onChange(of: viewModel.userDefaultsService.hasActiveSubscription) { oldValue, newValue in
                viewModel.updateDownloadAvailability()
            }
        }
    }
}

struct ImageDetailView: View {
    let image: UIImage
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
            .navigationTitle("Изображение")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        dismiss()
                    }
                }
            }
        }
    }
}


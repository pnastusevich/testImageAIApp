import SwiftUI

struct PaywallView: View {
    @ObservedObject var viewModel: PaywallViewModel
    let onPurchaseComplete: () -> Void
    let onDismiss: (() -> Void)?
    
    init(viewModel: PaywallViewModel, onPurchaseComplete: @escaping () -> Void, onDismiss: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onPurchaseComplete = onPurchaseComplete
        self.onDismiss = onDismiss
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 30) {
                Spacer()
                
                VStack(spacing: 16) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.yellow)
                    
                    Text("Получите полный доступ")
                        .font(.system(size: 32, weight: .bold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                    
                    Text("Неограниченное количество загрузок изображений")
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                VStack(spacing: 16) {
                    SubscriptionOptionView(
                        type: .month,
                        isSelected: viewModel.selectedSubscription == .month
                    ) {
                        viewModel.selectedSubscription = .month
                    }
                    
                    SubscriptionOptionView(
                        type: .year,
                        isSelected: viewModel.selectedSubscription == .year
                    ) {
                        viewModel.selectedSubscription = .year
                    }
                }
                .padding(.horizontal, 24)
                
                Button(action: {
                    viewModel.purchaseSubscription()
                }) {
                    HStack {
                        if viewModel.isPurchasing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Продолжить")
                                .font(.system(size: 18, weight: .semibold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.white)
                    .padding()
                    .background(viewModel.isPurchasing ? Color.gray : Color.blue)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isPurchasing)
                .padding(.horizontal, 24)
                
                if let error = viewModel.purchaseError {
                    Text(error)
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .padding(.horizontal, 24)
                }
                
                Spacer()
            }
            
            if let onDismiss = onDismiss {
                Button(action: {
                    onDismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                        .padding(.trailing, 16)
                }
            }
        }
        .onChange(of: viewModel.purchaseSuccessful) { oldValue, newValue in
            if newValue {
                onPurchaseComplete()
            }
        }
    }
}

struct SubscriptionOptionView: View, Equatable {
    let type: SubscriptionType
    let isSelected: Bool
    let action: () -> Void
    
    private static let selectedBackground = Color.blue.opacity(0.1)
    private static let unselectedBackground = Color.gray.opacity(0.05)
    private static let selectedBorder = Color.blue
    private static let unselectedBorder = Color.gray.opacity(0.3)
    
    static func == (lhs: SubscriptionOptionView, rhs: SubscriptionOptionView) -> Bool {
        lhs.type == rhs.type && lhs.isSelected == rhs.isSelected
    }
    
    var body: some View {
        Button(action: {
            action()
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(type.displayName)
                            .font(.system(size: 20, weight: .semibold))
                        
                        if let discount = type.discount {
                            Text(discount)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green)
                                .cornerRadius(6)
                        }
                    }
                    
                    Text(type.price)
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .blue : .gray)
            }
            .padding()
            .background(isSelected ? Self.selectedBackground : Self.unselectedBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Self.selectedBorder : Self.unselectedBorder, lineWidth: isSelected ? 2 : 1)
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .contentShape(Rectangle())
    }
}


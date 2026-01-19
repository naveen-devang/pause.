import SwiftUI
import SwiftData
import Combine

struct WaitingView: View {
    @Bindable var item: ImpulseItem
    @Environment(\.dismiss) var dismiss
    @State private var now = Date()
    @State private var showCancelSheet = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var progress: Double {
        // Recalculate based on 'now' to ensure animation updates
        let elapsed = now.timeIntervalSince(item.startedAt)
        return min(max(elapsed / item.waitDuration, 0), 1)
    }
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            VStack {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: item.icon)
                        .font(.system(size: 60))
                        .foregroundStyle(Theme.mainGradient)
                        .symbolRenderingMode(.hierarchical)
                        // Gentle float animation logic could go here too
                    
                    Text(item.name.isEmpty ? "Impulse" : item.name)
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(Theme.primaryText)
                }
                // Padding removed to reduce gap
                
                Text(item.price.formatted(.currency(code: item.currencyCode)))
                    .font(.title3)
                    .foregroundColor(Theme.secondaryText)
                
                Spacer()
                
                // Hourglass
                // Hourglass / Timer
                if !item.isReady {
                    LiquidTimerView(item: item, now: now)
                        .frame(width: 250, height: 250)
                } else {
                    // Ready State Art
                    Image(systemName: "star.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100)
                        .foregroundColor(Theme.Colors.lavender)
                        .shadow(color: Theme.Colors.lavender.opacity(0.5), radius: 20)
                }
                
                Spacer()
                
                // Text
                if !item.isReady {
                    VStack(spacing: 8) {
                        Text("You wanted this yesterday.")
                            .font(.body.weight(.medium))
                        Text("Let's see about tomorrow.")
                            .font(.body.italic())
                            .foregroundColor(Theme.secondaryText)
                    }
                    .multilineTextAlignment(.center)
                    .opacity(0.8)
                    .padding(.bottom, 40)
                    
                    // Waiting Buttons
                    VStack(spacing: 16) {
                        Button(action: { showCancelSheet = true }) {
                            Text("Cancel Desire")
                                .foregroundColor(Theme.Colors.dangerRed)
                                .font(.subheadline.weight(.medium))
                        }
                        
                        Button(action: {}) {
                            Text("I Still Want It")
                                .foregroundColor(Theme.secondaryText.opacity(0.5))
                                .font(.subheadline.weight(.medium))
                        }
                        .disabled(true)
                    }
                    .padding(.bottom)
                    
                } else {
                    // Ready State
                    VStack(spacing: 24) {
                        VStack(spacing: 8) {
                            Text("You waited.")
                                .font(.headline)
                            Text("Do you still want it?")
                                .font(.subheadline)
                                .foregroundColor(Theme.secondaryText)
                        }
                        
                        PrimaryButton("Buy Guilt-Free") {
                            // Mark purchased
                            item.status = .purchased
                            NotificationManager.shared.cancelNotifications(for: item)
                            Haptics.success()
                            dismiss()
                        }
                        
                        Button(action: {
                            // Don't buy -> Money Saved
                            // Show sheet for reason? Or just mark skipped?
                            // User workflow: "Don't Buy -> adds to Money Saved"
                            // Maybe ask reason here too?
                            showCancelSheet = true
                        }) {
                            Text("Don't Buy")
                                .font(.headline)
                                .foregroundColor(Theme.Colors.successGreen) // Positive action to not buy
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Theme.Colors.cardBackground)
                                .cornerRadius(16)
                                .shadow(color: Color.black.opacity(0.05), radius: 10)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .padding()
        }
        .onReceive(timer) { input in
            now = input
        }
        .sheet(isPresented: $showCancelSheet) {
            CancelDesireView(item: item, onCancel: {
                dismiss() // This dismisses WaitingView
            })
            .presentationDetents([.fraction(0.5)])
        }
    }
}

struct CancelDesireView: View {
    @Bindable var item: ImpulseItem
    @Environment(\.dismiss) var dismiss
    var onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Why are you letting it go?")
                .font(.headline)
            
            VStack(spacing: 12) {
                ForEach(ImpulseItem.SkippedReason.allCases, id: \.self) { reason in
                    Button(action: {
                        item.skippedReason = reason
                        item.status = .skipped
                        
                        NotificationManager.shared.cancelNotifications(for: item)
                        Haptics.success()
                        dismiss() // Dismisses the Sheet
                        
                        // Small delay to allow sheet to animate out before popping view?
                        // Or just call it immediately.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            onCancel() // Dismisses the WaitingView
                        }
                    }) {
                        Text(reason.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.Colors.cardBackground)
                            .foregroundColor(Theme.primaryText)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Theme.primaryText.opacity(0.1), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                }
            }
        }
        .padding()
    }
}

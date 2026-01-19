import SwiftUI
import SwiftData
import Combine

struct ContentView: View {
    @State private var showAddSheet = false
    @State private var selectedTab = 0
    @State private var previousTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                TimersListView(showAddSheet: $showAddSheet)
            }
            .tabItem {
                Image(systemName: "hourglass")
                Text("Wait")
            }
            .tag(0)
            
            // Middle "Add" Button Placeholder
            Text("")
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 40)) // Attempt to make it larger? Tab bar ignores this mostly.
                    Text("Add")
                }
                .tag(1)
            
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Image(systemName: "leaf")
                Text("Saved")
            }
            .tag(2)
        }
        .accentColor(Theme.primaryText)
        .onChange(of: selectedTab) { oldValue, newValue in
            if newValue == 1 {
                // User tapped "Add"
                showAddSheet = true
                
                // Revert to previous tab instantly
                // We use a slight delay or just set it back?
                // Setting it back immediately usually works better for "Button" feel
                DispatchQueue.main.async {
                    selectedTab = oldValue
                }
            } else {
                previousTab = newValue
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddItemView()
                .presentationDetents([.large]) // Or medium?
        }
    }
}

struct TimersListView: View {
    @Binding var showAddSheet: Bool
    @Query(filter: #Predicate<ImpulseItem> { $0.statusRaw == "Waiting" || $0.statusRaw == "Ready" }, sort: \.createdAt, order: .reverse) var items: [ImpulseItem]
    
    // Timer for updating the list cells UI
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var now = Date()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Waiting List")
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(Theme.primaryText)
                        .padding(.top)
                    
                    LazyVStack(spacing: 16) {
                        ForEach(items) { item in
                            NavigationLink(destination: WaitingView(item: item)) {
                                ImpulseRow(item: item, now: now)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            
            if items.isEmpty {
                VStack(spacing: 20) {
                    Spacer()
                    Image(systemName: "wind")
                        .font(.system(size: 60))
                        .foregroundColor(Theme.Colors.sand)
                    
                    Text("No impulses yet.")
                        .font(.headline)
                        .foregroundColor(Theme.secondaryText)
                    
                    Text("Want something? Add it here.\nWe'll see if you still want it later.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(Theme.secondaryText)
                        .opacity(0.8)
                        .padding(.horizontal, 40)
                    
                    Button(action: { showAddSheet = true }) {
                        Text("Add Impulse")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(Theme.Colors.sand) // Or a stronger color?
                            .background(Theme.primaryText)
                            .cornerRadius(20)
                    }
                    .padding(.top)
                    
                    Spacer()
                }
            }
        }
        // Force update of cells
        .onReceive(timer) { input in
            now = input
        }
    }
}

struct ImpulseRow: View {
    let item: ImpulseItem
    let now: Date
    
    var body: some View {
        HStack {
            // Icon / Progress Status
            ZStack {
                Circle()
                    .stroke(Theme.Colors.sand.opacity(0.3), lineWidth: 4)
                    .frame(width: 50, height: 50)
                
                // The Icon
                Image(systemName: item.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(Theme.mainGradient)
                    .symbolRenderingMode(.hierarchical)
                
                if !item.isReady {
                    Circle()
                        .trim(from: 0, to: item.progress)
                        .stroke(Theme.Colors.peach, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 50, height: 50)
                        .rotationEffect(.degrees(-90))
                } else {
                    Circle()
                        .stroke(Theme.Colors.successGreen, lineWidth: 4)
                        .frame(width: 50, height: 50)
                }
            }
            .padding(.trailing, 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name.isEmpty ? "Impulse" : item.name)
                    .font(.headline)
                    .foregroundColor(Theme.primaryText)
                
                if item.isReady {
                    Text("Ready to decide")
                        .font(.caption)
                        .foregroundColor(Theme.Colors.successGreen)
                        .fontWeight(.bold)
                } else {
                    Text(remainingString)
                        .font(.caption)
                        .foregroundColor(Theme.secondaryText)
                        .monospacedDigit()
                }
            }
            
            Spacer()
            
            Text(item.price.formatted(.currency(code: item.currencyCode)))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Theme.primaryText)
        }
        .padding()
        .background(Theme.Colors.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }
    
    var remainingString: String {
        let remaining = item.timeRemaining
        if remaining <= 0 { return "0s" }
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: remaining) ?? ""
    }
}

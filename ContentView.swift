import SwiftUI

class KaspaViewModel1: ObservableObject {
    @Published var price: Double? = 0.0
    @Published var change24h: Double? = 0.0
    @Published var selectedPeriod: Int = 7
    @Published var periodChangeFormatted: String = ""
    @Published var periodChangeColor: Color = .green
    @Published var historicalPrices: [Double] = []
    @Published var walletAddress: String = ""
    @Published var walletBalanceUSD: Double? = 0.0
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false

    init() {
        fetchInitialData()
    }

    // Fetch data and update the properties
    func loadData() {
        price = 19872.34
        change24h = -1.2
        historicalPrices = [20000.0, 19500.0, 19600.0]
        errorMessage = nil
        isLoading = false
    }

    func loadHistoricalData() {
        // Mock data fetching
        historicalPrices = Array((1...30).map { _ in Double.random(in: 17000.0...22000.0) })
    }

    func loadWalletData() {
        // Mock data fetching
        walletBalanceUSD = price != nil && change24h != nil ? 5500.0 : nil
    }
    
    func fetchInitialData() {
        loadData()
        loadHistoricalData()
        loadWalletData()
    }
}

struct ContentView: View {
    @StateObject private var viewModel = KaspaViewModel1()

    @State private var tempWalletAddress: String = ""

    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Your existing code ...
                    
                    // Picker for historical period
                    Picker("Período", selection: $viewModel.selectedPeriod) {
                        Text("7 dias").tag(7)
                        Text("30 dias").tag(30)
                        Text("90 dias").tag(90)
                        Text("1 ano").tag(365)
                    }
                    .pickerStyle(.segmented)

                    PriceChartView(data: viewModel.historicalPrices.enumerated().map { index, price in
                        let totalPoints = max(viewModel.historicalPrices.count - 1, 1)
                        let secondsPerPoint = Double(viewModel.selectedPeriod * 24 * 60 * 60) / Double(totalPoints)
                        let timestamp = Date().addingTimeInterval(-Double(totalPoints - index) * secondsPerPoint)
                        return PricePoint(timestamp: timestamp, price: price)
                    })
                }
                .padding()
            }
            .navigationTitle("Kaspa Monitor")
            .refreshable {
                reloadAll()
            }
            .onReceive(timer) { _ in
                reloadAll()
            }
        }
        .onAppear {
            reloadAll()
        }
        .onChange(of: viewModel.selectedPeriod) { _ in
            viewModel.loadHistoricalData()
        }
    }

    // MARK: - Helper
    private func reloadAll() {
        viewModel.loadData()
        
       viewModel.loadHistoricalData()
        
        viewModel.loadWalletData()
    }
}

#Preview {
    ContentView()
}

import SwiftUI

@main
struct CounterApp: App {
    @State private var store = CounterStore()

    var body: some Scene {
        WindowGroup {
            CounterListView()
                .environment(store)
        }
    }
}

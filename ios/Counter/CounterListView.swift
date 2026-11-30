import SwiftUI

struct CounterListView: View {
    @Environment(CounterStore.self) private var store
    @State private var path: [Counter.ID] = []
    @State private var isAdding = false
    @State private var newName = ""

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(store.counters) { counter in
                    NavigationLink(value: counter.id) {
                        HStack {
                            Text(counter.name)
                                .lineLimit(1)
                            Spacer()
                            Text(counter.value, format: .number)
                                .font(.title3.monospacedDigit().weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: store.delete)
                .onMove(perform: store.move)
            }
            .overlay {
                if store.counters.isEmpty {
                    ContentUnavailableView(
                        "No Counters",
                        systemImage: "plus.circle",
                        description: Text("Tap + to add a counter.")
                    )
                }
            }
            .navigationTitle("Counters")
            .navigationDestination(for: Counter.ID.self) { id in
                CounterDetailView(counterID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newName = ""
                        isAdding = true
                    } label: {
                        Label("Add Counter", systemImage: "plus")
                    }
                }
            }
            .alert("New Counter", isPresented: $isAdding) {
                TextField("Name", text: $newName)
                Button("Cancel", role: .cancel) {}
                Button("Add") {
                    let counter = store.add(name: newName)
                    path.append(counter.id)
                }
            }
        }
    }
}

#Preview {
    CounterListView()
        .environment(CounterStore(defaults: UserDefaults(suiteName: "preview")!))
}

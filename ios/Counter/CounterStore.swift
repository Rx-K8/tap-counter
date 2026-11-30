import Foundation
import Observation

struct Counter: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var value: Int = 0
    var step: Int = 1
}

/// Holds all counters and persists them to UserDefaults as JSON.
@MainActor
@Observable
final class CounterStore {
    static let availableSteps = [1, 5, 10]

    private(set) var counters: [Counter] = []

    private let defaults: UserDefaults
    private let storageKey = "counters.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
        if counters.isEmpty {
            counters = [Counter(name: String(localized: "Counter"))]
            save()
        }
    }

    func counter(id: Counter.ID) -> Counter? {
        counters.first { $0.id == id }
    }

    @discardableResult
    func add(name: String) -> Counter {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let counter = Counter(name: trimmed.isEmpty ? String(localized: "Counter") : trimmed)
        counters.append(counter)
        save()
        return counter
    }

    func delete(at offsets: IndexSet) {
        counters.remove(atOffsets: offsets)
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        counters.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func increment(_ id: Counter.ID) {
        update(id) { $0.value += $0.step }
    }

    /// Decrements by the counter's step, never going below zero.
    func decrement(_ id: Counter.ID) {
        update(id) { $0.value = max(0, $0.value - $0.step) }
    }

    func reset(_ id: Counter.ID) {
        update(id) { $0.value = 0 }
    }

    func rename(_ id: Counter.ID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        update(id) { $0.name = trimmed }
    }

    func setStep(_ id: Counter.ID, to step: Int) {
        guard step > 0 else { return }
        update(id) { $0.step = step }
    }

    private func update(_ id: Counter.ID, _ change: (inout Counter) -> Void) {
        guard let index = counters.firstIndex(where: { $0.id == id }) else { return }
        change(&counters[index])
        save()
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Counter].self, from: data) else { return }
        counters = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(counters) else { return }
        defaults.set(data, forKey: storageKey)
    }
}

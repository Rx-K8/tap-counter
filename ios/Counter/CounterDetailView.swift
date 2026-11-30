import SwiftUI

struct CounterDetailView: View {
    let counterID: Counter.ID

    @Environment(CounterStore.self) private var store
    @State private var isConfirmingReset = false
    @State private var isEditing = false

    var body: some View {
        if let counter = store.counter(id: counterID) {
            content(for: counter)
        } else {
            ContentUnavailableView("No Counters", systemImage: "questionmark.circle")
        }
    }

    private func content(for counter: Counter) -> some View {
        VStack(spacing: 24) {
            Button {
                store.increment(counter.id)
            } label: {
                VStack(spacing: 8) {
                    Text(counter.value, format: .number)
                        .font(.system(size: 96, weight: .bold, design: .rounded).monospacedDigit())
                        .minimumScaleFactor(0.3)
                        .lineLimit(1)
                        .contentTransition(.numericText(value: Double(counter.value)))
                    Text("Tap to count")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.tint, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel(Text("Increase by \(counter.step)"))
            .accessibilityValue(Text(counter.value, format: .number))

            HStack(spacing: 16) {
                Button {
                    store.decrement(counter.id)
                } label: {
                    Label("Decrease", systemImage: "minus")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .disabled(counter.value == 0)

                Button(role: .destructive) {
                    isConfirmingReset = true
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .disabled(counter.value == 0)
                .confirmationDialog("Reset this counter?", isPresented: $isConfirmingReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive) { store.reset(counter.id) }
                    Button("Cancel", role: .cancel) {}
                }
            }
            .font(.headline)
            .controlSize(.large)
        }
        .padding()
        .animation(.snappy, value: counter.value)
        .sensoryFeedback(.increase, trigger: counter.value) { old, new in new > old }
        .sensoryFeedback(.decrease, trigger: counter.value) { old, new in new < old && new != 0 }
        .sensoryFeedback(.warning, trigger: counter.value) { old, new in old != 0 && new == 0 }
        .navigationTitle(counter.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { isEditing = true }
            }
        }
        .sheet(isPresented: $isEditing) {
            CounterEditView(counter: counter)
        }
    }
}

private struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

private struct CounterEditView: View {
    let counter: Counter

    @Environment(CounterStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var step: Int

    init(counter: Counter) {
        self.counter = counter
        _name = State(initialValue: counter.name)
        _step = State(initialValue: counter.step)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $name)
                }
                Section("Step") {
                    Picker("Step", selection: $step) {
                        ForEach(CounterStore.availableSteps, id: \.self) { value in
                            Text("+\(value)").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Edit Counter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.rename(counter.id, to: name)
                        store.setStep(counter.id, to: step)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

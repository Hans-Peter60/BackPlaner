import BakePlannerCore
import SkipKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Changes a recipe — or starts a new one — as a whole: its details, the
/// components with their ingredients, and the steps. On saving, weights,
/// step times and the preparation time are worked out again the way the
/// iOS app does (RecipeExportData.recalculated).
struct RecipeEditor: View {
    /// The recipe as it was, or nil for a new one.
    let original: StoredRecipe?
    /// A new recipe's content to start from — an imported one — with what
    /// the editor does not show (picture, link) kept on saving.
    let template: RecipeExportData?
    /// Shown above the form: what the import says about its result.
    let notice: Text?
    let onSave: (StoredRecipe?, RecipeExportData) -> Void
    @State var draft: RecipeEditorDraft
    @Environment(\.colorScheme) var colorScheme
    @State var picksImage = false
    @State var takesPhoto = false
    @State var pickedImageURL: URL?
    @State var pickedImageName: String?
    @State var pickedImageType: String?
    @Environment(\.dismiss) var dismiss

    /// True when the template is a published recipe being changed, so the
    /// title says "Bearbeiten" although there is no stored original.
    let editsPublished: Bool

    init(original: StoredRecipe?, template: RecipeExportData? = nil, notice: Text? = nil, editsPublished: Bool = false,
         onSave: @escaping (StoredRecipe?, RecipeExportData) -> Void) {
        self.original = original
        self.template = original == nil ? template : nil
        self.notice = notice
        self.editsPublished = editsPublished
        self.onSave = onSave
        _draft = State(initialValue: RecipeEditorDraft(original?.content ?? template))
    }

    var body: some View {
        Form {
            if let notice {
                Section {
                    notice
                        .font(AppFont.caption)
                }
            }

            Section {
                TextField("Rezeptname", text: $draft.name)
            } header: {
                Text("Name")
            }

            // The picture, as the iPhone's form has it; picked through the
            // system's file chooser like in the recipe view.
            Section {
                if let image = draft.image {
                    EditorPicture(data: image)
                }
                HStack(spacing: 16) {
                    Button(draft.image == nil ? LocalizedStringKey("Bild hinzufügen") : LocalizedStringKey("Bild ändern")) {
                        picksImage = true
                    }
                    Button("Kamera") {
                        takesPhoto = true
                    }
                    if draft.image != nil {
                        Button("Bild entfernen", role: .destructive) {
                            draft.image = nil
                        }
                    }
                }
            } header: {
                Text("Rezeptbild")
            }

            Section {
                TextField("Beschreibung", text: $draft.summary, axis: .vertical)
            } header: {
                Text("Beschreibung")
            }

            Section {
                // Five stars to tap, as the iPhone's RatingStarsView; the
                // star tapped again takes the rating back.
                HStack(spacing: 6) {
                    ForEach(1..<6, id: \.self) { number in
                        Button {
                            draft.rating = draft.rating == number ? number - 1 : number
                        } label: {
                            // SkipUI has no star symbols; the characters do.
                            Text(verbatim: number <= draft.rating ? "★" : "☆")
                                .font(AppFont.title2)
                                .foregroundStyle(number <= draft.rating
                                                 ? Palette.accentText(colorScheme) : Palette.subtitle(colorScheme))
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(Text(verbatim: "\(number)"))
                    }
                }
                TextField("Tags, durch Komma getrennt", text: $draft.tags)
            } header: {
                Text("Bewertung")
            }

            Section {
                Toggle(draft.isStarter ? LocalizedStringKey("Regelmäßig auffrischen") : LocalizedStringKey("Regelmäßig planen"),
                       isOn: Binding(get: { draft.recurrenceIntervalDays > 0 },
                                     set: { draft.recurrenceIntervalDays = $0 ? max(draft.recurrenceIntervalDays, 5) : 0 }))
                .disabled(!BakePro.shared.isUnlocked(.recurringPlans))
                if draft.recurrenceIntervalDays > 0 {
                    Stepper(value: $draft.recurrenceIntervalDays, in: 1...60) {
                        Text("alle \(draft.recurrenceIntervalDays) Tage")
                    }
                    .disabled(!BakePro.shared.isUnlocked(.recurringPlans))
                }
            } footer: {
                if !BakePro.shared.isUnlocked(.recurringPlans) {
                    Text(String(localized: "Wiederkehrende Backpläne gehören zu BakePlanner Pro.", bundle: .module))
                }
            }

            // Components, ingredients and steps are bound by id, not by
            // position: Compose redraws the fields of a removed row once
            // more, and a binding to its old index crashed with "Index out of
            // range". Swipe-to-delete does not reach rows of a nested ForEach
            // on Android, so each ingredient has its own delete button. The
            // changes themselves are RecipeEditorDraft's, covered by tests.
            ForEach(draft.components) { component in
                Section {
                    TextField("Komponente", text: componentName(component.id))
                    ForEach(component.ingredients) { ingredient in
                        let binding = ingredientBinding(ingredient.id, in: component.id)
                        HStack {
                            TextField("Menge", text: binding.amount)
                                .frame(width: 72)
                                .foregroundStyle(ingredient.isValid ? Color.primary : Color.red)
                            TextField("Einheit", text: binding.unit)
                                .frame(width: 72)
                            TextField("Zutat", text: binding.name)
                            Button(role: .destructive) {
                                draft.removeIngredient(ingredient.id, from: component.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(Text("Zutat entfernen"))
                        }
                    }
                    Button("Zutat hinzufügen") {
                        draft.addIngredient(to: component.id)
                    }
                    Button("Komponente entfernen", role: .destructive) {
                        draft.removeComponent(component.id)
                    }
                } header: {
                    Text("Komponente")
                }
            }

            Section {
                Button("Komponente hinzufügen") {
                    draft.addComponent()
                }
            }

            Section {
                ForEach(draft.steps) { step in
                    let binding = stepBinding(step.id)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .top, spacing: 8) {
                            // The step's number, editable as on the iPhone:
                            // 3.1 is a sub-step of 3 (a fold during the rest).
                            TextField("Nr.", text: binding.numberText)
                                .keyboardType(.decimalPad)
                                .frame(width: 64)
                                .foregroundStyle(step.step == nil ? Color.red : Color.primary)
                            TextField("Schritt", text: binding.text, axis: .vertical)
                        }
                        HStack {
                            Text("Minuten")
                            TextField("Dauer", text: binding.minutes)
                                .foregroundStyle(step.hasValidDuration ? Color.primary : Color.red)
                        }
                        // The step's time window, as on the iPhone: how
                        // short and how long it may take; both empty for a
                        // fixed duration. Not for an oven step.
                        if step.showsWindow {
                            HStack {
                                Text("Zeitfenster")
                                TextField("Mindestens", text: binding.minimumText)
                                    .foregroundStyle(step.hasValidWindow ? Color.primary : Color.red)
                                TextField("Höchstens", text: binding.maximumText)
                                    .foregroundStyle(step.hasValidWindow ? Color.primary : Color.red)
                            }
                        }
                        // The oven's settings as fields, as on the iPhone:
                        // the plan takes them before the wording. Only for a
                        // step that bakes, preheats or names an oven temperature.
                        if step.isOvenStep {
                            HStack {
                                Text("Ofen")
                                TextField("°C", text: binding.ovenTemperatureText)
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(step.hasValidOven ? Color.primary : Color.red)
                                TextField("Fallend auf", text: binding.ovenFallingText)
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(step.hasValidOven ? Color.primary : Color.red)
                            }
                            Picker("Schwaden", selection: binding.steamChoice) {
                                Text("Nicht angegeben").tag(0)
                                Text("Mit Schwaden").tag(1)
                                Text("Ohne Schwaden").tag(2)
                            }
                        }
                    }
                }
                .onDelete { offsets in
                    let ids = offsets.compactMap { draft.steps.indices.contains($0) ? draft.steps[$0].id : nil }
                    ids.forEach { draft.removeStep($0) }
                }
                HStack(spacing: 16) {
                    Button("Schritt hinzufügen") {
                        draft.addStep()
                    }
                    Button("Unterschritt hinzufügen") {
                        draft.addSubStep()
                    }
                    .disabled(draft.steps.isEmpty)
                }
            } header: {
                Text("Verarbeitungsschritte")
            }
        }
        .navigationTitle(original == nil && !editsPublished ? LocalizedStringKey("Neues Rezept") : LocalizedStringKey("Bearbeiten"))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Speichern") {
                    onSave(original, draft.content(keeping: original?.content ?? template))
                    dismiss()
                }
                .disabled(!draft.canSave)
            }
        }
        .withDocumentPicker(isPresented: $picksImage,
                            allowedContentTypes: [.image],
                            selectedDocumentURL: $pickedImageURL,
                            selectedFilename: $pickedImageName,
                            selectedFileMimeType: $pickedImageType)
        .onChange(of: pickedImageURL) { _, url in
            guard let url else { return }
            pickedImageURL = nil
            // A file that is no picture leaves the picture as it is.
            Task {
                if let data = await RecipeDetailView.pictureDataInBackground(at: url) {
                    draft.image = data
                }
            }
        }
        .cameraPicker(isPresented: $takesPhoto) { data in
            draft.image = data
        }
    }

    private func componentName(_ id: UUID) -> Binding<String> {
        Binding(get: { draft.component(id)?.name ?? "" },
                set: { name in draft.updateComponent(id) { $0.name = name } })
    }

    /// The ingredient looked up by id on every read and write, so a field of
    /// a row that was just removed reads a blank draft instead of crashing.
    private func ingredientBinding(_ id: UUID, in componentID: UUID) -> Binding<RecipeEditorDraft.Ingredient> {
        Binding(get: { draft.ingredient(id, in: componentID) ?? RecipeEditorDraft.Ingredient() },
                set: { ingredient in draft.updateIngredient(id, in: componentID) { $0 = ingredient } })
    }

    /// The step looked up by id, as the ingredients are.
    private func stepBinding(_ id: UUID) -> Binding<RecipeEditorDraft.Step> {
        Binding(get: { draft.step(id) ?? RecipeEditorDraft.Step(step: 0) },
                set: { step in draft.updateStep(id) { $0 = step } })
    }
}

/// The draft's picture as a small preview in the form.
struct EditorPicture: View {
    let data: Data

    var body: some View {
        #if canImport(UIKit) || os(Android)
        if let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        #endif
    }
}

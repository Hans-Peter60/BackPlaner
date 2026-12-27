import BakePlannerCore
import SkipKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// One recipe: its picture, the dough yield, the components with their
/// ingredients, the total ingredients and the steps — at the amount chosen
/// here. The lines come from RecipePrintData, the same preparation the iOS
/// app prints from, so units and fractions read alike on both platforms.
struct RecipeDetailView: View {
    let model: AppModel
    let recipeID: String
    @State var recipe: StoredRecipe?
    /// The factor on the recipe as stored: 1 is the recipe, 2 twice as much.
    @State var scale = 1.0
    @State var isEditing = false
    @State var picksImage = false
    @State var takesPhoto = false
    @State var recipeToExport: [String]?
    @State var pickedImageURL: URL?
    @State var pickedImageName: String?
    @State var pickedImageType: String?
    @State var addsToShoppingList = false
    @State var plans = false
    /// The tapped flour or starter line. Kept apart from the sheets'
    /// visibility, as the dialogs' data is.
    @State var lineRequest: IngredientLineRequest?
    @State var substitutesFlour = false
    @State var adjustsStarter = false
    /// The adjusted copy to open once its sheet has gone.
    @State var keptRecipeID: String?
    @State var opensKeptRecipe = false
    @State var createsVariant = false
    @State var swapsLeavening = false
    /// Publishing: the terms first (once), then the question, then the
    /// upload; what came of it in an alert. Kept apart from the alerts'
    /// visibility, as the dialogs' data is.
    @State var showsTerms = false
    @State var confirmsPublishing = false
    @State var isPublishing = false
    @State var publishFailure: String?
    @State var showsPublishOutcome = false
    @State var needsSignIn = false
    @State var needsImage = false
    @State var sharingFailed = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            WarmBackdrop()
                .ignoresSafeArea()

            if let recipe {
                content(of: recipe)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(recipe?.content.name ?? "")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Bearbeiten") {
                    isEditing = true
                }
                .disabled(recipe == nil)
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        proGated(.recipeSharing) { recipeToExport = [recipeID] }
                    } label: {
                        Label(BakePro.shared.title(String(localized: "Rezept sichern", bundle: .module), for: .recipeSharing),
                              systemImage: "square.and.arrow.up")
                    }
                    // The page at the amount shown, as the iPhone shares it.
                    if let recipe {
                        Button(BakePro.shared.title(String(localized: "Rezept teilen", bundle: .module), for: .pdfExport)) {
                            guard BakePro.shared.isUnlocked(.pdfExport) else {
                                BakePro.shared.offer(.pdfExport)
                                return
                            }
                            sharingFailed = !RecipePDFSharing.share(
                                RecipePrintData(data: recipe.content, scale: scale, bakersPercentages: model.showsBakersPercentages,
                                completeTotals: model.showsCompleteTotalIngredients))
                        }
                    }
                    // Publishing wants an account of one's own and a picture;
                    // a recipe that is public already is not offered again.
                    if let recipe, model.canPublish(recipe) {
                        Button("Veröffentlichen") {
                            beginPublishing(recipe)
                        }
                        .disabled(isPublishing)
                    }
                    Button("Variante anlegen") {
                        createsVariant = true
                    }
                    // Sourdough for yeast or the other way round, as a variant.
                    if let recipe, !StarterRecipe.isStarterFeeding(recipe.content) {
                        Button("Triebmittel tauschen") {
                            swapsLeavening = true
                        }
                    }
                } label: {
                    Label("Weitere Aktionen", systemImage: "ellipsis")
                }
                .disabled(recipe == nil)
            }
        }
        .appSheet(isPresented: $showsTerms) {
            NavigationStack {
                TermsView {
                    model.hasAcceptedTerms = true
                    // The question follows once the sheet has gone.
                    Task {
                        try? await Task.sleep(for: .milliseconds(400))
                        confirmsPublishing = true
                    }
                }
            }
        }
        .alert("Rezept veröffentlichen?", isPresented: $confirmsPublishing) {
            Button("Öffentlich speichern") {
                Task { await publish() }
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Das Rezept wird für alle Nutzer sichtbar. Als Autor kannst Du es später in der Rezept-Datenbank bearbeiten oder löschen.")
        }
        .alert(publishFailure == nil ? LocalizedStringKey("Rezept wurde gespeichert") : LocalizedStringKey("Upload fehlgeschlagen"),
               isPresented: $showsPublishOutcome) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            if let publishFailure {
                Text(verbatim: publishFailure)
            } else {
                Text("Das Rezept ist jetzt für alle Nutzer in der Rezept-Datenbank sichtbar.")
            }
        }
        .alert("Anmeldung nötig", isPresented: $needsSignIn) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text("Zum Veröffentlichen melde Dich in den Einstellungen unter „Konto“ mit Apple an. So gehört das Rezept Dir auf allen Geräten.")
        }
        .alert("Teilen fehlgeschlagen", isPresented: $sharingFailed) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        }
        .alert("Bild erforderlich", isPresented: $needsImage) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text("Das Rezept kann nicht gespeichert werden. Bitte füge zuerst ein Rezeptbild hinzu.")
        }
        .recipeFileExporter(model: model, recipeIDs: $recipeToExport, fileName: recipe?.content.name ?? "Rezept",
                            includesBakeHistory: false)
        .appSheet(isPresented: $isEditing) {
            if let recipe {
                NavigationStack {
                    RecipeEditor(original: recipe) { _, content in
                        var edited = recipe
                        edited.content = content
                        // `update` leaves the picture alone; a changed one
                        // goes through setImage.
                        if model.save(edited) {
                            if content.image != recipe.content.image {
                                model.setImage(content.image, forRecipe: recipeID)
                            }
                            self.recipe = model.recipe(id: recipeID)
                        }
                    }
                }
            }
        }
        .appSheet(isPresented: $plans) {
            if let recipe {
                NavigationStack {
                    PlanView(model: model, recipe: recipe, scale: scale)
                }
            }
        }
        .appSheet(isPresented: $addsToShoppingList) {
            NavigationStack {
                AddToShoppingListView(model: model, source: .own(recipeID), scale: scale)
            }
        }
        .appSheet(isPresented: $substitutesFlour) {
            if let lineRequest {
                NavigationStack {
                    FlourSubstitutionSheet(model: model, request: lineRequest, onKept: showKept)
                }
            }
        }
        .appSheet(isPresented: $adjustsStarter) {
            if let lineRequest {
                NavigationStack {
                    StarterYieldSheet(model: model, request: lineRequest, onKept: showKept)
                }
            }
        }
        // The new copy opens as the next page, as on the iPhone.
        .navigationDestination(isPresented: $opensKeptRecipe) {
            RecipeDetailView(model: model, recipeID: keptRecipeID ?? recipeID)
        }
        .appSheet(isPresented: $swapsLeavening) {
            if let recipe {
                NavigationStack {
                    LeaveningSwapSheet(model: model, recipe: recipe, onKept: showKept)
                }
            }
        }
        // A new variant by hand: the note first, then the copy opens on top
        // of this page, ready for "Bearbeiten".
        .appSheet(isPresented: $createsVariant) {
            if let recipe {
                NavigationStack {
                    NewVariantSheet(model: model, origin: recipe) { variant in
                        showKept(variant)
                    }
                }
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
            // A file that is no picture leaves the recipe's picture as it is.
            Task {
                guard let data = await Self.pictureDataInBackground(at: url) else { return }
                changeImage(to: data)
            }
        }
        .cameraPicker(isPresented: $takesPhoto) { data in
            changeImage(to: data)
        }
        .task {
            recipe = model.recipe(id: recipeID)
        }
    }

    /// After a flour or starter adjustment: a changed copy on screen is
    /// reloaded, a new copy opened once the sheet has gone.
    private func showKept(_ kept: StoredRecipe) {
        if kept.id == recipeID {
            recipe = model.recipe(id: recipeID)
            return
        }
        keptRecipeID = kept.id
        Task {
            try? await Task.sleep(for: .milliseconds(400))
            opensKeptRecipe = true
        }
    }

    private func content(of recipe: StoredRecipe) -> some View {
        let page = RecipePrintData(data: recipe.content, scale: scale, bakersPercentages: model.showsBakersPercentages,
                                completeTotals: model.showsCompleteTotalIngredients)
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // The total ingredients above everything else, when the
                // settings ask for them first.
                if model.showsTotalIngredientsFirst {
                    TotalIngredientsCard(page: page)
                }
                RecipePicture(data: recipe.content.image)

                if isPublishing {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Rezept wird hochgeladen …")
                    }
                    .font(AppFont.subheadline)
                } else if !model.canPublish(recipe) {
                    // Public already: the word stands where the public
                    // recipe's view says "Öffentlich".
                    Text("Veröffentlicht")
                        .font(AppFont.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    Button(recipe.content.image == nil ? LocalizedStringKey("Bild hinzufügen") : LocalizedStringKey("Bild ändern")) {
                        picksImage = true
                    }
                    Button("Kamera") {
                        takesPhoto = true
                    }
                    if recipe.content.image != nil {
                        Button("Bild entfernen", role: .destructive) {
                            changeImage(to: nil)
                        }
                    }
                }
                .font(AppFont.subheadline)

                // Description, amount and the facts on one card, as the
                // iPhone's Details tab has them.
                VStack(alignment: .leading, spacing: 10) {
                    if !page.summary.isEmpty {
                        Text(verbatim: page.summary)
                            .font(AppFont.body)
                    }
                    RecipeLinkRow(urlLink: recipe.content.urlLink)
                    VStack(alignment: .leading, spacing: 6) {
                        AmountControl(scale: $scale, baseWeight: recipe.content.totalWeight, suggestedDoughType: DoughWeightFromTin.doughType(for: DoughComposition.components(of: recipe.content)))
                        Text("Gesamtgewicht: \(String(page.totalWeight)) g")
                        if !page.prepTime.isEmpty {
                            Text("Bearbeitungsdauer: \(page.prepTime)")
                        }
                        DoughYieldRow(content: recipe.content)
                        if recipe.content.recurrenceIntervalDays > 0 {
                            Self.nextRhythmText(date: model.nextRhythmStart(of: recipe),
                                                isStarter: model.starterRecipeIDs.contains(recipe.id))
                                .foregroundStyle(Palette.accentText(colorScheme))
                        }
                    }
                    .font(AppFont.subheadline)
                }
                .foregroundStyle(Palette.cardTitle(colorScheme))
                .cardStyle()

                // Where a variant came from, and what it changes.
                // From the list in memory (no picture needed here), not
                // read from the database on every redraw.
                if let originID = recipe.originID, let origin = model.recipes.first(where: { $0.id == originID }) {
                    VariantOriginRow(model: model, recipe: recipe, origin: origin, onOpen: open,
                                     onChanged: { self.recipe = model.recipe(id: recipeID) })
                }

                // What of it is in the house, at the amount chosen above.
                if BakePro.shared.isUnlocked(.pantry) {
                    PantryCheckCard(model: model, recipe: recipe.content, scale: scale)
                }

                // At the amount chosen above, as on the iPhone.
                Button {
                    plans = true
                } label: {
                    Label("Planen", systemImage: "calendar")
                }
                .buttonStyle(.bordered)
                .tint(Palette.accent(colorScheme))

                Button {
                    proGated(.shoppingList) { addsToShoppingList = true }
                } label: {
                    Label(BakePro.shared.title(String(localized: "Rezept zur Einkaufsliste hinzufügen", bundle: .module), for: .shoppingList),
                          systemImage: "cart")
                }
                .buttonStyle(.bordered)
                .tint(Palette.accent(colorScheme))

                RecipeLineSections(page: page, content: recipe.content, showsTotals: !model.showsTotalIngredientsFirst, onFlourTap: { component, ingredient in
                    lineRequest = IngredientLineRequest(recipe: recipe, componentIndex: component,
                                                        ingredientIndex: ingredient, scale: scale)
                    substitutesFlour = true
                }, onStarterTap: { component, ingredient in
                    lineRequest = IngredientLineRequest(recipe: recipe, componentIndex: component,
                                                        ingredientIndex: ingredient, scale: scale)
                    adjustsStarter = true
                })

                // A starter is fed, not baked: it keeps a feeding diary and
                // no bake history; every other recipe the other way round.
                if StarterRecipe.isStarterFeeding(recipe.content) {
                    StarterFeedingSection(model: model, recipeID: recipeID,
                                          ratio: StarterFeedingRatio.ratio(for: recipe.content))
                } else {
                    RecipeBakeHistorySection(model: model, recipeID: recipeID)
                }

                // The recipes made from this one, each with what it changes
                // and how it baked.
                VariantsSection(model: model, recipe: recipe, onOpen: open)
            }
            .padding()
        }
    }

    /// Opens another own recipe — a variant or the origin — as the next page.
    private func open(_ id: String) {
        keptRecipeID = id
        opensKeptRecipe = true
    }

    /// Publishing starts with its conditions — signed in, a picture — then
    /// the terms once, then the question.
    private func beginPublishing(_ recipe: StoredRecipe) {
        guard model.account.isSignedInWithApple else {
            needsSignIn = true
            return
        }
        guard recipe.content.image != nil else {
            needsImage = true
            return
        }
        if model.hasAcceptedTerms {
            confirmsPublishing = true
        } else {
            showsTerms = true
        }
    }

    private func publish() async {
        isPublishing = true
        publishFailure = await model.publish(recipeID: recipeID)
        isPublishing = false
        recipe = model.recipe(id: recipeID)
        showsPublishOutcome = true
    }

    private func changeImage(to data: Data?) {
        if model.setImage(data, forRecipe: recipeID) {
            recipe = model.recipe(id: recipeID)
        }
    }

    /// `pictureData(at:)` away from the main thread.
    static func pictureDataInBackground(at url: URL) async -> Data? {
        await Task.detached { pictureData(at: url) }.value
    }

    /// The picked picture as JPEG, the way the iOS app keeps pictures; nil
    /// when the file is no picture.
    nonisolated static func pictureData(at url: URL, forReading: Bool = false) -> Data? {
        #if !os(Android)
        // On iOS the picked file is only readable while its access lasts;
        // on Android the picker hands over a copy in the app's cache.
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        #endif
        guard let data = try? Data(contentsOf: url) else { return nil }
        // JPEG, and no larger than looks sharp on screen (PhotoShrinker);
        // a page to read keeps its detail.
        return forReading ? PhotoShrinker.pagePhoto(data) : PhotoShrinker.pickedPhoto(data)
    }

    /// "Nächste Fütterung: Mi., 4.11. 08:00", as on the iPhone; before the
    /// first bake or feeding, when that will be.
    static func nextRhythmText(date: Date?, isStarter: Bool) -> Text {
        switch (isStarter, date) {
        case (true, let date?):
            return Text("Nächste Fütterung: \(PlanText.day(date)) \(PlanText.time(date))")
        case (true, nil):
            return Text("Nächste Fütterung: nach der ersten Fütterung")
        case (false, let date?):
            return Text("Nächster Backtermin: \(PlanText.day(date)) \(PlanText.time(date))")
        case (false, nil):
            return Text("Nächster Backtermin: nach dem ersten Backen")
        }
    }

    /// "1", "1,5" in the device's language.
    static func factorText(_ scale: Double) -> String {
        scale.formatted(.number.precision(.fractionLength(0...1)))
    }
}

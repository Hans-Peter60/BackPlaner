import BakePlannerCore
import BakePlannerMedia
import CookPlannerMedia
import Foundation
import SwiftUI

/// The label of a batch for its jar (CosmeticLabel), 90 × 55 mm, as on the
/// iPhone (BatchLabelView.swift there): name, made and keeps until,
/// weight, storage and the INCI list. Shown as a preview and shared as a
/// PDF of that size – to print from the share sheet (a printer app or
/// Android's "Drucken") or to send on.
struct BatchLabelView: View {
    let library: CareLibrary
    let batch: CosmeticBatch
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State var failed = false

    /// 90 × 55 mm in PDF points.
    static let pageWidth = 255
    static let pageHeight = 156

    var label: CosmeticLabel {
        CosmeticLabel.of(batch, recipe: library.recipe(id: batch.recipeID), materials: library.materialsByID,
                         recipes: library.recipesByID)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                WarmBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        LabelCard(label: label)
                            .frame(width: 320, height: 196)
                            .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
                        if !label.unknownInci.isEmpty {
                            let names = label.unknownInci.joined(separator: ", ")
                            Text(String(localized: "Ohne INCI-Angabe, daher mit Handelsnamen: \(names /*%@*/). Unter Rohstoffe ergänzen.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.warning(colorScheme))
                        }
                        if label.inciText.count > 450 {
                            Text(String(localized: "Die INCI-Liste ist für dieses Etikett sehr lang und wird womöglich gekürzt. Bitte das Etikett vor dem Drucken prüfen.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.warning(colorScheme))
                        }
                        Button {
                            failed = !sharePDF()
                        } label: {
                            Text(String(localized: "Drucken oder teilen", bundle: .module))
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.accent(colorScheme)))
                        }
                        .buttonStyle(.plain)
                        if !label.allergens.isEmpty {
                            let names = label.allergens.joined(separator: ", ")
                            Text(String(localized: "Deklarationspflichtige Duftstoffe am Ende der Liste: \(names /*%@*/).", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.subtitle(colorScheme))
                        }
                        Text(String(localized: "„Ingredients“ steht so vor jeder INCI-Liste in der EU; die Kosmetikverordnung schreibt das Wort vor.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                        Text(String(localized: "Für den Eigengebrauch. Wer Kosmetik weitergibt, braucht eine Sicherheitsbewertung.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                    .padding()
                }
            }
            .navigationTitle(String(localized: "Etikett", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
            .alert(String(localized: "Die Datei ließ sich nicht schreiben.", bundle: .module), isPresented: $failed) {
                Button {
                } label: {
                    Text(verbatim: "OK")
                }
            }
        }
    }

    /// The label as a one-page PDF of its real size (BlockPDF from
    /// CookPlannerMedia), handed to the share sheet.
    func sharePDF() -> Bool {
        let label = label
        let made = label.madeAt.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(AppSettings.locale))
        let until = label.bestBefore.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(AppSettings.locale))
        var blocks: [[String: Any]] = [
            ["kind": "styled", "text": label.name, "size": 13, "bold": 1, "tone": "black"],
            ["kind": "styled", "text": String(localized: "Hergestellt \(made /*%@*/)", bundle: .module) + "   "
                + String(localized: "Haltbar bis \(until /*%@*/)", bundle: .module), "size": 7, "bold": 0, "tone": "black"],
        ]
        var facts: [String] = []
        if let grams = label.grams { facts.append(CareFormat.grams(grams, estimated: label.gramsEstimated)) }
        if let storage = label.storage { facts.append(storage.title) }
        if !facts.isEmpty {
            blocks.append(["kind": "styled", "text": facts.joined(separator: "   "), "size": 7, "bold": 0, "tone": "black"])
        }
        if !label.inci.isEmpty {
            blocks.append(["kind": "space", "height": 2])
            // "Ingredients" in every language: Regulation (EC) 1223/2009,
            // Art. 19(1)(g), wants the INCI list preceded by that word.
            blocks.append(["kind": "styled", "text": "Ingredients: " + label.inciText, "size": 6, "bold": 0, "tone": "black"])
        }
        blocks.append(["kind": "styled", "text": String(localized: "Eigenherstellung", bundle: .module), "size": 6, "bold": 0, "tone": "muted"])
        let document: [String: Any] = ["pageWidth": Self.pageWidth, "pageHeight": Self.pageHeight, "margin": 10,
                                       "singlePage": 1, "blocks": blocks]
        guard let data = try? JSONSerialization.data(withJSONObject: document) else { return false }
        let cleaned = label.name.components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
        let name = String(cleaned.prefix(60)).trimmingCharacters(in: .whitespaces)
        let path = ContentFile.sharedFilePath(named: String(localized: "Etikett \(name /*%@*/).pdf", bundle: .module))
        guard BlockPDF.write(json: String(decoding: data, as: UTF8.self), toPath: path) else { return false }
        return ContentFile.share(filePath: path, mimeType: "application/pdf")
    }
}

/// The face of the label on screen: black on white, small type, as it is
/// printed.
struct LabelCard: View {
    let label: CosmeticLabel

    var body: some View {
        let made = label.madeAt.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(AppSettings.locale))
        let until = label.bestBefore.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(AppSettings.locale))
        VStack(alignment: .leading, spacing: 3) {
            Text(label.name)
                .font(.system(size: 16, weight: .bold))
                .lineLimit(2)
            HStack(spacing: 8) {
                Text(String(localized: "Hergestellt \(made /*%@*/)", bundle: .module))
                Text(String(localized: "Haltbar bis \(until /*%@*/)", bundle: .module))
                    .fontWeight(.semibold)
            }
            .font(.system(size: 9))
            HStack(spacing: 8) {
                if let grams = label.grams {
                    Text(CareFormat.grams(grams, estimated: label.gramsEstimated))
                }
                if let storage = label.storage {
                    Text(storage.title)
                }
            }
            .font(.system(size: 9))
            if !label.inci.isEmpty {
                Text("Ingredients: " + label.inciText)
                    .font(.system(size: 8))
                    .lineLimit(7)
                    .padding(.top, 2)
            }
            Spacer(minLength: 0)
            Text(String(localized: "Eigenherstellung", bundle: .module))
                .font(.system(size: 7, weight: .medium))
                .foregroundStyle(Color.gray)
        }
        .foregroundStyle(Color.black)
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray.opacity(0.5), lineWidth: 0.5))
    }
}

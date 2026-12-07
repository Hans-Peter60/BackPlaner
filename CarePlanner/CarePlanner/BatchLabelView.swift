//
//  BatchLabelView.swift
//  CarePlanner
//
//  The label of a batch for its jar (CosmeticLabel), 90 × 55 mm: name,
//  made and keeps until, weight, storage and the INCI list. Shown as a
//  preview, printed or shared as a PDF of that size.
//

import BakePlannerCore
import SwiftUI
import UIKit

struct BatchLabelView: View {

    let batch: CosmeticBatch

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var pdf: URL?

    /// 90 × 55 mm in PDF points.
    static let size = CGSize(width: 90 / 25.4 * 72, height: 55 / 25.4 * 72)

    private var label: CosmeticLabel {
        CosmeticLabel.of(batch, recipe: library.recipe(id: batch.recipeID), materials: library.materialsByID,
                         recipes: library.recipesByID)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    LabelCard(label: label)
                        .frame(width: Self.size.width, height: Self.size.height)
                        .scaleEffect(1.3)
                        .frame(width: Self.size.width * 1.3, height: Self.size.height * 1.3)
                        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                    if !label.unknownInci.isEmpty {
                        Label("Ohne INCI-Angabe, daher mit Handelsnamen: \(label.unknownInci.formatted(.list(type: .and))). Unter Rohstoffe ergänzen.",
                              systemImage: "exclamationmark.triangle")
                            .font(.footnote).foregroundStyle(Theme.warning)
                    }
                    // About what seven lines of the small print hold at their smallest.
                    if label.inciText.count > 450 {
                        Label("Die INCI-Liste ist für dieses Etikett sehr lang und wird womöglich gekürzt. Bitte das Etikett vor dem Drucken prüfen.",
                              systemImage: "exclamationmark.triangle")
                            .font(.footnote).foregroundStyle(Theme.warning)
                    }
                    if !label.allergens.isEmpty {
                        Text("Deklarationspflichtige Duftstoffe am Ende der Liste: \(label.allergens.formatted(.list(type: .and))).")
                            .font(.footnote).foregroundStyle(Theme.subtitle)
                    }
                    Text("„Ingredients“ steht so vor jeder INCI-Liste in der EU; die Kosmetikverordnung schreibt das Wort vor.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                    Text("Für den Eigengebrauch. Wer Kosmetik weitergibt, braucht eine Sicherheitsbewertung.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                .padding()
            }
            .warmBackground()
            .navigationTitle("Etikett")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fertig") { dismiss() }
                }
                ToolbarItemGroup(placement: .primaryAction) {
                    Button { printLabel() } label: { Label("Drucken", systemImage: "printer") }
                    if let pdf {
                        ShareLink(item: pdf) { Label("Teilen", systemImage: "square.and.arrow.up") }
                    }
                }
            }
            .task { pdf = renderPDF() }
        }
    }

    /// The label as a one-page PDF of its real size, in the temporary folder.
    private func renderPDF() -> URL? {
        let renderer = ImageRenderer(content: LabelCard(label: label).frame(width: Self.size.width, height: Self.size.height))
        // A file name without the characters a path cannot hold, short enough
        // for the file system even with a long recipe name.
        let cleaned = label.name.components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
        let name = String(cleaned.prefix(60)).trimmingCharacters(in: .whitespaces)
        let folder = URL.temporaryDirectory.appendingPathComponent("Label-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(String(localized: "Etikett \(name).pdf"))
        var box = CGRect(origin: .zero, size: Self.size)
        guard let context = CGContext(url as CFURL, mediaBox: &box, nil) else { return nil }
        renderer.render { _, draw in
            context.beginPDFPage(nil)
            draw(context)
            context.endPDFPage()
        }
        context.closePDF()
        return url
    }

    private func printLabel() {
        guard let url = pdf ?? renderPDF() else { return }
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo.printInfo()
        info.outputType = .general
        info.jobName = label.name
        controller.printInfo = info
        controller.printingItem = url
        controller.present(animated: true)
    }
}

/// The printed face of the label: black on white, small type.
struct LabelCard: View {
    let label: CosmeticLabel

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.name)
                .font(.system(size: 13, weight: .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            HStack(spacing: 8) {
                Text("Hergestellt \(label.madeAt.formatted(date: .numeric, time: .omitted))")
                Text("Haltbar bis \(label.bestBefore.formatted(date: .numeric, time: .omitted))")
                    .fontWeight(.semibold)
            }
            .font(.system(size: 7.5))
            HStack(spacing: 8) {
                if let grams = label.grams {
                    Text(CareFormat.grams(grams, estimated: label.gramsEstimated))
                }
                if let storage = label.storage {
                    Text(storage.title)
                }
            }
            .font(.system(size: 7.5))
            if !label.inci.isEmpty {
                // "Ingredients" in every language: Regulation (EC) 1223/2009,
                // Art. 19(1)(g), wants the INCI list preceded by that word.
                Text("Ingredients: \(label.inciText)")
                    .font(.system(size: 6.5))
                    .lineLimit(7)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 2)
            }
            Spacer(minLength: 0)
            Text("Eigenherstellung")
                .font(.system(size: 6, weight: .medium))
                .foregroundStyle(.gray)
        }
        .foregroundStyle(.black)
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.white)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(.gray.opacity(0.5), lineWidth: 0.5))
    }
}

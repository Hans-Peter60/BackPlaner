//
//  PhotoField.swift
//  CarePlanner
//
//  The photo of a recipe or batch in a form: shown when there is one,
//  taken with the camera or chosen from the library, removed. The caller
//  decides what to do with the new id (CarePhotoStore).
//

import PhotosUI
import SwiftUI
import UIKit

struct PhotoField: View {

    let photoID: String?
    /// Called with the new photo's id, or nil to remove it.
    let onChange: (String?) -> Void

    @State private var item: PhotosPickerItem?
    @State private var showsCamera = false

    var body: some View {
        if let image = CarePhotoStore.thumbnail(photoID, pixels: 900) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: 220)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                .accessibilityLabel("Foto")
        }
        PhotosPicker(selection: $item, matching: .images) {
            Label(photoID == nil ? String(localized: "Foto auswählen") : String(localized: "Anderes Foto"), systemImage: "photo")
        }
            .onChange(of: item) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self), let id = CarePhotoStore.add(data) {
                        onChange(id)
                    }
                    item = nil
                }
            }
            .fullScreenCover(isPresented: $showsCamera) {
                CameraView { data in
                    if let data, let id = CarePhotoStore.add(data) { onChange(id) }
                }
                .ignoresSafeArea()
            }
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            Button("Foto aufnehmen", systemImage: "camera") { showsCamera = true }
        }
        if photoID != nil {
            Button("Foto entfernen", systemImage: "trash", role: .destructive) { onChange(nil) }
        }
    }
}

/// The system camera for one picture.
struct CameraView: UIViewControllerRepresentable {
    let onTaken: (Data?) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        init(parent: CameraView) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.onTaken((info[.originalImage] as? UIImage)?.jpegData(compressionQuality: 0.9))
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

/// A small square of a photo for list rows, or nothing.
struct PhotoThumbnail: View {
    let photoID: String?
    var size: CGFloat = 44

    var body: some View {
        if let image = CarePhotoStore.thumbnail(photoID, pixels: Int(size * 3)) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
        }
    }
}

//
//  ShowBigImageView.swift
//  PetersBackPlaner
//
//  Created by Hans-Peter Müller on 17.12.21.
//

import BakePlannerCore
import SwiftUI

struct ShowBigImageView: View {

    var image: Data

    var body: some View {
        // The whole picture, fitted; pinch, drag and double tap zoom in.
        ZoomablePicture(image: UIImage(data: image) ?? UIImage())
            .accessibilityLabel("Rezeptbild")
            .padding(.bottom)
    }
}

/// A picture fitted into the space it gets, to be pinched up to three times
/// its size, dragged while enlarged and double-tapped between fit and twice
/// the size (PictureZoom). The Android app has the same view.
struct ZoomablePicture: View {
    let image: UIImage
    @State private var zoom = PictureZoom()

    var body: some View {
        GeometryReader { geo in
            let view = (width: Double(geo.size.width), height: Double(geo.size.height))
            let fitted = PictureZoom.fittedSize(width: Double(image.size.width), height: Double(image.size.height),
                                                inWidth: view.width, height: view.height)
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: geo.size.width, height: geo.size.height)
                .scaleEffect(zoom.scale)
                .offset(x: zoom.offsetX, y: zoom.offsetY)
                .contentShape(Rectangle())
                // While enlarged the gestures come first, so that moving the
                // picture does not page on to the next photo; at fit a
                // surrounding pager or the back swipe keep their drags. The
                // switch follows the state at the end of the last gesture, so
                // a pinch below fit is not cancelled halfway.
                .highPriorityGesture(gestures(fitted: fitted, view: view), isEnabled: zoom.wasZoomed)
                .gesture(gestures(fitted: fitted, view: view), isEnabled: !zoom.wasZoomed)
                .onTapGesture(count: 2) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        zoom.doubleTap()
                    }
                }
        }
        .clipped()
    }

    /// Pinch and drag together: a pinch scales, a drag moves an enlarged
    /// picture, and the end of either settles the state for the next one.
    private func gestures(fitted: (width: Double, height: Double),
                          view: (width: Double, height: Double)) -> some Gesture {
        MagnifyGesture()
            .onChanged { value in
                zoom.pinch(Double(value.magnification), fitted: fitted, view: view)
            }
            .onEnded { _ in
                withAnimation(.easeOut(duration: 0.2)) {
                    zoom.settle(fitted: fitted, view: view)
                }
            }
            .simultaneously(with: DragGesture()
                .onChanged { value in
                    zoom.drag(x: Double(value.translation.width), y: Double(value.translation.height),
                              fitted: fitted, view: view)
                }
                .onEnded { _ in
                    zoom.settle(fitted: fitted, view: view)
                })
    }
}

#Preview {
    ZoomablePicture(image: UIImage(systemName: "photo") ?? UIImage())
}

/// The photos of a bake, one page each, every one zoomable as above.
struct ShowBigImagesView: View {
    var images: [Data]
    var index: Int

    @State private var tabSelectionIndex = 0

    var body: some View {
        TabView(selection: $tabSelectionIndex) {
            ForEach(Array(images.enumerated()), id: \.offset) { offset, image in
                ZoomablePicture(image: UIImage(data: image) ?? UIImage())
                    .accessibilityLabel("Rezeptbild")
                    .padding(.bottom, 40)
                    .tag(offset)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .onAppear {
            tabSelectionIndex = index
        }
    }
}

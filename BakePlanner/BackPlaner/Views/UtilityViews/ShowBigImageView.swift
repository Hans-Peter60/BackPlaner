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
                .gesture(
                    MagnifyGesture()
                        .onChanged { value in
                            zoom.pinch(Double(value.magnification), fitted: fitted, view: view)
                        }
                        .onEnded { _ in
                            withAnimation(.easeOut(duration: 0.2)) {
                                zoom.settle(fitted: fitted, view: view)
                            }
                        }
                )
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            zoom.drag(x: Double(value.translation.width), y: Double(value.translation.height),
                                      fitted: fitted, view: view)
                        }
                        .onEnded { _ in
                            zoom.settle(fitted: fitted, view: view)
                        }
                )
                .onTapGesture(count: 2) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        zoom.doubleTap()
                    }
                }
        }
        .clipped()
    }
}

#Preview {
    ZoomablePicture(image: UIImage(systemName: "photo") ?? UIImage())
}

struct ShowBigImagesView: View {
    @Environment(\.presentationMode) var presentation
    
    var images: [Data]
    var index:  Int
    
    @State var tabSelectionIndex = 0
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 0) {
            
            GeometryReader { geo in
                  
                TabView (selection: $tabSelectionIndex) {
                    
                    // Loop through each recipe
                    ForEach (images, id: \.self) { image in

                        // Image card
                        ZStack {
                            Rectangle()
                                .foregroundColor(.white)
                            
                            VStack(spacing: 0) {
                                let image = UIImage(data: image) ?? UIImage()
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .clipped()
                                    .accessibilityLabel("Rezeptbild")
                            }
                        }
                        .frame(width: geo.size.width - 100, height: geo.size.height - 200, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/)
                        .cornerRadius(15)
                        .shadow(color: Color(.sRGB, red: 0, green: 0, blue: 0, opacity: 0.5), radius: 10, x: -5, y: 5)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            }
        }
        .padding([.leading, .bottom])
        .onAppear(perform: {
            setImageIndex()
        })
    }
    
    func setImageIndex() {
        
        tabSelectionIndex = index
    }
}



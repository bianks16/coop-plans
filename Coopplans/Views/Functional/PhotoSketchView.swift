//
//  PhotoSketchView.swift
//  Coopplans
//
//  11 · Photo / Sketch — photograph the build site and sketch a dimensioned
//  plan over a blueprint grid.
//

import SwiftUI
import UIKit

struct PhotoSketchView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showPicker = false
    @State private var pickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var dimensionMode = false
    @State private var savedToast = false
    @State private var savedText = ""

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Photo / Sketch",
                          subtitle: "Capture the site & draw your plan",
                          systemIcon: "photo.on.rectangle.angled")

            // Site photo
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Site photo", systemIcon: "camera.fill")
                if let img = ImageStore.load(store.sitePhotoFilename) {
                    Image(uiImage: img)
                        .resizable().scaledToFill()
                        .frame(height: 200).frame(maxWidth: .infinity)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    HStack(spacing: 10) {
                        ChipButton(title: "Replace", icon: "arrow.triangle.2.circlepath", kind: .ghost) {
                            pickerSource = .photoLibrary; showPicker = true
                        }
                        ChipButton(title: "Remove", icon: "trash", kind: .ghost) {
                            ImageStore.delete(store.sitePhotoFilename); store.sitePhotoFilename = nil
                        }
                    }
                } else {
                    HStack(spacing: 10) {
                        photoButton("Camera", "camera.fill") {
                            pickerSource = .camera; showPicker = true
                        }
                        photoButton("Library", "photo.fill") {
                            pickerSource = .photoLibrary; showPicker = true
                        }
                    }
                }
            }
            .blueprintCard()

            // Sketch
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    SectionHeader(title: "Plan sketch", systemIcon: "scribble.variable")
                    Spacer()
                    Toggle("", isOn: $dimensionMode).labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: AppColor.accent))
                }
                HStack(spacing: 6) {
                    Circle().fill(dimensionMode ? AppColor.accent : AppColor.primary).frame(width: 10, height: 10)
                    Text(dimensionMode ? "Dimension mode (dashed accent lines)" : "Freehand mode (solid blueprint lines)")
                        .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(AppColor.bg)
                    GridShape(spacing: 22).stroke(AppColor.gridLine, lineWidth: 0.6)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    SketchCanvas(strokes: $store.sketchStrokes, dimensionMode: dimensionMode,
                                 lineColor: AppColor.primary, dimColor: AppColor.accent)
                }
                .frame(height: 300)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColor.border, lineWidth: 1))

                HStack(spacing: 10) {
                    ChipButton(title: "Undo", icon: "arrow.uturn.backward", kind: .ghost) {
                        if !store.sketchStrokes.isEmpty { store.sketchStrokes.removeLast(); Haptics.tap() }
                    }
                    ChipButton(title: "Clear", icon: "trash", kind: .ghost) {
                        withAnimation { store.sketchStrokes.removeAll() }
                    }
                    ChipButton(title: "Save image", icon: "square.and.arrow.down.fill", kind: .primary) {
                        saveSketch()
                    }
                }
            }
            .blueprintCard()

            DisclaimerBanner()
        }
        .navigationTitle("Photo / Sketch")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPicker) {
            ImagePicker(sourceType: pickerSource) { image in
                let name = "site_photo.jpg"
                ImageStore.delete(store.sitePhotoFilename)
                if let saved = ImageStore.save(image, filename: name) {
                    store.sitePhotoFilename = saved
                    store.addHistory(.designed, title: "Site photo added", summary: "Attached to your plan")
                }
            }
        }
        .toast(isShown: $savedToast, text: savedText)
    }

    private func photoButton(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap(); action()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundColor(AppColor.primary)
                Text(title).font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 24)
            .background(RoundedRectangle(cornerRadius: 14).fill(AppColor.bg))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColor.border, style: StrokeStyle(lineWidth: 1, dash: [5,4])))
        }
        .buttonStyle(PressableStyle())
    }

    private func saveSketch() {
        guard !store.sketchStrokes.isEmpty else {
            savedText = "Draw something first"; withAnimation { savedToast = true }; Haptics.warning(); return
        }
        let img = SketchRenderer.image(
            strokes: store.sketchStrokes, size: CGSize(width: 1000, height: 750),
            background: UIColor(red: 0.93, green: 0.96, blue: 0.98, alpha: 1),
            line: UIColor(red: 0.145, green: 0.388, blue: 0.922, alpha: 1),
            dimension: UIColor(red: 0.055, green: 0.647, blue: 0.914, alpha: 1))
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        store.addHistory(.designed, title: "Sketch saved", summary: "Plan sketch exported to Photos")
        savedText = "Sketch saved to Photos"; Haptics.success(); withAnimation { savedToast = true }
    }
}

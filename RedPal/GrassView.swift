//
//  GrassView.swift
//  RedPal
//
//  Created by Gianmarco Montella on 17/10/25.
//

import SwiftUI

struct GrassView: View {
    @Environment(\.dismiss) private var dismiss

    // Stato di zoom e pan
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    // Regolatori
    @State private var minZoom: CGFloat = 1.0
    @State private var maxZoom: CGFloat = 3.0
    @State private var stepZoom: CGFloat = 0.1
    @State private var constrainPanToBounds: Bool = true

    // Dimensioni disponibili (per calcolare i limiti del pan quando vincolato)
    @State private var viewSize: CGSize = .zero

    private let imageName = "SfondoErba2"

    var body: some View {
        ZStack {
            GeometryReader { geo in
                let size = geo.size
                Color.clear
                    .onAppear { viewSize = size }
                    .onChange(of: size) { _, newValue in
                        viewSize = newValue
                        applyPanConstraintsIfNeeded()
                    }
            }

            // Immagine con gesti di zoom e pan
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scaleEffect(scale, anchor: .center)
                .offset(offset)
                .clipped()
                .ignoresSafeArea()
                .gesture(magnificationGesture)
                .simultaneousGesture(dragGesture)
                .onTapGesture(count: 2, perform: doubleTapZoom)

            // Controlli UI
            controlsOverlay
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Gesti

    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                // Applica lo scaling relativo alla scala precedente
                let newScale = (lastScale * value).clamped(to: minZoom...maxZoom)
                scale = newScale
                // Se stai riducendo lo zoom, limita anche il pan per non “uscire”
                applyPanConstraintsIfNeeded()
            }
            .onEnded { value in
                lastScale = scale
                applyPanConstraintsIfNeeded()
            }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                let translation = value.translation
                let newOffset = CGSize(width: lastOffset.width + translation.width,
                                       height: lastOffset.height + translation.height)
                offset = constrainedOffset(for: newOffset)
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }

    private func doubleTapZoom() {
        // Zoom rapido: se sei vicino al minimo, vai verso max; altrimenti torna a min
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            if abs(scale - minZoom) < 0.05 {
                scale = maxZoom
            } else {
                scale = minZoom
                offset = .zero
                lastOffset = .zero
            }
            lastScale = scale
            applyPanConstraintsIfNeeded()
        }
    }

    // MARK: - Controlli overlay

    private var controlsOverlay: some View {
        VStack {
            // Barra superiore con pulsante "Indietro"
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.backward.circle.fill")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
                }
                .padding(.leading, 16)
                .padding(.top, 16)

                Spacer()
            }

            Spacer()

            // Pannello regolatori
            VStack(spacing: 12) {
                // Slider zoom corrente
                HStack {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            scale = max(scale - stepZoom, minZoom)
                            lastScale = scale
                            applyPanConstraintsIfNeeded()
                        }
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                    }

                    Slider(value: Binding(
                        get: { Double(scale) },
                        set: { newValue in
                            scale = CGFloat(newValue).clamped(to: minZoom...maxZoom)
                            lastScale = scale
                            applyPanConstraintsIfNeeded()
                        }
                    ), in: Double(minZoom)...Double(maxZoom))
                    .tint(.white)

                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            scale = min(scale + stepZoom, maxZoom)
                            lastScale = scale
                            applyPanConstraintsIfNeeded()
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                    }
                }

                // Slider min/max zoom
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Min zoom: \(String(format: "%.2f", minZoom))")
                            .foregroundColor(.white)
                            .font(.footnote)
                        Slider(value: Binding(
                            get: { Double(minZoom) },
                            set: { newValue in
                                minZoom = CGFloat(newValue)
                                if minZoom > maxZoom { maxZoom = minZoom }
                                scale = max(scale, minZoom)
                                lastScale = scale
                                applyPanConstraintsIfNeeded()
                            }
                        ), in: 0.5...2.0)
                        .tint(.white)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Max zoom: \(String(format: "%.2f", maxZoom))")
                            .foregroundColor(.white)
                            .font(.footnote)
                        Slider(value: Binding(
                            get: { Double(maxZoom) },
                            set: { newValue in
                                maxZoom = CGFloat(newValue)
                                if maxZoom < minZoom { minZoom = maxZoom }
                                scale = min(scale, maxZoom)
                                lastScale = scale
                                applyPanConstraintsIfNeeded()
                            }
                        ), in: 1.5...6.0)
                        .tint(.white)
                    }
                }

                // Toggle vincolo pan e reset
                HStack {
                    Toggle("Limita pan ai bordi", isOn: $constrainPanToBounds)
                        .toggleStyle(SwitchToggleStyle(tint: .white))
                        .foregroundColor(.white)

                    Spacer()

                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            scale = 1.0
                            lastScale = 1.0
                            offset = .zero
                            lastOffset = .zero
                            minZoom = 1.0
                            maxZoom = 3.0
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                            Text("Reset")
                        }
                        .font(.footnote)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.15))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                    }
                }
            }
            .padding()
            .background(.ultraThinMaterial) // pannello semitrasparente
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Vincoli pan

    private func constrainedOffset(for proposed: CGSize) -> CGSize {
        guard constrainPanToBounds, scale > 1.0, viewSize != .zero else {
            return proposed
        }

        // Calcolo dei limiti in base alla scala
        let maxX = (viewSize.width * (scale - 1)) / 2
        let maxY = (viewSize.height * (scale - 1)) / 2

        let clampedX = proposed.width.clamped(to: -maxX...maxX)
        let clampedY = proposed.height.clamped(to: -maxY...maxY)

        return CGSize(width: clampedX, height: clampedY)
    }

    private func applyPanConstraintsIfNeeded() {
        offset = constrainedOffset(for: offset)
        lastOffset = offset
    }
}

// MARK: - Helpers

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

#Preview {
    GrassView()
}

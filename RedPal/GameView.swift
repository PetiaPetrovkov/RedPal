//
//  GameView.swift
//  RedPal
//
//  Created by You on 21/10/25.
//

import SwiftUI

struct GameView: View {
    @Environment(\.dismiss) private var dismiss // Aggiunto per tornare alla vista precedente

    // Parallasse orizzontale
    @State private var isRunning: Bool = true
    @State private var baseSpeed: CGFloat = 10.0 // pixel/sec

    // Layout
    private let groundHeight: CGFloat = 96
    private let whiteOverlayOpacity: CGFloat = 0.18 // patina bianca più visibile

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Sfondo statico che riempie lo schermo
                Image("SfondoErba2")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                // BACKGROUND PARALLASSE (lontano -> vicino)
                ParallaxBackground(
                    size: geo.size,
                    baseSpeed: baseSpeed,
                    isRunning: isRunning,
                    layers: [
                        // Rimosso SfondoErba2 da qui per renderlo statico
                        ParallaxLayer(imageName: "ParallaxFar",  speedFactor: 0.20, opacity: 1.0),
                        ParallaxLayer(imageName: "ParallaxMid",  speedFactor: 0.45, opacity: 1.0),
                        ParallaxLayer(imageName: "ParallaxNear", speedFactor: 0.80, opacity: 1.0)
                    ]
                )
                .ignoresSafeArea()

                // GROUND (Erba1 + Erba2) che scorre in parallasse (più veloce, vicino all’osservatore)
                VStack(spacing: 0) {
                    Spacer()
                    ScrollingGround(
                        height: groundHeight,
                        baseSpeed: baseSpeed,
                        speedFactor: 1.0,     // il terreno è il più vicino: scorre alla velocità base
                        isRunning: isRunning,
                        pattern: .every(n: 4) // inserisci Erba2 ogni 4 Erba1
                    )
                    .frame(height: groundHeight)
                    .overlay(
                        LinearGradient(
                            colors: [Color.black.opacity(0.12), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .ignoresSafeArea(edges: .bottom)

                // PLAYER PLACEHOLDER (fermo, cammina sulla base)
                VStack {
                    Spacer()
                    HStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                            .frame(width: 48, height: 64)
                            .overlay(Text("P").foregroundColor(.white).font(.headline))
                            .padding(.bottom, groundHeight + 4)
                        Spacer()
                    }
                    .padding(.leading, 40)
                }

                // PATINA BIANCA SOPRA
                Color.white.opacity(whiteOverlayOpacity)
                    .ignoresSafeArea()

                // Pulsante "Torna alla Home" in alto a destra
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            dismiss() // Torna alla vista precedente nella NavigationStack
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title)
                                .foregroundColor(Color.black.opacity(0.7))
                        }
                        .buttonStyle(.plain) // Stile del pulsante
                        .padding(.trailing, 20)
                        .padding(.top, 10)
                    }
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Scrolling Ground (Erba1 + Erba2 in loop)

struct ScrollingGround: View {
    enum Pattern {
        case every(n: Int) // inserisce Erba2 ogni n tile di Erba1
    }

    let height: CGFloat
    let baseSpeed: CGFloat
    let speedFactor: CGFloat
    let isRunning: Bool
    let pattern: Pattern

    @State private var lastUpdate: Date = .now
    @State private var offsetX: CGFloat = 0
    private let displayLink = DisplayLink()

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let tileWidth = max(height, height * 1.2)
            let tileCount = max(3, Int(ceil(width / tileWidth)) + 2)

            HStack(spacing: 0) {
                // Due “piste” affiancate per looping continuo
                groundRow(tileWidth: tileWidth, tileCount: tileCount)
                groundRow(tileWidth: tileWidth, tileCount: tileCount)
            }
            .offset(x: offsetX)
            .onAppear {
                lastUpdate = .now
                displayLink.start { timestamp in
                    tick(timestamp: timestamp, tileWidth: tileWidth, totalRowWidth: tileWidth * CGFloat(tileCount))
                }
            }
            .onDisappear {
                displayLink.stop()
            }
        }
    }

    @ViewBuilder
    private func groundRow(tileWidth: CGFloat, tileCount: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<tileCount, id: \.self) { index in
                let name = imageNameForIndex(index)
                Image(name)
                    .resizable()
                    .scaledToFill()
                    .frame(width: tileWidth, height: height)
                    .clipped()
            }
        }
    }

    private func imageNameForIndex(_ index: Int) -> String {
        switch pattern {
        case .every(let n):
            // 0..(n-1) = Erba1, n = Erba2, ripete
            return (index % (n + 1) == n) ? "Erba2" : "Erba1"
        }
    }

    private func tick(timestamp: Date, tileWidth: CGFloat, totalRowWidth: CGFloat) {
        let dt = timestamp.timeIntervalSince(lastUpdate)
        lastUpdate = timestamp

        guard isRunning, dt > 0 else { return }

        let speed = baseSpeed * speedFactor
        var updated = offsetX - CGFloat(dt) * speed

        // Loop su due file affiancate: quando superi la larghezza di una fila, ricomincia
        if updated <= -totalRowWidth {
            updated += totalRowWidth
        }
        offsetX = updated
    }
}

// MARK: - Parallax Background

struct ParallaxLayer: Identifiable {
    let id = UUID()
    let imageName: String
    let speedFactor: CGFloat // 0..1 (più piccolo = più lento)
    let opacity: CGFloat
}

struct ParallaxBackground: View {
    let size: CGSize
    let baseSpeed: CGFloat
    let isRunning: Bool
    let layers: [ParallaxLayer]

    @State private var lastUpdate: Date = .now
    @State private var offsets: [UUID: CGFloat] = [:]
    private let displayLink = DisplayLink()

    var body: some View {
        ZStack {
            ForEach(layers) { layer in
                layerView(layer)
                    .opacity(layer.opacity)
            }
        }
        .onAppear {
            lastUpdate = .now
            displayLink.start { timestamp in
                tick(timestamp: timestamp)
            }
        }
        .onDisappear {
            displayLink.stop()
        }
    }

    @ViewBuilder
    private func layerView(_ layer: ParallaxLayer) -> some View {
        let w = size.width
        let h = size.height
        let offsetX = offsets[layer.id, default: 0]

        HStack(spacing: 0) {
            Image(layer.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: w, height: h)
                .clipped()
            Image(layer.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: w, height: h)
                .clipped()
        }
        .offset(x: offsetX)
        .ignoresSafeArea()
    }

    private func tick(timestamp: Date) {
        let dt = timestamp.timeIntervalSince(lastUpdate)
        lastUpdate = timestamp

        guard isRunning, dt > 0, size.width > 0 else { return }

        var newOffsets = offsets
        for layer in layers {
            let current = newOffsets[layer.id, default: 0]
            let speed = baseSpeed * layer.speedFactor
            let dx = CGFloat(dt) * -speed // verso sinistra

            var updated = current + dx
            let tileWidth = size.width
            if updated <= -tileWidth {
                updated += tileWidth
            }
            if updated >= 0 {
                updated -= tileWidth
            }
            newOffsets[layer.id] = updated
        }
        offsets = newOffsets
    }
}

// MARK: - DisplayLink helper

final class DisplayLink {
    private var link: CADisplayLink?
    private var callback: ((Date) -> Void)?

    func start(_ callback: @escaping (Date) -> Void) {
        stop()
        self.callback = callback
        let link = CADisplayLink(target: self, selector: #selector(step))
        link.add(to: .current, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        callback = nil
    }

    @objc private func step(_ sender: CADisplayLink) {
        callback?(Date())
    }
}

#Preview {
    GameView()
}

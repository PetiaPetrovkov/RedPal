//
//  FarmingView.swift
//  RedPal
//
//  Created by Gianmarco Montella on 17/10/25.
//

import SwiftUI
import AVKit

// MARK: - CustomVideoPlayer
struct CustomVideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = false
        controller.view.backgroundColor = .clear
        controller.videoGravity = .resizeAspect
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        // Nessun aggiornamento necessario
    }
}

// MARK: - FarmingView
struct FarmingView: View {
    var onDismiss: () -> Void

    // Player e looper per il loop continuo
    @State private var queuePlayer: AVQueuePlayer?
    @State private var looper: AVPlayerLooper?
    // Osservazione sicura dello status per avviare il play quando pronto
    @State private var statusObservation: NSKeyValueObservation?

    // Stato parallasse
    @State private var isRunning: Bool = true
    @State private var baseSpeed: CGFloat = 12.0

    // Layout terreno e patina
    private let groundHeight: CGFloat = 96
    private let whiteOverlayOpacity: CGFloat = 0.14

    private func makeQueuePlayer() -> AVQueuePlayer? {
        guard let url = Bundle.main.url(forResource: "CorsaTagliataInizio", withExtension: "mp4") else {
            print("Errore: Impossibile trovare 'CorsaTagliataInizio.mp4' nel bundle. Controlla Target Membership e Copy Bundle Resources.")
            return nil
        }
        print("Video URL found: \(url)")
        let item = AVPlayerItem(url: url)
        let player = AVQueuePlayer()
        // Configura looper per loop infinito fluido
        let looper = AVPlayerLooper(player: player, templateItem: item)
        self.looper = looper
        return player
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // BACKGROUND PARALLASSE (lontano -> vicino)
                ParallaxBackground(
                    size: geo.size,
                    baseSpeed: baseSpeed,
                    isRunning: isRunning,
                    layers: [
                        ParallaxLayer(imageName: "ParallaxFar",  speedFactor: 0.20, opacity: 1.0),
                        ParallaxLayer(imageName: "ParallaxMid",  speedFactor: 0.45, opacity: 1.0),
                        ParallaxLayer(imageName: "ParallaxNear", speedFactor: 0.80, opacity: 1.0)
                    ]
                )
                .ignoresSafeArea()

                // GROUND (Erba1 + Erba2) che scorre in basso
                VStack(spacing: 0) {
                    Spacer()
                    ScrollingGround(
                        height: groundHeight,
                        baseSpeed: baseSpeed,
                        speedFactor: 1.0,
                        isRunning: isRunning,
                        pattern: .every(n: 4)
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

                // VIDEO AL CENTRO (opzionale)
                if let player = queuePlayer {
                    CustomVideoPlayer(player: player)
                        .frame(width: 220, height: 220)
                        .onAppear {
                            if let currentItem = player.currentItem {
                                statusObservation = currentItem.observe(\.status, options: [.initial, .new]) { item, _ in
                                    switch item.status {
                                    case .readyToPlay:
                                        DispatchQueue.main.async {
                                            player.play()
                                        }
                                    case .failed:
                                        print("AVPlayerItem failed: \(item.error?.localizedDescription ?? "Unknown error")")
                                    case .unknown:
                                        break
                                    @unknown default:
                                        break
                                    }
                                }
                            } else {
                                player.play()
                            }
                        }
                        .onDisappear {
                            statusObservation?.invalidate()
                            statusObservation = nil
                            player.pause()
                            looper = nil
                            queuePlayer = nil
                        }
                } else {
                    Color.clear
                        .onAppear {
                            self.queuePlayer = makeQueuePlayer()
                        }
                }

                // PATINA BIANCA SOPRA
                Color.white.opacity(whiteOverlayOpacity)
                    .ignoresSafeArea()

                // Pulsante "Go Back" in alto a destra
                VStack {
                    HStack {
                        Spacer()
                        Button("Go Back") {
                            onDismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        .padding(.trailing, 20)
                    }
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
    }
}

#Preview {
    FarmingView {
        print("FarmingView dismissed")
    }
}

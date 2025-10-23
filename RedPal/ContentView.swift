//
//  ContentView.swift
//  RedPal
//
//  Created by Gianmarco Montella on 17/10/25.
//

import SwiftUI
import SwiftData

// MARK: - Press Down Button Style
struct PressDownStyle: ButtonStyle {
    var scale: CGFloat = 0.94
    var animation: Animation = .spring(response: 0.25, dampingFraction: 0.8, blendDuration: 0.2)
    var hapticOnTap: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(animation, value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                #if os(iOS)
                // Vibra solo se l'impostazione è attiva e il pulsante viene premuto
                if pressed && hapticOnTap {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
                #endif
            }
    }
}

// MARK: - Componenti UI Personalizzati per le Impostazioni

struct CustomSwitch: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(label)
                // SOSTITUISCI "NomePostScriptDelFont" CON IL NOME TROVATO IN LIBRO FONT
                .font(.custom("Ari-W9500CondensedDisplay", size: 18))
                .foregroundColor(Color.black.opacity(0.85)) // Explicit Color
            Spacer()
            Button(action: {
                withAnimation(Animation.easeInOut(duration: 0.2)) { // Explicit Animation
                    isOn.toggle()
                }
            }) {
                ZStack {
                    Capsule()
                        .frame(width: 50, height: 30)
                        .foregroundColor(isOn ? Color(red: 0.4, green: 0.7, blue: 0.4) : Color.gray.opacity(0.5)) // Explicit Color
                    
                    Circle()
                        .frame(width: 26, height: 26)
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1) // Explicit Color
                        .offset(x: isOn ? 10 : -10)
                }
            }
            .buttonStyle(.plain)
        }
    }
}

struct CustomDivider: View {
    var body: some View {
        Rectangle()
            .frame(height: 1)
            .foregroundColor(Color.black.opacity(0.15)) // Explicit Color
    }
}

// MARK: - Vista Impostazioni Modale
struct SettingsView: View {
    @Binding var isPresented: Bool
    
    // Stati per le impostazioni
    @State private var musicEnabled = true
    @State private var soundEffectsEnabled = true
    @State private var hapticsEnabled = true

    var body: some View {
        VStack {
            // --- Intestazione con Titolo e Pulsante di Chiusura ---
            HStack {
                Text("Impostazioni")
                    // SOSTITUISCI "NomePostScriptDelFont" CON IL NOME TROVATO IN LIBRO FONT
                    .font(.custom("Ari-W9500CondensedDisplay", size: 28))
                    .foregroundColor(Color.black.opacity(0.8)) // Explicit Color
                
                Spacer()
                
                Button {
                    withAnimation { isPresented = false }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(Color.black.opacity(0.7)) // Explicit Color
                }
            }
            .padding(.bottom, 30)
            
            // --- Controlli delle impostazioni ---
            VStack(spacing: 25) {
                CustomSwitch(label: "Musica", isOn: $musicEnabled)
                CustomDivider()
                CustomSwitch(label: "Effetti Sonori", isOn: $soundEffectsEnabled)
                CustomDivider()
                CustomSwitch(label: "Vibrazione", isOn: $hapticsEnabled)
            }
            
            Spacer() // Spinge la versione in basso
            
            // --- Versione dell'app ---
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                Text("Versione \(version)")
                    // SOSTITUISCI "NomePostScriptDelFont" CON IL NOME TROVATO IN LIBRO FONT
                    .font(.custom("Ari-W9500CondensedDisplay", size: 12))
                    .foregroundColor(Color.black.opacity(0.6)) // Explicit Color
            }
        }
        .padding(EdgeInsets(top: 20, leading: 25, bottom: 20, trailing: 25))
        .frame(width: 320, height: 400) // Dimensioni ridotte
        .background(
            Image("SfondoSettings")
                .resizable()
                .scaledToFill()
        )
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .shadow(color: Color.black.opacity(0.4), radius: 20, y: 10) // Explicit Color
        .transition(.scale.combined(with: .opacity))
    }
}

// MARK: - Vista Menu Sessione di Studio
struct StudySessionMenuView: View {
    @State private var studyDuration: Double = 25.0
    @State private var totalDurationMultiplier: Int = 1

    var onStart: (Int, Int) -> Void
    var onCancel: () -> Void

    private var sessionBlockDuration: Int {
        Int(studyDuration) + 5
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Imposta la tua sessione")
                .font(.custom("Ari-W9500CondensedDisplay", size: 28))
                .foregroundColor(Color.black.opacity(0.8))
                .padding(.bottom, 10)

            VStack(spacing: 15) {
                HStack {
                    Text("Tempo di studio")
                        .font(.custom("Ari-W9500CondensedDisplay", size: 18))
                    Spacer()
                    Text("\(Int(studyDuration)) min")
                        .font(.custom("Ari-W9500CondensedDisplay", size: 20))
                        .fontWeight(.bold)
                }
                Slider(value: $studyDuration, in: 25...60, step: 1)
                    .tint(Color(red: 0.4, green: 0.7, blue: 0.4))
            }
            .padding(.horizontal)

            HStack {
                Text("Tempo di pausa")
                    .font(.custom("Ari-W9500CondensedDisplay", size: 18))
                Spacer()
                Text("5 min")
                    .font(.custom("Ari-W9500CondensedDisplay", size: 20))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            
            CustomDivider().padding(.vertical, 10)

            VStack {
                Text("Durata totale")
                    .font(.custom("Ari-W9500CondensedDisplay", size: 18))
                
                Picker("Durata totale", selection: $totalDurationMultiplier) {
                    ForEach(1...5, id: \.self) { multiplier in
                        Text("\(multiplier * sessionBlockDuration) min").tag(multiplier)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: onCancel) {
                    Image(systemName: "arrow.backward.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(Color.black.opacity(0.7))
                }
                .buttonStyle(PressDownStyle())
                
                Button(action: {
                    let totalDuration = totalDurationMultiplier * sessionBlockDuration
                    onStart(Int(studyDuration), totalDuration)
                }) {
                    Text("VIA")
                        .font(.custom("Ari-W9500CondensedDisplay", size: 24))
                        .bold()
                        .foregroundColor(.white)
                        .padding(.horizontal, 60)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.4, green: 0.7, blue: 0.4))
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 6)
                }
                .buttonStyle(PressDownStyle())
            }
        }
        .padding(EdgeInsets(top: 30, leading: 25, bottom: 30, trailing: 25))
        .frame(width: 350, height: 450)
        .background(
            Image("SfondoSettings")
                .resizable()
                .scaledToFill()
        )
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .shadow(color: Color.black.opacity(0.4), radius: 20, y: 10)
        .transition(.scale.combined(with: .opacity))
    }
}


struct ContentView: View {
    // --- Stati per le viste modali e lo zoom ---
    @State private var isShowingSettings = false
    @State private var isZoomedIn = false
    @State private var isShowingStudyMenu = false // Stato per il nuovo menu
    @State private var navigateToGame = false
    @State private var showFrameGioco = false // mostra "FrameGioco" a tutto schermo
    @State private var showFrameBoss = false  // mostra "FrameBoss" a tutto schermo
    
    // MARK: - Parametri Animazione Zoom (VALORI FINALI)
    private let zoomScale: CGFloat = 2.3
    private let zoomDuration: Double = 2.0
    // L'ancora verticale resta in basso
    private let zoomAnchorY: CGFloat = 1.0 // .bottom

    // MARK: - Parametri di Layout Definitivi
    private let backgroundOffsetX: CGFloat = -45
    private let backgroundOffsetY: CGFloat = 0
    
    private let titleOffsetX: CGFloat = -2
    private let titleOffsetY: CGFloat = -230
    private let titleScale: CGFloat = 1.00
    private let titleMaxWidth: CGFloat = 330
    private let buttonsOffsetX: CGFloat = 3
    private let buttonsOffsetY: CGFloat = -7
    private let buttonsWidth: CGFloat = 156
    private let buttonsSpacing: CGFloat = 28
    
    private let settingsButtonSize: CGFloat = 50.0
    private let settingsButtonOffsetX: CGFloat = 169.0
    private let settingsButtonOffsetY: CGFloat = -351.0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // --- Sfondo (che verrà zoomato) ---
                GeometryReader { geo in
                    let anchorX = ((geo.size.width / 1.6125) + backgroundOffsetX) / max(geo.size.width, 1)
                    
                    Image("HomepageApp")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea(.all, edges: .all)
                        .padding(.bottom, -1) // estende di 1pt per coprire eventuale riga bianca
                        // 1) Applica lo scale con anchor dinamico
                        .scaleEffect(isZoomedIn ? zoomScale : 1.0,
                                     anchor: UnitPoint(x: anchorX, y: zoomAnchorY))
                        // 2) Applica l'offset dopo lo scale
                        .offset(x: backgroundOffsetX, y: backgroundOffsetY)
                        // 3) Anima il cambiamento di isZoomedIn
                        .animation(.linear(duration: zoomDuration), value: isZoomedIn)
                }
                .ignoresSafeArea()

                // --- UI principale (Titolo e Pulsanti che svaniscono) ---
                ZStack {
                    Image("Titolo")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: titleMaxWidth)
                        .scaleEffect(titleScale)
                        .offset(x: titleOffsetX, y: titleOffsetY)
                        .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)

                    VStack(spacing: buttonsSpacing) {
                        Button {
                            isZoomedIn = true
                            // Dopo la durata dello zoom, mostra il menu di selezione
                            DispatchQueue.main.asyncAfter(deadline: .now() + zoomDuration) {
                                withAnimation(.spring()) {
                                    isShowingStudyMenu = true
                                }
                            }
                        } label: {
                            Image("BookStart")
                                .resizable()
                                .scaledToFit()
                                .frame(width: buttonsWidth)
                                .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 6)
                        }
                        .buttonStyle(PressDownStyle())

                        Button {
                            // Azione per il pulsante Tomy
                        } label: {
                            Image("BookTomy")
                                .resizable()
                                .scaledToFit()
                                .frame(width: buttonsWidth)
                                .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 6)
                        }
                        .buttonStyle(PressDownStyle())
                    }
                    .offset(x: buttonsOffsetX, y: buttonsOffsetY)
                    
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image("Settings")
                            .renderingMode(.original)
                            .resizable()
                            .scaledToFit()
                            .frame(width: settingsButtonSize, height: settingsButtonSize)
                    }
                    .buttonStyle(PressDownStyle())
                    .offset(x: settingsButtonOffsetX, y: settingsButtonOffsetY)
                }
                .opacity(isZoomedIn ? 0 : 1) // L'UI principale svanisce
                .animation(.linear(duration: zoomDuration).delay(0.2), value: isZoomedIn)
                .allowsHitTesting(!isZoomedIn && !isShowingSettings)

                // --- Overlay per le Impostazioni ---
                if isShowingSettings {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture { isShowingSettings = false }
                        .transition(.opacity)

                    SettingsView(isPresented: $isShowingSettings)
                }
                
                // --- Overlay per il Menu di Studio ---
                if isShowingStudyMenu {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .transition(.opacity)

                    StudySessionMenuView(
                        onStart: { studyTime, totalTime in
                            withAnimation { isShowingStudyMenu = false }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                // Mostra "FrameGioco" a tutto schermo
                                withAnimation(.easeIn(duration: 0.2)) {
                                    showFrameGioco = true
                                }
                            }
                        },
                        onCancel: {
                            withAnimation { isShowingStudyMenu = false }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                isZoomedIn = false
                            }
                        }
                    )
                }

                // --- Overlay immagine "FrameGioco" a tutto schermo ---
                if showFrameGioco {
                    Image("FrameGioco")
                        .resizable()
                        .scaledToFill()   // riempie l’intero schermo
                        .ignoresSafeArea() // copre completamente
                        .transition(.opacity.combined(with: .scale))
                        .onTapGesture {
                            // Al tap, passa a "FrameBoss"
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showFrameGioco = false
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                withAnimation(.easeIn(duration: 0.2)) {
                                    showFrameBoss = true
                                }
                            }
                        }
                }

                // --- Overlay immagine "FrameBoss" a tutto schermo ---
                if showFrameBoss {
                    Image("FrameBoss")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                        .transition(.opacity.combined(with: .scale))
                        .onTapGesture {
                            // Se vuoi anche procedere al gioco dopo il boss, lascio un tap per andare al GameView
                            withAnimation(.easeOut(duration: 0.2)) {
                                showFrameBoss = false
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                navigateToGame = true
                            }
                        }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                isZoomedIn = false
                isShowingSettings = false
                isShowingStudyMenu = false
                navigateToGame = false
                showFrameGioco = false
                showFrameBoss = false
            }
            .onChange(of: navigateToGame) { oldValue, newValue in
                if oldValue == true && newValue == false {
                    withAnimation {
                        isZoomedIn = false
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToGame) {
                GameView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

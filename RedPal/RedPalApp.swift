//
//  RedPalApp.swift
//  RedPal
//
//  Created by Gianmarco Montella on 17/10/25.
//

import SwiftUI
import SwiftData

@main
struct RedPalApp: App {
    
    // --- INSERISCI QUESTO BLOCCO DI CODICE ---
    init() {
        // Funzione di debug per stampare tutti i font disponibili nell'app
        for family in UIFont.familyNames.sorted() {
            let names = UIFont.fontNames(forFamilyName: family)
            print("Famiglia: \(family) --- Nomi dei Font: \(names)")
        }
    }
    // --- FINE BLOCCO DI CODICE ---

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Item.self)
        }
    }
}

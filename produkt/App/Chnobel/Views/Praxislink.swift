import SwiftUI
import TaskEngine

/// Beide Zugänge öffnen dieselbe Aufgabe für das gewählte Schuljahr.
struct Praxislink: View {
    let angebot: Praxisangebot
    let suche: Bool

    var body: some View {
        NavigationLink {
            Praxisziel(angebot: angebot)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Label(angebot.titel, systemImage: angebot.fach.symbol).font(.headline)
                Text(suche ? angebot.fach.titel : "Praktisch üben").font(.callout)
            }.frame(minHeight: 44)
        }.accessibilityIdentifier((suche ? "lernsuche-" : "praxis-") + angebot.id)
    }
}

struct Praxisziel: View {
    let angebot: Praxisangebot

    var body: some View {
        switch angebot.fach {
        case .musik: PulswerkstattView(klasse: angebot.klasse)
        case .gestalten: BildatelierView(klasse: angebot.klasse)
        case .technik: BauatelierView(klasse: angebot.klasse)
        case .sport:
            if let plan = Sportplan(klasse: angebot.klasse) { SportplanView(plan) }
            else { ContentUnavailableView("Diese Aufgabe fehlt", systemImage: "book.closed") }
        default: ContentUnavailableView("Diese Aufgabe fehlt", systemImage: "book.closed")
        }
    }
}

//
//  MainAppView.swift
//  DrinkCounter
//
//  Created by Carlos Costales on 21/12/25.
//

import SwiftUI

struct MainAppView: View {
    @StateObject private var store = EventStore()

    @State private var bebidaSeleccionada: DrinkType = .beer
    @State private var showGroupSheet = false
    @State private var showAccountSheet = false
    @State private var joinGroupId = ""
    
    private let identity = IdentityStore.shared

    private var bebidaSeleccionadaPersistida: DrinkType {
        get {
            let defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")
            let raw = defaults?.string(forKey: "bebida_seleccionada")
                ?? DrinkType.beer.rawValue
            return DrinkType(rawValue: raw) ?? .beer
        }
        nonmutating set {
            let defaults = UserDefaults(suiteName: "group.com.kungfukarlo.drinkcounter")
            defaults?.set(newValue.rawValue, forKey: "bebida_seleccionada")
        }
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("DrinkCounter")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showAccountSheet = true
                        } label: {
                            Image(systemName: "person.circle")
                        }
                    }
                }
                .sheet(isPresented: $showAccountSheet) {
                    AccountSheetView()
                }
        }
    }
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 24) {
                    Text(bebidaSeleccionada.icono)
                        .font(.system(size: 80))

                    Button {
                        showGroupSheet = true
                    } label: {
                        Text("Grupo: \(identity.groupId.prefix(6))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text("Total: \(store.total)")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    VStack(spacing: 8) {
                        ForEach(DrinkType.allCases, id: \.self) { tipo in
                            let count = store.porTipo[tipo, default: 0]

                            if count > 0 {
                                HStack {
                                    Text(tipo.icono)
                                    Text(tipo.rawValue.capitalized)
                                    Spacer()
                                    Text("\(count)")
                                        .fontWeight(.bold)
                                }
                            }
                        }
                    }

                    if let ultima = store.ultimaCerveza {
                        Text(store.textoUltimaCerveza(ultima))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Picker("Bebida", selection: $bebidaSeleccionada) {
                        ForEach(DrinkType.allCases, id: \.self) { tipo in
                            Text(tipo.rawValue.capitalized).tag(tipo)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: bebidaSeleccionada) {
                        bebidaSeleccionadaPersistida = bebidaSeleccionada
                    }

                    Button {
                        store.add(tipo: bebidaSeleccionada, origen: "app")
                    } label: {
                        Text("+1 \(bebidaSeleccionada.icono)")
                            .font(.title2)
                            .padding()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .onAppear {
                    bebidaSeleccionada = bebidaSeleccionadaPersistida
                }
                .sheet(isPresented: $showGroupSheet) {
                    VStack(spacing: 20) {
                        Text("Grupo")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Tu grupo actual:")
                        Text(identity.groupId)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .textSelection(.enabled)

                        Divider()

                        Button("Crear grupo nuevo") {
                            let _ = identity.createNewGroup()
                            store.cargar()
                            showGroupSheet = false
                        }
                        .buttonStyle(.borderedProminent)

                        Divider()

                        TextField("Pega aquí el ID del grupo", text: $joinGroupId)
                            .textFieldStyle(.roundedBorder)

                        Button("Unirse a grupo") {
                            guard !joinGroupId.isEmpty else { return }
                            identity.joinGroup(id: joinGroupId)
                            store.cargar()
                            joinGroupId = ""
                            showGroupSheet = false
                        }
                        .buttonStyle(.bordered)

                        Spacer()
                    }
                    .padding()
                }
                .padding()

                if !store.ordenados.isEmpty {
                    Divider()

                    Text("Historial")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Use a LazyVStack to present list-like content inside ScrollView
                    LazyVStack(spacing: 0) {
                        ForEach(store.ordenados) { evento in
                            HStack(spacing: 12) {
                                Text(evento.tipo.icono)
                                    .font(.title2)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(evento.tipo.rawValue.capitalized)
                                        .fontWeight(.medium)

                                    Text(evento.fecha, style: .time)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("Autor: \(evento.autorDisplay(currentUserId: identity.userId ?? UUID()))")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(evento.origen)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 8)
                            Divider()
                        }
                    }
                }
            }
            .padding()
        }
    }
}

#Preview {
    MainAppView()
}

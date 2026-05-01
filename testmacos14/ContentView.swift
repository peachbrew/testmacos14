//
//  ContentView.swift
//  testmacos14
//
//  Created by chonle on 1/5/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selection: SidebarItem? = .home
    @State private var searchText = ""
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    @State private var viewMode = DetailViewMode.overview

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView(selection: $selection, searchText: $searchText)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 280)
        } detail: {
            DetailView(item: selection, viewMode: viewMode)
        }
        .navigationTitle(selection?.title ?? "testmacos14")
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button {
                    selectPreviousItem()
                } label: {
                    Label("Previous", systemImage: "chevron.left")
                }
                .disabled(!canSelectPreviousItem)

                Button {
                    selectNextItem()
                } label: {
                    Label("Next", systemImage: "chevron.right")
                }
                .disabled(!canSelectNextItem)
            }

            ToolbarItem(placement: .principal) {
                Picker("View", selection: $viewMode) {
                    ForEach(DetailViewMode.allCases) { mode in
                        Label(mode.title, systemImage: mode.symbolName)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 240)
            }

            ToolbarItemGroup(placement: .automatic) {
                Button {
                    refreshCurrentView()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }

                Button {
                    createItem()
                } label: {
                    Label("Add", systemImage: "plus")
                }
            }

            ToolbarItem(placement: .primaryAction) {
                Button {
                    showInspector()
                } label: {
                    Label("Inspector", systemImage: "sidebar.right")
                }
            }
        }
    }

    private func refreshCurrentView() {
        // Hook this up to app data when the project gains a model layer.
    }

    private func createItem() {
        // Hook this up to creation flow when the project gains editable content.
    }

    private func showInspector() {
        // Hook this up to an inspector panel when there is inspectable content.
    }

    private var selectedItemIndex: Int? {
        guard let selection else { return nil }

        return SidebarItem.allCases.firstIndex(of: selection)
    }

    private var canSelectPreviousItem: Bool {
        guard let selectedItemIndex else { return false }

        return selectedItemIndex > SidebarItem.allCases.startIndex
    }

    private var canSelectNextItem: Bool {
        guard let selectedItemIndex else { return false }

        return selectedItemIndex < SidebarItem.allCases.index(before: SidebarItem.allCases.endIndex)
    }

    private func selectPreviousItem() {
        guard let selectedItemIndex, canSelectPreviousItem else { return }

        selection = SidebarItem.allCases[SidebarItem.allCases.index(before: selectedItemIndex)]
    }

    private func selectNextItem() {
        guard let selectedItemIndex, canSelectNextItem else { return }

        selection = SidebarItem.allCases[SidebarItem.allCases.index(after: selectedItemIndex)]
    }
}

private struct SidebarView: View {
    @Binding var selection: SidebarItem?
    @Binding var searchText: String

    var body: some View {
        List(selection: $selection) {
            Section("Library") {
                ForEach(filteredPrimaryItems) { item in
                    NavigationLink(value: item) {
                        Label(item.title, systemImage: item.symbolName)
                    }
                }
            }

            Section("Manage") {
                ForEach(filteredManagementItems) { item in
                    NavigationLink(value: item) {
                        Label(item.title, systemImage: item.symbolName)
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Browse")
        .searchable(text: $searchText, placement: .sidebar, prompt: "Search")
    }

    private var filteredPrimaryItems: [SidebarItem] {
        filtered(SidebarItem.primary)
    }

    private var filteredManagementItems: [SidebarItem] {
        filtered(SidebarItem.management)
    }

    private func filtered(_ items: [SidebarItem]) -> [SidebarItem] {
        guard !searchText.isEmpty else { return items }

        return items.filter { item in
            item.title.localizedStandardContains(searchText)
        }
    }
}

private struct DetailView: View {
    let item: SidebarItem?
    let viewMode: DetailViewMode

    var body: some View {
        Group {
            if let item {
                VStack(alignment: .leading, spacing: 16) {
                    Label("\(item.title) \(viewMode.title)", systemImage: viewMode.symbolName)
                        .font(.title)
                        .symbolRenderingMode(.hierarchical)

                    Text(viewMode.description(for: item))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: 520, alignment: .leading)

                    Spacer()
                }
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                ContentUnavailableView(
                    "No Selection",
                    systemImage: "sidebar.left",
                    description: Text("Choose an item in the sidebar.")
                )
            }
        }
    }
}

private enum DetailViewMode: String, CaseIterable, Identifiable {
    case overview
    case list
    case activity

    var id: Self { self }

    var title: String {
        switch self {
        case .overview:
            return "Overview"
        case .list:
            return "List"
        case .activity:
            return "Activity"
        }
    }

    var symbolName: String {
        switch self {
        case .overview:
            return "square.grid.2x2"
        case .list:
            return "list.bullet"
        case .activity:
            return "waveform.path.ecg"
        }
    }

    func description(for item: SidebarItem) -> String {
        switch self {
        case .overview:
            return item.description
        case .list:
            return "Show \(item.title.lowercased()) content as a compact list."
        case .activity:
            return "Track recent activity and changes for \(item.title.lowercased())."
        }
    }
}

private enum SidebarItem: String, CaseIterable, Identifiable {
    case home
    case projects
    case reports
    case settings

    var id: Self { self }

    static let primary: [SidebarItem] = [.home, .projects, .reports]
    static let management: [SidebarItem] = [.settings]

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .projects:
            return "Projects"
        case .reports:
            return "Reports"
        case .settings:
            return "Settings"
        }
    }

    var symbolName: String {
        switch self {
        case .home:
            return "house"
        case .projects:
            return "folder"
        case .reports:
            return "chart.bar"
        case .settings:
            return "gearshape"
        }
    }

    var description: String {
        switch self {
        case .home:
            return "Start here with the main overview for the app."
        case .projects:
            return "Organize project-level content and navigation."
        case .reports:
            return "Review app data in a focused reporting view."
        case .settings:
            return "Adjust preferences and app-level configuration."
        }
    }
}

#Preview {
    ContentView()
}

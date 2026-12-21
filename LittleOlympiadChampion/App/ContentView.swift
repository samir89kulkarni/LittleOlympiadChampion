import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            PracticeView().tabItem { Label("Practice", systemImage: "pencil.and.list.clipboard") }
            MockView().tabItem { Label("Mock Test", systemImage: "timer") }
            ProgressScreen().tabItem { Label("Progress", systemImage: "chart.bar.fill") }
        }
        .environment(\.appDependencies, .live)
        .tint(.indigo)
    }
}

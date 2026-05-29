import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var store: TaskStore

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
                .tag(0)

            TaskListView()
                .tabItem {
                    Label("Задачи", systemImage: "checkmark.circle.fill")
                }
                .tag(1)

            PomodoroTimerView()
                .tabItem {
                    Label("Таймер", systemImage: "timer")
                }
                .tag(2)

            HabitsView()
                .tabItem {
                    Label("Привычки", systemImage: "flame.fill")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.crop.circle.fill")
                }
                .tag(4)
        }
        .tint(.blue)
    }
}

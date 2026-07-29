import SwiftUI

/// Root assembly: onboarding gate, four-tab bar, navigation and sheets.
struct RootView: View {
    @State private var coordinator = DialCoordinator()
    @State private var showOnboarding: Bool?

    private let container: DialContainer

    init(container: DialContainer) {
        self.container = container
    }

    public var body: some View {
        Group {
            switch showOnboarding {
            case .some(true):
                OnboardingView(viewModel: container.makeOnboardingViewModel()) {
                    showOnboarding = false
                }
            case .some(false):
                mainTabs
            case nil:
                Color.clear.dialGround()
            }
        }
        .task { await decideFirstScreen() }
    }

    private var mainTabs: some View {
        TabView(selection: $coordinator.selectedTab) {
            NavigationStack(path: $coordinator.path) {
                TodayView(
                    viewModel: container.makeTodayViewModel(),
                    coordinator: coordinator
                )
                .navigationDestination(for: DialRoute.self, destination: route)
            }
            .tabItem { Label("Today", systemImage: "clock") }
            .tag(DialTab.today)

            NavigationStack(path: $coordinator.path) {
                JournalView(
                    viewModel: container.makeJournalViewModel(),
                    coordinator: coordinator
                )
                .navigationDestination(for: DialRoute.self, destination: route)
            }
            .tabItem { Label("Journal", systemImage: "list.bullet") }
            .tag(DialTab.journal)

            NavigationStack(path: $coordinator.path) {
                TrendsView(
                    viewModel: container.makeTrendsViewModel(),
                    coordinator: coordinator
                )
                .navigationDestination(for: DialRoute.self, destination: route)
            }
            .tabItem { Label("Trends", systemImage: "chart.bar") }
            .tag(DialTab.trends)

            NavigationStack(path: $coordinator.path) {
                SettingsView(
                    viewModel: container.makeSettingsViewModel(),
                    coordinator: coordinator
                )
                .navigationDestination(for: DialRoute.self, destination: route)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(DialTab.settings)
        }
        .tint(DialPalette.railwayRed)
        .sheet(item: $coordinator.sheet) { sheet in
            switch sheet {
            case .quickLogMeal:
                QuickLogMealSheet(viewModel: container.makeQuickLogMealViewModel()) {
                    coordinator.dismissSheet()
                }
            case .quickLogSignal:
                QuickLogSignalSheet(viewModel: container.makeQuickLogSignalViewModel()) {
                    coordinator.dismissSheet()
                }
            }
        }
    }

    @ViewBuilder
    private func route(_ route: DialRoute) -> some View {
        switch route {
        case .palette:
            DialGalleryView()
        case .dayCompare:
            DayCompareView(viewModel: container.makeDayCompareViewModel())
        case .triggerLibrary:
            TriggerLibraryView(
                viewModel: container.makeTriggerLibraryViewModel(),
                coordinator: coordinator
            )
        case .triggerDetail(let trigger):
            TriggerDetailView(trigger: trigger)
        case .markDetailIntake(let id):
            MarkDetailView(
                viewModel: container.makeMarkDetailViewModel(mode: .intake(id)),
                onFinished: { coordinator.pop() }
            )
        case .markDetailSignal(let id):
            MarkDetailView(
                viewModel: container.makeMarkDetailViewModel(mode: .signal(id)),
                onFinished: { coordinator.pop() }
            )
        case .reportPreview:
            ReportPreviewView(viewModel: container.makeReportPreviewViewModel())
        case .followUpReminder:
            FollowUpReminderView(viewModel: container.makeFollowUpReminderViewModel())
        case .retentionPolicy:
            RetentionPolicyView(viewModel: container.makeRetentionPolicyViewModel())
        }
    }

    private func decideFirstScreen() async {
        guard showOnboarding == nil else { return }
        #if targetEnvironment(simulator)
        try? await SimulatorDialSeeder(
            intakeRepository: container.intakeRepository,
            signalRepository: container.signalRepository
        ).seedIfEmpty()
        #endif
        let completed = await container.hasCompletedOnboarding()
        showOnboarding = !completed
    }
}

#Preview("Root") {
    RootView(container: DialContainer.preview())
}

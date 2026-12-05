import SwiftUI
import WebKit

@main
struct BBVKApp: App {
    var body: some Scene {
        WindowGroup {
            BBVKHomeView()
        }
    }
}

struct BBVKHomeView: View {
    @State private var showBBVK = false

    private let red = Color(red: 0.88, green: 0.07, blue: 0.16)
    private let background = Color(red: 0.045, green: 0.045, blue: 0.055)

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 7) {
                    HStack(spacing: 0) {
                        Text("BIG").foregroundStyle(.white)
                        Text(" BROTHER").foregroundStyle(red)
                    }
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .tracking(-1.4)

                    Text("VIP KOSOVA")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .tracking(5.5)
                        .foregroundStyle(.white)

                    Rectangle()
                        .fill(red)
                        .frame(width: 48, height: 3)
                        .padding(.top, 13)

                    Text("BBVK+")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .tracking(3)
                        .foregroundStyle(.white.opacity(0.42))
                        .padding(.top, 9)
                }

                Spacer()

                Button {
                    showBBVK = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text("SHIKO BBVK")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .tracking(1.2)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.65))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .frame(height: 58)
                    .background(red)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)

                Spacer()

                Text("FAN-MADE APP")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.22))
                    .padding(.bottom, 18)
            }
            .padding(.top, 30)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showBBVK) {
            BBVKWebScreen(url: URL(string: "https://bbvipkosovo.com")!)
        }
    }
}

struct BBVKWebScreen: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    @State private var reloadID = UUID()

    var body: some View {
        NavigationStack {
            BBVKWebView(url: url, reloadID: reloadID)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle("BBVK")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Mbyll") { dismiss() }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            reloadID = UUID()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
        }
        .preferredColorScheme(.dark)
    }
}

struct BBVKWebView: UIViewRepresentable {
    let url: URL
    let reloadID: UUID

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.allowsBackForwardNavigationGestures = true
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard context.coordinator.lastReload != reloadID else { return }
        context.coordinator.lastReload = reloadID
        uiView.load(URLRequest(url: url))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var lastReload = UUID()
    }
}

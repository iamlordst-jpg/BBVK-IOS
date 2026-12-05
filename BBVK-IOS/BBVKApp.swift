import SwiftUI
import WebKit

@main
struct BBVKApp: App {
    var body: some Scene { WindowGroup { BBVKHomeView() } }
}

struct Channel: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    var url: URL { URL(string: "https://bbvipkosovo.com/kanali-\(id)")! }
}

struct BBVKHomeView: View {
    @State private var selectedChannel: Channel?
    @State private var showWebsite = false
    private let red = Color(red: 0.78, green: 0.08, blue: 0.13)
    private let channels = [
        Channel(id: 1, title: "KANALI 1", subtitle: "Shtëpia kryesore"),
        Channel(id: 2, title: "KANALI 2", subtitle: "Oborri & pishina"),
        Channel(id: 3, title: "KANALI 3", subtitle: "Kuzhina & dhoma e ndenjes"),
        Channel(id: 4, title: "KANALI 4", subtitle: "Dhoma e gjumit & pamje speciale")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.055, green: 0.06, blue: 0.075).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 22) {
                        header
                        HStack(spacing: 8) {
                            Circle().fill(Color.red).frame(width: 8, height: 8)
                            Text("KAMERAT LIVE 24/7").font(.system(size: 12, weight: .bold, design: .rounded)).tracking(1.5)
                            Spacer()
                            Text("SEZONI 5").font(.system(size: 11, weight: .heavy)).foregroundStyle(.white.opacity(0.6))
                        }.foregroundStyle(.white)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(channels) { channel in
                                Button { selectedChannel = channel } label: {
                                    VStack(alignment: .leading, spacing: 12) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 12).fill(red.opacity(0.18))
                                            Image(systemName: "video.fill").font(.system(size: 24)).foregroundStyle(red)
                                            HStack {
                                                Spacer()
                                                Text("LIVE").font(.system(size: 9, weight: .black)).padding(.horizontal, 7).padding(.vertical, 4).background(red).clipShape(Capsule())
                                            }.padding(8).frame(maxHeight: .infinity, alignment: .top)
                                        }.frame(height: 82)
                                        Text(channel.title).font(.system(size: 16, weight: .black, design: .rounded)).foregroundStyle(.white)
                                        Text(channel.subtitle).font(.system(size: 11)).foregroundStyle(.white.opacity(0.65)).lineLimit(2).frame(height: 28, alignment: .topLeading)
                                    }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Color.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
                                }.buttonStyle(.plain)
                            }
                        }
                        Button { showWebsite = true } label: {
                            HStack { Image(systemName: "globe"); Text("HAP FAQEN ZYRTARE"); Spacer(); Image(systemName: "arrow.up.right") }
                                .font(.system(size: 13, weight: .bold)).foregroundStyle(.white).padding(16).background(red).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        Text("Aplikacion jozyrtar për fansat. Transmetimet dhe përmbajtja i përkasin faqes burimore.").font(.system(size: 10)).foregroundStyle(.white.opacity(0.45)).multilineTextAlignment(.center)
                    }.padding(18)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedChannel) { channel in WebScreen(url: channel.url, title: channel.title) }
            .sheet(isPresented: $showWebsite) { WebScreen(url: URL(string: "https://bbvipkosovo.com")!, title: "BBVK Live") }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) { Text("BIG").foregroundStyle(.white); Text(" BROTHER").foregroundStyle(red) }
                .font(.system(size: 27, weight: .black, design: .rounded)).tracking(-1)
            Text("VIP KOSOVA").font(.system(size: 20, weight: .heavy, design: .rounded)).tracking(4).foregroundStyle(.white)
            Rectangle().fill(red).frame(width: 54, height: 4).padding(.top, 3)
            Text("SHIKO LIVE • 24/7").font(.system(size: 11, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.55)).padding(.top, 4)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 22)
    }
}

struct WebScreen: View {
    let url: URL
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var reloadID = UUID()
    var body: some View {
        NavigationStack {
            WebView(url: url, reloadID: reloadID).ignoresSafeArea(edges: .bottom)
                .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Mbyll") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) { Button { reloadID = UUID() } label: { Image(systemName: "arrow.clockwise") } }
                }
        }
    }
}

struct WebView: UIViewRepresentable {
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
        if context.coordinator.lastReload != reloadID {
            context.coordinator.lastReload = reloadID
            uiView.load(URLRequest(url: url))
        }
    }
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator { var lastReload = UUID() }
}
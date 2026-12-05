import SwiftUI
import WebKit

@main
struct BBVKApp: App {
    var body: some Scene {
        WindowGroup {
            BBVKWebShell()
        }
    }
}

struct BBVKWebShell: View {
    @AppStorage("bbvkLightModeV2") private var isLightMode = true
    @State private var webView: WKWebView?
    @State private var canGoBack = false
    @State private var canGoForward = false
    private var ink: Color { isLightMode ? Color(red: 0.97, green: 0.97, blue: 0.99) : Color(red: 0.035, green: 0.035, blue: 0.075) }
    private let violet = Color(red: 0.39, green: 0.28, blue: 0.91)
    private let blue = Color(red: 0.20, green: 0.58, blue: 0.96)

    var body: some View {
        VStack(spacing: 0) {
            header
            BBVKWebView(url: URL(string: "https://bbvipkosovo.com")!, webView: $webView, canGoBack: $canGoBack, canGoForward: $canGoForward, isLightMode: $isLightMode)
                .background(ink)
        }
        .background(ink.ignoresSafeArea())
        .overlay(alignment: .top) {
            Rectangle().fill(LinearGradient(colors: [violet.opacity(0.85), blue.opacity(0.7)], startPoint: .leading, endPoint: .trailing)).frame(height: 1)
        }
    }

    private func toolbarButton(_ symbol: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isLightMode ? Color(red: 0.28, green: 0.29, blue: 0.40) : Color.white.opacity(0.82))
                .frame(width: 30, height: 30)
                .background(isLightMode ? Color(red: 0.94, green: 0.94, blue: 0.97) : Color.white.opacity(0.07), in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.35 : 1)
    }

    private var header: some View {
        HStack(spacing: 0) {
            Text("BBVK").font(.system(size: 17, weight: .bold)).tracking(0.7).foregroundStyle(isLightMode ? Color(red: 0.12, green: 0.13, blue: 0.22) : Color.white)
            Text("+").font(.system(size: 18, weight: .bold)).foregroundStyle(violet).padding(.leading, 2)
            Spacer()
            HStack(spacing: 8) {
                toolbarButton(isLightMode ? "moon.fill" : "sun.max.fill") { isLightMode.toggle() }
                toolbarButton("chevron.left", disabled: !canGoBack) { webView?.goBack() }
                toolbarButton("arrow.clockwise") { webView?.reload() }
                toolbarButton("chevron.right", disabled: !canGoForward) { webView?.goForward() }
            }
        }
        .padding(.horizontal, 16).frame(height: 54).background(ink)
        .overlay(alignment: .bottom) {
            Rectangle().fill(isLightMode ? Color(red: 0.88, green: 0.88, blue: 0.94) : Color.white.opacity(0.08)).frame(height: 0.5)
        }
    }
}

struct BBVKWebView: UIViewRepresentable {
    let url: URL
    @Binding var webView: WKWebView?
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var isLightMode: Bool

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.contentInsetAdjustmentBehavior = .automatic
        view.isOpaque = false
        view.backgroundColor = UIColor(red: 0.035, green: 0.035, blue: 0.075, alpha: 1)
        view.scrollView.backgroundColor = view.backgroundColor
        webView = view
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let script = isLightMode ? "(() => { let s = document.getElementById('bbvk-light-theme'); if (!s) { s = document.createElement('style'); s.id = 'bbvk-light-theme'; document.head.appendChild(s); } s.textContent = 'html,body,#page,#content,main,.site,.site-content{background:#f5f6fb!important;color:#202033!important} body,p,li,h1,h2,h3,h4,h5,h6,label,small,strong{color:#202033!important} a{color:#5545c9!important} article,.post,.entry,.wp-block-group,.card,.widget,.video-card,.channel-card{background:#fff!important;border-color:#e7e7f0!important;border-radius:12px!important} button,.button,input[type=submit],.wp-block-button__link{background:linear-gradient(135deg,#6555d9,#4d63d5)!important;color:#fff!important;border:0!important;border-radius:9px!important} input,select,textarea{background:#fff!important;color:#202033!important;border:1px solid #dedeea!important;border-radius:8px!important} video,iframe{background:#101018!important}'; })();" : "document.getElementById('bbvk-light-theme')?.remove();"
        uiView.evaluateJavaScript(script, completionHandler: nil)
        uiView.backgroundColor = isLightMode ? UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1) : UIColor(red: 0.035, green: 0.035, blue: 0.075, alpha: 1)
        uiView.scrollView.backgroundColor = uiView.backgroundColor
    }
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: BBVKWebView
        init(_ parent: BBVKWebView) { self.parent = parent }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            applyAppTweaks(to: webView)
            updateNavigation(webView)
        }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) { updateNavigation(webView) }
        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) { updateNavigation(webView) }

        private func applyAppTweaks(to webView: WKWebView) {
            let script = """
            (() => {
              const styleId = 'bbvk-plus-app-style';
              if (!document.getElementById(styleId)) {
                const style = document.createElement('style');
                style.id = styleId;
                style.textContent = 'header, .site-header, #masthead, .site-branding, .wp-block-site-title, .site-title, main > h1:first-of-type, main h1.entry-title { display: none !important; }';
                document.head.appendChild(style);
              }
              const makeVideosInline = () => {
                document.querySelectorAll('video').forEach(video => {
                  video.setAttribute('playsinline', '');
                  video.setAttribute('webkit-playsinline', '');
                  video.playsInline = true;
                });
              };
              makeVideosInline();
              if (!window.bbvkInlineObserver) {
                window.bbvkInlineObserver = new MutationObserver(makeVideosInline);
                window.bbvkInlineObserver.observe(document.documentElement, { childList: true, subtree: true });
              }
            })();
            """
            webView.evaluateJavaScript(script, completionHandler: nil)
        }

        private func applyTheme(to webView: WKWebView) {
            let script = parent.isLightMode ? "(() => { let s = document.getElementById('bbvk-light-theme'); if (!s) { s = document.createElement('style'); s.id = 'bbvk-light-theme'; document.head.appendChild(s); } s.textContent = 'html,body,#page,#content,main,.site,.site-content{background:#f5f6fb!important;color:#202033!important} body,p,li,h1,h2,h3,h4,h5,h6,label,small,strong{color:#202033!important} a{color:#5545c9!important} article,.post,.entry,.wp-block-group,.card,.widget,.video-card,.channel-card{background:#fff!important;border-color:#e7e7f0!important;border-radius:12px!important} button,.button,input[type=submit],.wp-block-button__link{background:linear-gradient(135deg,#6555d9,#4d63d5)!important;color:#fff!important;border:0!important;border-radius:9px!important} input,select,textarea{background:#fff!important;color:#202033!important;border:1px solid #dedeea!important;border-radius:8px!important} video,iframe{background:#101018!important}'; })();" : "document.getElementById('bbvk-light-theme')?.remove();"
            webView.evaluateJavaScript(script, completionHandler: nil)
        }

        private func updateNavigation(_ webView: WKWebView) {
            DispatchQueue.main.async {
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }
    }
}

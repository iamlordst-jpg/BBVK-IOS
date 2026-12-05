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
    @AppStorage("bbvkLightMode") private var isLightMode = false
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

    private var header: some View {
        HStack(spacing: 0) {
            Text("BBVK").font(.system(size: 17, weight: .semibold)).tracking(1.1).foregroundStyle(isLightMode ? Color.black.opacity(0.88) : Color.white)
            Text("+").font(.system(size: 17, weight: .medium)).foregroundStyle(violet).padding(.leading, 1)
            Spacer()
            Button { isLightMode.toggle() } label: { Image(systemName: isLightMode ? "moon" : "sun.max") }
                .font(.system(size: 14, weight: .medium)).foregroundStyle(isLightMode ? Color.black.opacity(0.7) : Color.white.opacity(0.78)).buttonStyle(.plain).padding(.trailing, 20)
            HStack(spacing: 20) {
                Button { webView?.goBack() } label: { Image(systemName: "chevron.left") }.disabled(!canGoBack)
                Button { webView?.reload() } label: { Image(systemName: "arrow.clockwise") }
                Button { webView?.goForward() } label: { Image(systemName: "chevron.right") }.disabled(!canGoForward)
            }
            .font(.system(size: 14, weight: .medium)).foregroundStyle(isLightMode ? Color.black.opacity(0.7) : Color.white.opacity(0.78)).buttonStyle(.plain)
        }
        .padding(.horizontal, 20).frame(height: 48).background(ink)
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
        let script = isLightMode ? "document.getElementById('bbvk-light-theme') || (() => { const s = document.createElement('style'); s.id = 'bbvk-light-theme'; s.textContent = 'html, body, #page, #content, main, .site, .site-content { background: #f8f8fc !important; color: #191927 !important; } body, p, li, h1, h2, h3, h4, h5, h6, label { color: #191927 !important; } a { color: #5141c9 !important; }'; document.head.appendChild(s); return s; })();" : "document.getElementById('bbvk-light-theme')?.remove();"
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

        private func updateNavigation(_ webView: WKWebView) {
            DispatchQueue.main.async {
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }
    }
}

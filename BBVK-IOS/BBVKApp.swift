import SwiftUI
import WebKit

@main
struct BBVKApp: App {
    var body: some Scene {
        WindowGroup {
            BBVKWebShell()
                .preferredColorScheme(.dark)
        }
    }
}

struct BBVKWebShell: View {
    @State private var webView: WKWebView?
    @State private var canGoBack = false
    @State private var canGoForward = false

    private let ink = Color(red: 0.035, green: 0.035, blue: 0.075)
    private let violet = Color(red: 0.39, green: 0.28, blue: 0.91)
    private let blue = Color(red: 0.20, green: 0.58, blue: 0.96)

    var body: some View {
        VStack(spacing: 0) {
            header

            BBVKWebView(
                url: URL(string: "https://bbvipkosovo.com")!,
                webView: $webView,
                canGoBack: $canGoBack,
                canGoForward: $canGoForward
            )
            .background(ink)
        }
        .background(ink.ignoresSafeArea())
        .overlay(alignment: .top) {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [violet.opacity(0.85), blue.opacity(0.7)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            Text("BBVK")
                .font(.system(size: 17, weight: .semibold, design: .default))
                .tracking(1.1)
                .foregroundStyle(.white)

            Text("+")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(violet)
                .padding(.leading, 1)

            Spacer()

            HStack(spacing: 20) {
                Button { webView?.goBack() } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(!canGoBack)

                Button { webView?.reload() } label: {
                    Image(systemName: "arrow.clockwise")
                }

                Button { webView?.goForward() } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(!canGoForward)
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white.opacity(0.78))
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .frame(height: 48)
        .background(ink)
    }
}

struct BBVKWebView: UIViewRepresentable {
    let url: URL
    @Binding var webView: WKWebView?
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool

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

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: BBVKWebView

        init(_ parent: BBVKWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Keep HTML5 video inline and remove the duplicate site title below BBVK+.
            let script = """
            (() => {
              document.querySelectorAll('video').forEach(video => {
                video.setAttribute('playsinline', '');
                video.setAttribute('webkit-playsinline', '');
              });
              const title = 'Big Brother VIP Kosova';
              document.querySelectorAll('h1,h2,h3,h4,h5,h6').forEach(el => {
                if ((el.textContent || '').trim().toLowerCase() === title.toLowerCase()) {
                  el.style.setProperty('display', 'none', 'important');
                }
              });
            })();
            """
            webView.evaluateJavaScript(script)
            updateState(webView)
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            updateState(webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            updateState(webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            updateState(webView)
        }

        private func updateState(_ webView: WKWebView) {
            DispatchQueue.main.async {
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }
    }
}

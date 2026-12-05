import SwiftUI
import WebKit

@main
struct BBVKApp: App {
    var body: some Scene {
        WindowGroup {
            BBVKWebShell()
                .preferredColorScheme(.light)
        }
    }
}

struct BBVKWebShell: View {
    @State private var webView: WKWebView?

    var body: some View {
        VStack(spacing: 0) {
            appBrand
            BBVKWebView(url: URL(string: "https://bbvipkosovo.com")!, webView: $webView)
        }
        .background(Color.white.ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    // The only app-specific chrome: a restrained BBVK+ wordmark.
    // Everything below it is the real website, with its own header and layout.
    private var appBrand: some View {
        HStack(spacing: 1) {
            Text("BBVK")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .tracking(0.3)
                .foregroundStyle(Color(red: 0.25, green: 0.27, blue: 0.82))
            Text("+")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.49, green: 0.36, blue: 0.95))
            Spacer()
        }
        .padding(.horizontal, 18)
        .frame(height: 38)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.black.opacity(0.07)).frame(height: 0.5)
        }
    }
}

struct BBVKWebView: UIViewRepresentable {
    let url: URL
    @Binding var webView: WKWebView?

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.contentInsetAdjustmentBehavior = .automatic
        view.isOpaque = false
        view.backgroundColor = .white
        view.scrollView.backgroundColor = .white
        webView = view
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let script = """
            (() => {
              // Keep the site itself intact; only ensure the player stays inline.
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
    }
}

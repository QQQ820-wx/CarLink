import UIKit
import WebKit

class ViewController: UIViewController {
    private var webView: WKWebView!
    private var statusLabel = UILabel()
    private var startBtn = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupWebView()
        setupControls()
    }
    
    private func setupWebView() {
        let config = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.backgroundColor = .black
        view.addSubview(webView)
        
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.heightAnchor.constraint(equalToConstant: 420)
        ])
    }
    
    private func setupControls() {
        statusLabel.text = "服务未开启"
        statusLabel.textColor = .lightGray
        statusLabel.numberOfLines = 0
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)
        
        startBtn.setTitle("开启投屏服务", for: .normal)
        startBtn.backgroundColor = .systemBlue
        startBtn.layer.cornerRadius = 12
        startBtn.setTitleColor(.white, for: .normal)
        startBtn.addTarget(self, action: #selector(onTapStart), for: .touchUpInside)
        startBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(startBtn)
        
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: webView.bottomAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            startBtn.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20),
            startBtn.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startBtn.widthAnchor.constraint(equalToConstant: 200),
            startBtn.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    @objc func onTapStart() {
        guard let urlStr = LocalWebServer.shared.startServer(),
              let url = URL(string: urlStr) else {
            statusLabel.text = "❌ 启动失败，请检查WiFi"
            return
        }
        statusLabel.text = "✅ 投屏地址：\(urlStr)"
        webView.load(URLRequest(url: url))
    }
}

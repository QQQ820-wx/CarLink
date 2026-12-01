import Foundation
import GCDWebServer

class LocalWebServer {
    static let shared = LocalWebServer()
    private var server: GCDWebServer?
    
    func startServer() -> String? {
        guard server == nil else { return getServerUrl() }
        server = GCDWebServer()
        
        server?.addHandler(forMethod: "GET", path: "/", request: GCDWebServerRequest.self, handlerBlock: { _ in
            let html = self.carPlayHTML()
            return GCDWebServerDataResponse(html: html, contentType: "text/html;charset=utf-8")
        })
        
        let opts: [GCDWebServerOption: Any] = [
            .port: 8080,
            .bindToLocalHost: false
        ]
        do {
            try server!.start(options: opts)
            return getServerUrl()
        } catch {
            print("服务启动失败：\(error)")
            return nil
        }
    }
    
    func stopServer() {
        server?.stop()
        server = nil
    }
    
    func getServerUrl() -> String? {
        guard let ip = getWifiIP() else { return nil }
        return "http://\(ip):8080"
    }
    
    private func getWifiIP() -> String? {
        var addr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&addr) == 0 else { return nil }
        defer { freeifaddrs(addr) }
        var p = addr
        while p != nil {
            let ifa = p!.pointee
            if ifa.ifa_addr.pointee.sa_family == UInt8(AF_INET),
               String(cString: ifa.ifa_name) == "en0" {
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                getnameinfo(ifa.ifa_addr, socklen_t(ifa.ifa_addr.pointee.sa_len),
                            &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST)
                return String(cString: host)
            }
            p = p?.pointee.ifa_next
        }
        return nil
    }
    
    private func carPlayHTML() -> String {
        return """
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>CarLink UI</title>
<style>
*{margin:0;padding:0;box-sizing:border-box}
body{
  background:#000;
  color:#fff;
  font-family:-apple-system,BlinkMacSystemFont,sans-serif;
  padding:20px;
}
.container{max-width:700px;margin:0 auto;}
.title{font-size:32px;font-weight:600;margin-bottom:24px;text-align:center}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:16px}
.item{
  background:#1c1c1e;
  border-radius:20px;
  padding:30px 16px;
  text-align:center;
}
.item .icon{font-size:44px;margin-bottom:12px}
.item .name{font-size:18px}
.info{
  margin-top:24px;
  background:#222;
  border-radius:16px;
  padding:16px;
  font-size:15px;
  color:#aaa;
}
</style>
</head>
<body>
<div class="container">
  <div class="title">CarLink</div>
  <div class="grid">
    <div class="item">
      <div class="icon">🧭</div>
      <div class="name">导航</div>
    </div>
    <div class="item">
      <div class="icon">🎵</div>
      <div class="name">音乐</div>
    </div>
    <div class="item">
      <div class="icon">📞</div>
      <div class="name">电话</div>
    </div>
    <div class="item">
      <div class="icon">⚙️</div>
      <div class="name">设置</div>
    </div>
  </div>
  <div class="info">
    投屏地址：同WiFi下浏览器访问本页面<br>
    仅学习演示，非原生CarPlay
  </div>
</div>
</body>
</html>
"""
    }
}

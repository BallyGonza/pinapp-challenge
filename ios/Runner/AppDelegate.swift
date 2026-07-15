import Flutter
import UIKit

/// Method channel used by the Flutter side to request comments for a post.
/// Comment fetching happens entirely here, on the native side, per the
/// project's mission constraint that comments must never be fetched by Dio
/// or any other Dart HTTP client.
private let commentsChannelName = "com.example.pinapp_challenge/comments"
private let commentsBaseUrl = "https://jsonplaceholder.typicode.com"

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard
      let registrar = engineBridge.pluginRegistry.registrar(
        forPlugin: "com.example.pinapp_challenge.CommentsChannel")
    else {
      return
    }

    let channel = FlutterMethodChannel(
      name: commentsChannelName,
      binaryMessenger: registrar.messenger()
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "getComments" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard let arguments = call.arguments as? [String: Any],
        let postId = arguments["postId"] as? Int
      else {
        result(FlutterError(code: "NETWORK_ERROR", message: "Missing postId argument", details: nil))
        return
      }

      self?.fetchComments(postId: postId, result: result)
    }
  }

  private func fetchComments(postId: Int, result: @escaping FlutterResult) {
    guard let url = URL(string: "\(commentsBaseUrl)/comments?postId=\(postId)") else {
      result(FlutterError(code: "NETWORK_ERROR", message: "Invalid URL", details: nil))
      return
    }

    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    request.timeoutInterval = 10

    let task = URLSession.shared.dataTask(with: request) { data, response, error in
      if let error = error {
        DispatchQueue.main.async {
          result(FlutterError(code: "NETWORK_ERROR", message: error.localizedDescription, details: nil))
        }
        return
      }

      guard let httpResponse = response as? HTTPURLResponse,
        (200...299).contains(httpResponse.statusCode)
      else {
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
        DispatchQueue.main.async {
          result(FlutterError(code: "SERVER_ERROR", message: "HTTP \(statusCode)", details: nil))
        }
        return
      }

      guard let data = data else {
        DispatchQueue.main.async {
          result(FlutterError(code: "PARSE_ERROR", message: "Empty response body", details: nil))
        }
        return
      }

      do {
        guard let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
          throw NSError(domain: "ParseError", code: 0)
        }

        let comments = jsonArray.map { item -> [String: Any] in
          [
            "id": item["id"] ?? 0,
            "postId": item["postId"] ?? 0,
            "name": item["name"] ?? "",
            "email": item["email"] ?? "",
            "body": item["body"] ?? "",
          ]
        }

        DispatchQueue.main.async {
          result(comments)
        }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "PARSE_ERROR", message: error.localizedDescription, details: nil))
        }
      }
    }

    task.resume()
  }
}

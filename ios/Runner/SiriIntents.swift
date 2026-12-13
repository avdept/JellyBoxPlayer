import Flutter
import Intents

final class SiriBridge {
  static let shared = SiriBridge()

  private var channel: FlutterMethodChannel?
  private var ready = false
  private var waiting: [() -> Void] = []

  func setup(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.prodigytech.jellybox/siri",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "ready":
        self?.markReady()
        result(nil)
      case "vocabulary":
        let arguments = call.arguments as? [String: Any]
        let names = arguments?["playlists"] as? [String] ?? []
        INVocabulary.shared().setVocabularyStrings(
          NSOrderedSet(array: names),
          of: .mediaPlaylistTitle
        )
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  func call(
    _ method: String,
    _ arguments: [String: Any],
    timeout: TimeInterval,
    completion: @escaping ([String: Any]?) -> Void
  ) {
    DispatchQueue.main.async {
      var finished = false
      let finish: ([String: Any]?) -> Void = { reply in
        guard !finished else { return }
        finished = true
        completion(reply)
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { finish(nil) }
      let send = { [weak self] in
        guard let channel = self?.channel else { return }
        channel.invokeMethod(method, arguments: arguments) { reply in
          finish(reply as? [String: Any] ?? ["status": "failed"])
        }
      }
      if self.ready {
        send()
      } else {
        self.waiting.append(send)
      }
    }
  }

  private func markReady() {
    ready = true
    let pending = waiting
    waiting.removeAll()
    pending.forEach { $0() }
  }
}

enum SiriMedia {
  static let resolveTimeout: TimeInterval = 5
  static let actionTimeout: TimeInterval = 10

  static func query(_ search: INMediaSearch?) -> [String: Any] {
    guard let search else { return [:] }
    var query: [String: Any] = [:]
    if let name = search.mediaName ?? search.genreNames?.first { query["name"] = name }
    if let artist = search.artistName { query["artist"] = artist }
    if let album = search.albumName { query["album"] = album }
    guard !query.isEmpty else { return [:] }
    query["focus"] = focus(search.mediaType)
    return query
  }

  static func focus(_ type: INMediaItemType) -> String {
    switch type {
    case .artist: return "artist"
    case .album: return "album"
    case .playlist: return "playlist"
    case .song: return "song"
    default: return "any"
    }
  }

  static func itemType(_ type: String?) -> INMediaItemType {
    switch type {
    case "artist": return .artist
    case "album", "download": return .album
    case "playlist", "mix": return .playlist
    case "song": return .song
    default: return .music
    }
  }

  static func item(_ target: [String: Any], title: String? = nil, artist: String? = nil) -> INMediaItem {
    let data = try? JSONSerialization.data(withJSONObject: target)
    return INMediaItem(
      identifier: data.flatMap { String(data: $0, encoding: .utf8) },
      title: title,
      type: itemType(target["type"] as? String),
      artwork: nil,
      artist: artist
    )
  }

  static func target(_ item: INMediaItem?) -> [String: Any]? {
    guard
      let data = item?.identifier?.data(using: .utf8),
      let target = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return nil }
    return target
  }

  static func isCurrentSong(_ search: INMediaSearch?) -> Bool {
    guard let search else { return true }
    return search.reference == .currentlyPlaying || search.mediaName == nil
  }

  static let currentSong = INMediaItem(
    identifier: "current",
    title: nil,
    type: .song,
    artwork: nil
  )

  static func isDone(_ reply: [String: Any]?) -> Bool {
    reply?["status"] as? String == "done"
  }

  static func play(
    _ intent: INPlayMediaIntent,
    completion: @escaping (INPlayMediaIntentResponseCode) -> Void
  ) {
    var arguments = target(intent.mediaItems?.first) ?? query(intent.mediaSearch)
    arguments["shuffle"] = intent.playShuffled ?? false
    SiriBridge.shared.call("play", arguments, timeout: actionTimeout) { reply in
      switch reply?["status"] as? String {
      case "done", nil: completion(.success)
      default: completion(.failure)
      }
    }
  }
}

final class PlayMediaHandler: NSObject, INPlayMediaIntentHandling {
  func resolveMediaItems(
    for intent: INPlayMediaIntent,
    with completion: @escaping ([INPlayMediaMediaItemResolutionResult]) -> Void
  ) {
    let query = SiriMedia.query(intent.mediaSearch)
    if query.isEmpty {
      completion([.success(with: SiriMedia.item(["type": "resume"]))])
      return
    }
    SiriBridge.shared.call("resolve", query, timeout: SiriMedia.resolveTimeout) { reply in
      guard let reply else {
        completion([.success(with: SiriMedia.item(query, title: query["name"] as? String))])
        return
      }
      switch reply["status"] as? String {
      case "done":
        var target: [String: Any] = [:]
        for key in ["type", "id", "context"] { target[key] = reply[key] }
        let subtitle = reply["subtitle"] as? String
        completion([
          .success(
            with: SiriMedia.item(
              target,
              title: reply["title"] as? String,
              artist: subtitle?.isEmpty == false ? subtitle : nil
            )
          )
        ])
      case "signedOut":
        completion([.unsupported(forReason: .loginRequired)])
      case "offline":
        completion([.unsupported(forReason: .serviceUnavailable)])
      default:
        completion([.unsupported()])
      }
    }
  }

  func handle(
    intent: INPlayMediaIntent,
    completion: @escaping (INPlayMediaIntentResponse) -> Void
  ) {
    completion(INPlayMediaIntentResponse(code: .handleInApp, userActivity: nil))
  }
}

final class MediaAffinityHandler: NSObject, INUpdateMediaAffinityIntentHandling {
  func resolveMediaItems(
    for intent: INUpdateMediaAffinityIntent,
    with completion: @escaping ([INUpdateMediaAffinityMediaItemResolutionResult]) -> Void
  ) {
    guard SiriMedia.isCurrentSong(intent.mediaSearch) else {
      completion([.unsupported()])
      return
    }
    completion([.success(with: SiriMedia.currentSong)])
  }

  func resolveAffinityType(
    for intent: INUpdateMediaAffinityIntent,
    with completion: @escaping (INMediaAffinityTypeResolutionResult) -> Void
  ) {
    switch intent.affinityType {
    case .like, .dislike: completion(.success(with: intent.affinityType))
    default: completion(.unsupported())
    }
  }

  func handle(
    intent: INUpdateMediaAffinityIntent,
    completion: @escaping (INUpdateMediaAffinityIntentResponse) -> Void
  ) {
    SiriBridge.shared.call(
      "like",
      ["liked": intent.affinityType == .like],
      timeout: SiriMedia.actionTimeout
    ) { reply in
      completion(
        INUpdateMediaAffinityIntentResponse(
          code: SiriMedia.isDone(reply) ? .success : .failure,
          userActivity: nil
        )
      )
    }
  }
}

final class AddMediaHandler: NSObject, INAddMediaIntentHandling {
  func resolveMediaItems(
    for intent: INAddMediaIntent,
    with completion: @escaping ([INAddMediaMediaItemResolutionResult]) -> Void
  ) {
    guard SiriMedia.isCurrentSong(intent.mediaSearch) else {
      completion([.unsupported()])
      return
    }
    completion([.success(with: SiriMedia.currentSong)])
  }

  func resolveMediaDestination(
    for intent: INAddMediaIntent,
    with completion: @escaping (INAddMediaMediaDestinationResolutionResult) -> Void
  ) {
    guard
      let destination = intent.mediaDestination,
      destination.mediaDestinationType == .playlist,
      let name = destination.playlistName
    else {
      completion(.success(with: .library()))
      return
    }
    SiriBridge.shared.call(
      "resolvePlaylist",
      ["name": name],
      timeout: SiriMedia.resolveTimeout
    ) { reply in
      switch reply?["status"] as? String {
      case "done":
        completion(.success(with: .playlist(reply?["name"] as? String ?? name)))
      case nil:
        completion(.success(with: destination))
      default:
        completion(.unsupported(forReason: .playlistNameNotFound))
      }
    }
  }

  func handle(
    intent: INAddMediaIntent,
    completion: @escaping (INAddMediaIntentResponse) -> Void
  ) {
    let destination = intent.mediaDestination
    let toPlaylist = destination?.mediaDestinationType == .playlist
    SiriBridge.shared.call(
      toPlaylist ? "addToPlaylist" : "like",
      toPlaylist ? ["name": destination?.playlistName ?? ""] : ["liked": true],
      timeout: SiriMedia.actionTimeout
    ) { reply in
      completion(
        INAddMediaIntentResponse(
          code: SiriMedia.isDone(reply) ? .success : .failure,
          userActivity: nil
        )
      )
    }
  }
}

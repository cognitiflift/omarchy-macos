import Foundation

// Omarchy's weather (shell/plugins/panels/weather), natively. Where: the city you set in the panel,
// else wherever geo.omarchy.org (Omarchy's own lookup, from Cloudflare's view of this network)
// places you, so no Location permission is needed. What: Open-Meteo's current conditions and the
// next three days. Refreshes every 15 minutes and on wake; nothing runs in between.

struct WeatherPlace: Codable, Equatable {
  var name: String
  var latitude: Double?
  var longitude: Double?
  var country: String? = nil
  var region: String? = nil          // shown under a search suggestion
  var hasCoordinates: Bool { latitude != nil && longitude != nil }
}

struct WeatherNow { let temp: Double; let feels: Double; let wind: Double; let humidity: Double; let code: Int; let isDay: Bool }
struct WeatherDay: Identifiable { let id: String; let date: Date; let code: Int; let hi: Double; let lo: Double }

final class Weather: ObservableObject {
  static let shared = Weather()

  @Published var now: WeatherNow?
  @Published var days: [WeatherDay] = []
  @Published var place: WeatherPlace?          // where the report is for
  @Published var configured: WeatherPlace?     // set by you; nil = automatic
  @Published var failed = false

  // Location editing (the panel's "Search city" field)
  @Published var editing = false
  @Published var query = "" { didSet { if editing { searchSoon() } } }
  @Published var suggestions: [WeatherPlace] = []
  @Published var selected = 0
  @Published var saving = false
  @Published var focusField = 0   // bumped to put the cursor in the search field

  var onUpdate: (() -> Void)?
  private var timer: Timer?
  private var search: DispatchWorkItem?
  private var started = false
  private let file = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".local/state/omarchy-macos/weather.json")
  // Open-Meteo refuses requests without a User-Agent of their own (Omarchy sends one too).
  private let agent = "omarchy-macos (+https://github.com/prashantkoirala465/omarchy-macos)"

  func start() {
    guard !started else { return }
    started = true
    configured = (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode(WeatherPlace.self, from: $0) }
      .flatMap { $0.name.isEmpty && !$0.hasCoordinates ? nil : $0 }
    refresh()
    timer = Timer.scheduledTimer(withTimeInterval: 15 * 60, repeats: true) { [weak self] _ in self?.refresh() }
  }

  // MARK: fetching

  func refresh() {
    if Demo.on {
      fetch(WeatherPlace(name: "Lisbon", latitude: 38.72, longitude: -9.14, country: "PT")); return
    }
    if let c = configured {
      if c.hasCoordinates { fetch(c); return }
      geocode(c.name) { [weak self] r in
        if let p = r.first { self?.fetch(WeatherPlace(name: c.name, latitude: p.latitude, longitude: p.longitude, country: p.country)) }
        else { self?.fail() }
      }
      return
    }
    get("https://geo.omarchy.org/") { [weak self] j in
      guard let self else { return }
      guard let j, let lat = Self.num(j["latitude"]), let lon = Self.num(j["longitude"]) else { self.fail(); return }
      self.fetch(WeatherPlace(name: j["name"] as? String ?? "", latitude: lat, longitude: lon, country: j["country"] as? String))
    }
  }

  private func fetch(_ p: WeatherPlace) {
    guard let lat = p.latitude, let lon = p.longitude else { fail(); return }
    var u = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
    u.queryItems = [
      .init(name: "latitude", value: String(lat)), .init(name: "longitude", value: String(lon)),
      .init(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
      .init(name: "current", value: "temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"),
      .init(name: "forecast_days", value: "4"), .init(name: "timezone", value: "auto"),
    ]
    get(u.url!.absoluteString) { [weak self] j in
      guard let self else { return }
      guard let j, let cur = j["current"] as? [String: Any], let t = Self.num(cur["temperature_2m"]) else { self.fail(); return }
      let now = WeatherNow(temp: t, feels: Self.num(cur["apparent_temperature"]) ?? t, wind: Self.num(cur["wind_speed_10m"]) ?? 0,
                           humidity: Self.num(cur["relative_humidity_2m"]) ?? 0, code: Self.int(cur["weather_code"]),
                           isDay: Self.int(cur["is_day"], 1) == 1)
      // the next three days after today (the place's today, from its own clock)
      let today = String((cur["time"] as? String ?? "").prefix(10))
      let d = j["daily"] as? [String: Any] ?? [:]
      let times = d["time"] as? [String] ?? [], codes = d["weather_code"] as? [Any] ?? []
      let his = d["temperature_2m_max"] as? [Any] ?? [], los = d["temperature_2m_min"] as? [Any] ?? []
      let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd"; df.locale = Locale(identifier: "en_US_POSIX")
      var days: [WeatherDay] = []
      for i in times.indices where times[i] > today && days.count < 3 && i < codes.count && i < his.count && i < los.count {
        if let date = df.date(from: times[i]), let hi = Self.num(his[i]), let lo = Self.num(los[i]) {
          days.append(WeatherDay(id: times[i], date: date, code: Self.int(codes[i]), hi: hi, lo: lo))
        }
      }
      self.now = now; self.days = days; self.place = p; self.failed = false
      if self.saving { self.saving = false; self.editing = false }
      self.onUpdate?()
    }
  }

  private func fail() {
    failed = true
    saving = false
    onUpdate?()
  }

  private func get(_ url: String, _ done: @escaping ([String: Any]?) -> Void) {
    var r = URLRequest(url: URL(string: url)!, timeoutInterval: 6)
    r.setValue(agent, forHTTPHeaderField: "User-Agent")
    URLSession.shared.dataTask(with: r) { data, resp, _ in
      let ok = (resp as? HTTPURLResponse)?.statusCode == 200
      let j = ok ? data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } : nil
      DispatchQueue.main.async { done(j) }
    }.resume()
  }

  private func geocode(_ name: String, _ done: @escaping ([WeatherPlace]) -> Void) {
    var u = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
    u.queryItems = [.init(name: "name", value: name), .init(name: "count", value: "5"),
                    .init(name: "language", value: "en"), .init(name: "format", value: "json")]
    get(u.url!.absoluteString) { j in
      let rs = (j?["results"] as? [[String: Any]] ?? []).compactMap { r -> WeatherPlace? in
        guard let n = r["name"] as? String, let lat = Self.num(r["latitude"]), let lon = Self.num(r["longitude"]) else { return nil }
        let region = [r["admin1"] as? String, r["country"] as? String].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ")
        return WeatherPlace(name: n, latitude: lat, longitude: lon, country: r["country_code"] as? String, region: region)
      }
      done(rs)
    }
  }

  // MARK: location editing

  func startEditing() {
    query = configured?.name ?? ""
    suggestions = []; selected = 0; saving = false
    editing = true
  }
  func cancelEditing() { editing = false; suggestions = []; search?.cancel() }

  private func searchSoon() {
    search?.cancel()
    let q = query.trimmingCharacters(in: .whitespaces)
    guard q.count >= 2 else { suggestions = []; return }
    let w = DispatchWorkItem { [weak self] in
      self?.geocode(q) { [weak self] rs in
        guard let self, self.editing, self.query.trimmingCharacters(in: .whitespaces) == q else { return }
        self.suggestions = rs; self.selected = 0
      }
    }
    search = w
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: w)
  }

  /// Enter: the highlighted suggestion, else the typed name; an empty field returns to automatic.
  func commit() {
    let q = query.trimmingCharacters(in: .whitespaces)
    if q.isEmpty { useAutomatic(); return }
    save(suggestions.indices.contains(selected) ? suggestions[selected] : WeatherPlace(name: q))
  }
  func pick(_ p: WeatherPlace) { save(p) }

  func useAutomatic() {
    try? FileManager.default.removeItem(at: file)
    configured = nil; saving = true; suggestions = []
    refresh()
  }

  private func save(_ p: WeatherPlace) {
    var p = p; p.region = nil
    try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    let enc = JSONEncoder(); enc.outputFormatting = [.prettyPrinted, .sortedKeys]
    try? enc.encode(p).write(to: file, options: .atomic)
    configured = p; saving = true; suggestions = []
    refresh()
  }

  // MARK: display

  /// Omarchy picks °F/mph for the US, Liberia and Myanmar (by the report's country, else the locale).
  var imperial: Bool {
    if let c = place?.country?.uppercased(), !c.isEmpty { return ["US", "LR", "MM"].contains(c) }
    return Locale.current.measurementSystem == .us
  }
  func temp(_ c: Double) -> Double { imperial ? c * 9 / 5 + 32 : c }
  var unit: String { imperial ? "°F" : "°C" }
  func tempText(_ c: Double) -> String { "\(Int(temp(c).rounded()))" }
  var windText: String { now.map { imperial ? "\(Int(($0.wind * 0.621371).rounded())) mph" : "\(Int($0.wind.rounded())) km/h" } ?? "" }
  var placeName: String { place?.name ?? configured?.name ?? "" }   // the report's place (Lisbon in demo mode)

  /// Omarchy's `omarchy-weather-status` line, for the right-click notification.
  var statusLine: String {
    guard let n = now else { return "Weather unavailable" }
    let name = placeName.prefix(1).uppercased() + placeName.dropFirst()
    return "\(name)  ·  Temp \(tempText(n.temp))\(unit)  ·  Wind \(windText)"
  }

  // MARK: glyphs (Omarchy's Model.js: Open-Meteo code → wttr code → Nerd Font weather icon)

  static func glyph(_ code: Int, night: Bool = false) -> UInt32 {
    switch code {
    case 0: return night ? 0xE32B : 0xE30D                                   // clear
    case 1, 2: return night ? 0xE32E : 0xE302                                // partly cloudy
    case 3: return 0xE33D                                                    // overcast
    case 45, 48: return night ? 0xE346 : 0xE313                              // fog
    case 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82: return 0xE318   // drizzle, rain
    case 71, 73, 75, 77, 85, 86: return 0xE31A                               // snow
    case 95, 96, 99: return 0xE31D                                           // thunder
    default: return 0xE33D
    }
  }
  var glyph: UInt32 { now.map { Self.glyph($0.code, night: !$0.isDay) } ?? 0xE33D }

  private static func num(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue }
  private static func int(_ v: Any?, _ d: Int = 0) -> Int { (v as? NSNumber)?.intValue ?? d }
}

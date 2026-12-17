import AVFoundation

enum AmbienceLevel: Int, CaseIterable {
    case off, soft, normal

    var title: String { ["Off", "Soft", "Normal"][rawValue] }
    var gain: Float { [0, 0.48, 0.85][rawValue] }
}

struct AmbienceMix {
    let creek, wind, rain, crickets, birds: Float

    init(_ life: Life, _ sky: Sky) {
        let clouds = (life.front(0.22) + life.front(0.62)) / 2
        let showers = (life.front(0.22, rain: true) + life.front(0.62, rain: true)) / 2
        let winter = sky.weight(.winter)
        let night = max(sky.night, life.eclipse * 0.8)
        let fire = life.event == .fire ? 0.55 : 1.0
        creek = Float(0.046 * (1 - 0.57 * winter) * (1 - 0.34 * showers))
        // The field recording already contains gusts. Only follow slower weather changes.
        wind = Float(0.105 + 0.11 * clouds + 0.025 * winter - 0.025 * night)
        rain = Float(0.30 * showers * (1 - 0.95 * winter))
        crickets = Float(0.095 * night * (sky.weight(.summer) + sky.weight(.autumn) * 0.55) * (1 - clouds) * fire)
        birds = Float(0.15 * (1 - night) * (1 - 0.68 * winter) * (1 - clouds) * min(1, life.greenery * 2) * fire)
    }
}

final class Ambience {
    private enum Bed: String, CaseIterable {
        case creek, wind, rain, crickets

        func gain(in mix: AmbienceMix) -> Float {
            switch self {
            case .creek: return mix.creek
            case .wind: return mix.wind
            case .rain: return mix.rain
            case .crickets: return mix.crickets
            }
        }
    }

    private var beds: [Bed: AVAudioPlayer] = [:]
    private var birdCall: AVAudioPlayer?
    private var nextCall = 0.0
    static let calls = ["nuthatch", "nuthatch2", "nuthatch3", "flycatcher", "flycatcher2", "flycatcher3"]
    private var recentCalls: [String] = []
    private var callGain: Float = 1
    private var fadeOut: DispatchWorkItem?

    func bird(at time: Double, audible: Bool) -> String? {
        guard audible else { nextCall = 0; return nil }
        if nextCall == 0 { nextCall = time + Double.random(in: 10...30) }
        guard time >= nextCall, birdCall?.isPlaying != true else { return nil }
        nextCall = time + Double.random(in: 30...70)
        guard let name = Self.calls.filter({ !recentCalls.contains($0) }).randomElement() else { return nil }
        recentCalls.append(name)
        if recentCalls.count > 3 { recentCalls.removeFirst() }
        return name
    }

    private func player(named name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a", subdirectory: "Ambience")
        else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }

    func update(_ life: Life, _ sky: Sky, level: AmbienceLevel, at time: Double) {
        fadeOut?.cancel()
        fadeOut = nil
        let mix = AmbienceMix(life, sky)
        for bed in Bed.allCases {
            let gain = bed.gain(in: mix) * level.gain
            if beds[bed] == nil && gain > 0.004, let player = player(named: bed.rawValue) {
                player.numberOfLoops = -1
                player.volume = 0
                if bed == .creek { player.pan = -0.12 }
                beds[bed] = player
            }
            guard let player = beds[bed] else { continue }
            if gain > 0.004 && !player.isPlaying {
                player.volume = 0
                player.currentTime = Double.random(in: 0...max(0, player.duration - 0.5))
                player.play()
            } else if gain <= 0.004 && player.volume <= 0.005 {
                player.stop()
            }
            if player.isPlaying { player.setVolume(gain, fadeDuration: bed == .rain ? 0.8 : 1.6) }
        }

        let birds = mix.birds * level.gain
        if birdCall?.isPlaying == true { birdCall?.setVolume(birds * callGain, fadeDuration: 0.4) }
        guard let name = bird(at: time, audible: birds > 0.018) else { return }
        birdCall = player(named: name)
        callGain = Float.random(in: 0.55...1)
        birdCall?.pan = Float.random(in: -0.62...0.62)
        birdCall?.volume = birds * callGain
        birdCall?.play()
    }

    func suspend() {
        guard fadeOut == nil else { return }
        let players = Array(beds.values) + [birdCall].compactMap { $0 }
        for player in players { player.setVolume(0, fadeDuration: 0.30) }
        let work = DispatchWorkItem { [weak self] in
            for player in players { player.stop() }
            self?.fadeOut = nil
        }
        fadeOut = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
        nextCall = 0
    }
}

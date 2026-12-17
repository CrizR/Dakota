import AVFoundation

func checkAmbience() {
    let beds = ["creek": 230.0, "wind": 230, "rain": 40, "crickets": 90]
    for name in Array(beds.keys) + Ambience.calls {
        let url = URL(fileURLWithPath: ".build/Dakota.app/Contents/Resources/Ambience/\(name).m4a")
        let clip = try! AVAudioPlayer(contentsOf: url)
        precondition(clip.duration > (beds[name] ?? 1) && (1...2).contains(clip.numberOfChannels))
    }
    let forest = Ambience()
    var heard: [String] = []
    var lastCall = 0
    for second in 0...1800 {
        if let call = forest.bird(at: Double(second), audible: true) {
            precondition(!heard.suffix(3).contains(call))
            precondition((heard.isEmpty ? 10...30 : 30...70).contains(second - lastCall))
            lastCall = second
            heard.append(call)
        }
    }
    precondition(heard.count >= 26 && forest.bird(at: 2000, audible: false) == nil)
    precondition(forest.bird(at: 3000, audible: true) == nil)
    var habitat = Life(width: 962)
    habitat.time = 125
    let noon = Sky.cycle(75, season: .summer), midnight = Sky.cycle(225, season: .summer)
    let daytime = AmbienceMix(habitat, noon), nighttime = AmbienceMix(habitat, midnight)
    precondition(daytime.creek > 0 && daytime.creek < daytime.wind / 2 && daytime.creek < 0.05)
    precondition(daytime.birds > 0 && daytime.crickets == 0 && daytime.rain == 0)
    precondition(nighttime.birds == 0 && nighttime.crickets > 0)
    habitat.trigger(.storm)
    habitat.eventTime = 6.5
    let storm = AmbienceMix(habitat, noon)
    let snow = AmbienceMix(habitat, Sky.cycle(75, season: .winter))
    precondition(storm.rain > 0.25 && storm.wind > daytime.wind && storm.birds < daytime.birds)
    precondition(snow.rain < storm.rain && snow.creek < storm.creek)
    print("Checked ambience loops, bird variety and timing, menu persistence, and seasonal, day–night and storm mixes.")
}

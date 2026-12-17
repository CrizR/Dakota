import AppKit

NSApplication.shared.setActivationPolicy(.accessory)
let hours = [0.0, 75, 150, 225, 300].map { Sky.cycle($0, season: .winter) }
precondition(hours.map { $0.hour } == [6, 12, 18, 0, 6])
precondition(hours[1].night == 0 && hours[1].sunY == -53 && hours[3].night == 1)

checkPlacement()
checkConstruction()
checkHazards()
checkJournal()
checkObservations()
checkMenu(hours)
checkAmbience()
checkScene(hours)
generateIcon()
print("Dakota checks passed.")

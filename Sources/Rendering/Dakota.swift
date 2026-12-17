import AppKit

// Keep the same pixel edges in the Dock, journal, magnifier and app icon.
struct Portrait {
    static let dakota = Portrait(
        [
            "        ##               ",
            "     ###ab#  ####        ",
            "    #aaaaba##bbba##      ",
            "  ###bbbaaaaabbaaab##    ",
            " #aabbaaahhaabaahhaah#   ",
            "  #aaahhaahaahhaaahha##  ",
            " #aahhaabhaahhhhaabbah#  ",
            " #hhhaabhaahhbaahhha##   ",
            "##haahhhahhhbmmmahmp#    ",
            " #hahhaahhhmpsssbmssp#   ",
            "  #hahhhahmpppssssssp#   ",
            " #hhhahhbpaaabpssspbap#  ",
            " #ahhhhbpbhhhbpssssaap#  ",
            "  #hpmhbpppppppssspppp#  ",
            "  #pspbhpsw##ssppsw##s#  ",
            "  #pmphhpsw##ssmpsw##p#  ",
            "  #hpphhabpppsspplpmpb#  ",
            "  ##hhhahaaabbpmppbbah#  ",
            "   #hahhaahhahbmmbaaah#  ",
            "   #hhahhahaaahhhhphhh#  ",
            "    #hhbahhahhmppp#hah#  ",
            "     #hahhaaahhhhhhaa#   ",
            "      ##hhaahhhaahahh#   ",
            "        #hhahhhahhh##    ",
            "         ###hhhhhh#      ",
        ],
        closed: [
            " #ahhhhbpbhhhbpssssaap#  ",
            "  #hpmhbpppppppssspppp#  ",
            "  #pspbhpssssssppssssp#  ",
            "  #pmphhp####ssmps###p#  ",
            "  #hpphhabpppsspplpmpb#  ",
        ])
    static let partner = Portrait(
        [
            "          #######        ",
            "       ###arrroora##     ",
            "     ##broodrooroorb#    ",
            "    #arooddororbroorb#   ",
            "   #broooorrobrabroorb#  ",
            "  #broorrrrbbammmarrob#  ",
            "  #rorrroobamplllpbrorb# ",
            " #broororbmpslllllpmrob# ",
            " #roorrbmpsssllllllpbrb# ",
            " #robwbpssssssllssssprb# ",
            " #rbwgwbbaabsssssbaasmb# ",
            " #brbwbpbsssbslllbssbmb# ",
            " #orbb#psssssslllssssbb# ",
            " #rrbpm######psllsp###b# ",
            " #rbpsmbwwiw#wslsswiw#b# ",
            " #rbmpmpwtiiesslpswiieb# ",
            " #orbgmpsweevsslpseevpb# ",
            " #brbwmpfffssslmpssffmb# ",
            " #brbgampssssssssssppab# ",
            " #rorbrbmpsssnsssnspmar# ",
            " #brorbabmpsssnnnspmabr# ",
            " #abrorrabmpsssllspabro# ",
            "  #arrobbaaampssspaabor# ",
            "  #abrobraaahpppphaarrb# ",
            "  #brrbaa#   #### #brr#  ",
        ],
        closed: [
            " #orbbmpsssssslllsssspb# ",
            " #rrbpmpssssssllssssspb# ",
            " #rbpsm#ssssssslsssss#b# ",
            " #rbmpmp#####sslps###pb# ",
            " #orbgmpssssssslpsssspb# ",
        ])

    private let frames: [CGImage]

    private init(_ rows: [String], closed: [String]) {
        let palette: [Character: Int] = [
            "#": ink, "h": 0x362433, "a": 0x543239, "b": 0x764032, "d": 0xe59956,
            "r": 0xa94129, "o": 0xe37740, "m": 0xc2694e,
            "p": 0xed9966, "s": 0xffc28b, "l": 0xffda9f, "n": 0xb33e4d,
            "i": 0x142337, "t": 0x318780, "w": 0xfff3d7, "g": gold,
            "e": 0x28816e, "v": 0x81dab2, "f": 0xf28e79,
        ]
        precondition(
            rows.count == 25 && closed.count == 5
                && (rows + closed).allSatisfy {
                    $0.count == 25 && $0.allSatisfy { $0 == " " || palette[$0] != nil }
                })
        frames = [false, true].map { blink in
            let bitmap = CGContext(
                data: nil, width: 25, height: 25, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let art = Art(c: bitmap)
            for (y, base) in rows.enumerated() {
                let row = blink && (12...16).contains(y) ? closed[y - 12] : base
                for (x, key) in row.enumerated() where key != " " {
                    art.box(x, y, 1, 1, palette[key]!)
                }
            }
            return bitmap.makeImage()!
        }
    }

    func draw(_ c: CGContext, blink: Bool) {
        c.draw(frames[blink ? 1 : 0], in: CGRect(x: -12, y: 0, width: 25, height: 25))
    }
}

private let silver = [
    (-6, 12), (-5, 18), (-4, 19), (8, 21), (-2, 21), (0, 22),
    (7, 22), (3, 23), (-7, 10), (-5, 11), (5, 22), (-3, 20),
]

extension Art {
    func man(_ life: Life, lift: CGFloat = 0, landing: Double = 0, inspection: Double = 0, speech: Double = 0) {
        let stride = life.position * (life.left ? -0.165 : 0.165)
        let pace = life.walking ? min(1, abs(Double(life.destination) - life.position) / 12) : 0
        let step = 6 * sin(stride) * pace
        let act = life.activity
        let perch = life.perch
        let waving = act == .wave && lift == 0
        let sit =
            lift == 0
            && (perch > 0.9 || (life.resting && act == nil) || act == .read || act == .nap || act == .sunset
                || act == .fish)
        let building = life.working || act == .build || act == .mend || act == .wood
        let reading = sit && act == .read
        let swing = life.hammerPhase
        let strike = building ? pow(0.5 - 0.5 * cos(swing * 2 * Double.pi), 3) : 0
        let windup = building ? pow(max(0, sin(swing * 2 * Double.pi)), 2) : 0
        c.saveGState()
        defer { c.restoreGState() }
        c.setShouldAntialias(true)
        c.interpolationQuality = abs(c.ctm.a) > 1.5 ? .none : .low
        if life.complete { c.setAlpha(max(0, min(1, (32 - life.finale) / 2))) }
        let stomp = life.angry && perch == 0 ? abs(sin(life.eventTime * 9)) * 4 : 0
        let swim = act == .swim ? max(0, min(1, life.visit, 12 - life.visit)) : 0
        if swim > 0 { c.clip(to: CGRect(x: 0, y: -72, width: Double(life.width * 2), height: 214 - 20 * swim)) }
        c.translateBy(
            x: life.position * 2 + life.swimOffset * swim, y: 137 - 78 * perch + swim * (5 + 1.6 * sin(life.visit * 5)))
        if life.left { c.scaleBy(x: -1, y: 1) }
        oval(-13, -2, 27, 4, ink, 0.36 - lift * 0.005)
        c.translateBy(x: 0, y: -stomp - 2 * lift)
        if landing > 0 { c.scaleBy(x: 1 + landing * 0.52, y: 1 - landing * 0.96) }
        if act == .nap {
            c.translateBy(x: 19, y: (life.improvements ?? 0) >= 2 ? -19 + sin(life.time * 2) : -11)
            c.rotate(by: -1.45)
        } else if act == .sunset {
            c.translateBy(x: 0, y: -14)
        }
        for side in [-1.0, 1.0] {
            let x = sit ? 4 + side * 4 : side * 3 + side * step
            let foot = lift > 0 ? side + 1 : max(0, side * cos(stride)) * 4 * pace
            c.saveGState()
            c.translateBy(x: x, y: -foot)
            box(-3, -10, 7, 9, ink)
            box(-2, -9, 4, 6, 0x384866)
            box(-2, -6, 5, 2, 0x697995)
            box(-3, -4, 9, 4, ink)
            box(-2, -4, 5, 2, cedar)
            box(2, -3, 3, 1, honey)
            c.restoreGState()
        }
        let bend =
            act == .sow || act == .harvest || act == .snowman
            ? 9 * pow(sin(life.visit * 1.57), 4)
            : life.gathering ? 7 * pow(sin(life.taskFraction * 5 * Double.pi), 4) : 0
        let bob = 2.6 * pace * pow(cos(stride), 2) + (1 - pace) * 1.1 * sin(life.time * 3.4)
        c.translateBy(x: 1.8 * strike - windup, y: (sit ? 4 : 0) - bob + bend + 2 * strike - windup)
        c.rotate(by: 0.027 * bend + 0.10 * strike - 0.07 * windup + pace * 0.095)
        if act == .peek { c.rotate(by: 0.71 * (0.5 - 0.5 * cos(life.visit * .pi / 6))) }
        if act == .sunset || life.complete { c.rotate(by: -0.14) }
        // Cropped leather jacket, dark henley and a knotted trail scarf.
        let leather = life.book?.heir == true ? 0x286965 : 0x93412b
        let seam = life.book?.heir == true ? 0x54a393 : 0xd4773c
        box(-9, -23, 19, 16, ink)
        box(-8, -21, 17, 13, leather)
        box(-6, -18, 4, 9, 0x5b2b2b)
        box(-7, -16, 5, 1, seam)
        box(-5, -15, 1, 1, gold)
        box(-7, -11, 5, 1, seam, 0.65)
        box(6, -15, 2, 6, seam, 0.54)
        box(7, -14, 1, 2, cream, 0.49)
        box(-8, -9, 17, 2, umber)
        box(-1, -19, 6, 11, 0x213447)
        box(0, -18, 3, 6, 0x375061)
        box(1, -15, 1, 1, cream)
        box(0, -9, 4, 2, honey)
        box(1, -9, 2, 1, ink)
        shape(seam, -8, -21, -4, -23, 0, -14, -6, -18, -4, -19)
        shape(seam, 9, -21, 6, -22, 4, -14, 9, -19, 7, -19)
        let end = -16 + 2 * sin(life.time * 5) - 2 * pace
        shape(0x972d29, -5, -23, -16, end, -12, end + 3, -4, -19)
        shape(0xe54a28, -5, -22, -16, end, -11, end + 1, -4, -20)
        shape(0xd74526, -8, -23, 8, -23, 3, -17, -6, -20)
        shape(0xa32c28, -6, -20, 1, -20, 7, -22, 3, -17)
        box(-7, -22, 8, 2, 0xff883c)
        box(-6, -21, 4, 1, 0xffbc63)
        box(4, -21, 2, 1, 0xff9252)
        // Back sleeve and cuff
        c.saveGState()
        if !life.carrying { c.translateBy(x: step * 0.55, y: 0) }
        box(-11, -20, 7, 11, ink)
        box(-10, -19, 5, 7, leather)
        box(-10, -19, 4, 2, seam)
        box(-10, -15, 5, 2, umber)
        box(-10, -13, 5, 2, seam)
        box(-9, -11, 4, 3, 0xed9966)
        c.restoreGState()
        c.saveGState()
        if !life.carrying { c.translateBy(x: -step * 0.68 + bend * 0.45, y: 1.3 * strike - 3 * windup + bend * 0.65) }
        box(7, -20, 5, 9, ink)
        box(7, -19, 4, 6, leather)
        box(8, -19, 3, 2, seam)
        if waving {
            let f = min(1, life.visit, 12 - life.visit)
            c.translateBy(x: 10, y: -18)
            c.rotate(by: (-2.3 + 0.42 * sin(life.visit * 7)) * f)
            c.translateBy(x: -10, y: 18)
            box(7, -15, 6, 10, ink)
            box(8, -14, 4, 8, leather)
            box(7, -8, 6, 3, cedar)
            oval(7, -6, 7, 7, 0xffbc80)
        }
        if building {
            c.saveGState()
            c.translateBy(x: 14, y: -14)
            c.rotate(by: 0.08 - 0.42 * windup + strike * 1.5)
            box(-1, -13, 3, 15, ink)
            box(0, -11, 1, 12, honey)
            if act == .wood {
                shape(0x596978, -5, -15, 2, -16, 8, -19, 8, -7, 1, -11, -5, -11)
                shape(0xe0eae2, 6, -18, 8, -19, 8, -7, 6, -9)
            } else {
                box(-4, -15, 10, 6, ink)
                box(-3, -14, 8, 3, 0xadb8b0)
                box(3, -14, 2, 2, cream)
            }
            c.restoreGState()
            if (0.48...0.94).contains(swing) {
                let age = (swing - 0.48) / 0.46
                for i in 0...3 {
                    let n = Double(i)
                    oval(
                        26 + age * (n * 7 - 7), -14 - age * (27 + n * 3) + age * age * 34, 3, 2,
                        i % 2 == 0 ? gold : honey, 1 - age)
                }
            }
        }
        if life.angry && perch == 0 {
            for side in [-1, 1] {
                let x = side * 14, y = -29 + Int(4 * sin(life.eventTime * 12))
                box(x - 2, y, 5, -14 - y, ink)
                box(x - 1, y, 3, -16 - y, leather)
                box(x - 3, y - 3, 7, 7, ink)
                box(x - 2, y - 2, 5, 5, honey)
            }
        } else if life.carrying && life.stone {
            box(-8, -17, 21, 8, ink)
            box(-6, -18, 16, 7, 0x737581)
            box(-3, -18, 11, 2, 0xc4c7ba)
        } else if life.carrying {
            if life.stage == 11 && (2...6).contains(life.course) {
                box(-25, -20, 50, 6, umber)
                box(-24, -19, 48, 3, honey)
                box(-23, -18, 46, 1, cedar)
                for x in [-13, 10] { box(x, -20, 2, 10, ink) }
            }
            box(-16, -17, 34, 7, umber)
            box(-15, -16, 32, 4, cedar)
            box(-15, -16, 32, 1, honey)
            box(-11, -14, 8, 1, bark)
            box(-8, -13, 5, 3, honey)
        }
        if life.gathering && !life.stone { saw(life.taskFraction) }
        let reach = building ? 3 : 0
        box(8, -16, 6 + reach, 6, ink)
        box(9, -15, 4 + reach, 4, 0xffba7b)
        c.restoreGState()
        if reading {
            let turn = max(0, min(1, life.visit.truncatingRemainder(dividingBy: 3) - 1.9))
            shape(ink, 1, -15, 9, -13, 19, -16, 18, -6, 9, -4, 1, -6)
            shape(0x216257, 2, -14, 9, -12, 18, -15, 17, -7, 9, -5, 2, -7)
            shape(cream, 2, -16, 9, -14, 17, -17, 17, -14, 9, -12, 2, -14)
            shape(0xe2c792, 9, -13, 9 + 8 * cos(turn * .pi), -16 - 5 * sin(turn * .pi), 9, -16)
            box(8, -12, 2, 6, honey)
            box(0, -10, 4, 4, 0xffbc80)
            box(16, -10, 4, 4, 0xffbc80)
        }
        c.translateBy(x: strike, y: -45)
        c.rotate(
            by: 0.04 * sin(life.time * 3.4) + strike * 0.08 - 0.04 * pace * sin(stride)
                + (inspection > 0 ? 0.19 + 0.09 * sin(inspection * 5) : 0))
        let talking = speech > 0 && !life.angry && act != .nap
        if perch > 0 { c.rotate(by: perch * 0.31) }
        if act == .stars { c.rotate(by: -0.24) }
        if reading && !talking { c.rotate(by: 0.13 + 0.04 * sin(life.time * 2)) }
        if talking {
            c.translateBy(x: 0, y: 18)
            c.rotate(by: speech * (-0.15 + 0.045 * sin(life.time * 9)))
            c.translateBy(x: 0, y: -18)
        }
        let blink = act == .nap || life.time.truncatingRemainder(dividingBy: 5.2) < 0.17
        Portrait.dakota.draw(c, blink: blink)
        if talking || waving {
            if !blink {
                box(-3, 10, 5, 3, 0xffc28b)
                box(-3, 10, 5, 1, ink)
                box(-1, 14, 1, 1, cream)
            }
            if talking && sin(life.time * 21) + sin(life.time * 13) > 0.1 {
                box(2, 19, 5, 3, ink)
                box(3, 19, 4, 1, cream)
                box(3, 21, 3, 1, 0xe68568)
            }
        }
        if life.angry && perch == 0 {
            box(0, 12, 3, 2, ink)
            box(5, 12, 3, 2, ink)
            box(2, 19, 6, 3, ink)
            box(3, 20, 4, 1, 0xff6d52)
            box(10, -7, 2, 5, 0xf45d41)
            box(13, -6, 4, 2, 0xf45d41)
        }
        if perch > 0.9 {
            for x in [-3, 6] { box(x, 13, 4, 2, ink) }
            box(3, 19, 4, 2, ink)
        }
        if life.complete {
            let age = max(0, min(1, (life.finale - 10) / 13))
            box(-8, 9, 3, 4, 0xdfdfcb, age)
            box(-6, 17, 2, 3, 0xd8cabe, age)
            box(-3, 20, 3, 2, 0xc2b6aa, age)
            box(0, 22, 8, 2, 0xe7e1ce, age)
        }
        for (x, y) in silver.prefix(life.years) { box(x, y, 1, 2, 0xcec3b3) }
        if perch == 0 && life.years >= 3 && life.event == .storm && lift == 0 {
            // After a few storms he takes to wearing the soup pot.
            box(-12, -3, 24, 10, ink)
            box(-10, -2, 20, 8, 0x587584)
            box(-13, 5, 27, 2, 0xb8d4cf)
            box(10, 2, 14, 3, ink)
        }
    }
}

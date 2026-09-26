func fields(_ line: String, separatedBy separator: Character = ":") -> [String] {
    var result: [String] = []
    var current = ""
    for character in line {
        if character == separator {
            result.append(current)
            current = ""
        } else {
            current.append(character)
        }
    }
    result.append(current)
    return result
}

let rawManifest = [
    "crate:101:120",
    "container:KZ-ALM-7:340",
    "livestock:lab mice:12:2",
    "???-corrupted-line",
    "crate:102:75",
    "container:KZ-ALM-9:410",
    "livestock:ficus:3:5",
    "crate:103:260",
    "crate:104:abc",
    ""
]

let deckReadings: [(deck: String, oxygen: Int)] = [
    (deck: "bridge",     oxygen: 78),
    (deck: "lab",        oxygen: 64),
    (deck: "greenhouse", oxygen: 55),
    (deck: "cargo",      oxygen: 12),
    (deck: "medbay",     oxygen: 90),
    (deck: "engine",     oxygen: 41)
]

let crewData: [(name: String, deck: String, oxygen: Int)] = [
    (name: "Timur",   deck: "engine", oxygen: 62),
    (name: "Dana",    deck: "lab",    oxygen: 48),
    (name: "Aigerim", deck: "bridge", oxygen: 91),
    (name: "Nurlan",  deck: "cargo",  oxygen: 17)
]

print("ALMA-7 recorder online: \(rawManifest.count) manifest lines, \(deckReadings.count) readings, \(crewData.count) crew records.")






enum Deck: String, CaseIterable {
    case bridge, lab, cargo, medbay, engine

  
  
    var evacuationPriority: Int {
        switch self {
        case .bridge: return 1
        case .medbay: return 2
        case .lab:    return 3
        case .engine: return 4
        case .cargo:  return 5
        }
    }
}

print("--- 1.1 Deck ---")
for deck in Deck.allCases {
    print("\(deck.rawValue): priority \(deck.evacuationPriority)")
}
print(Deck(rawValue: "lab") as Any)     
print(Deck(rawValue: "attic") as Any)   

enum AlarmLevel: Int {
    case green = 0
    case yellow, orange, red

  
  
    static func level(forTotalMass mass: Int) -> AlarmLevel {
        return AlarmLevel(rawValue: min(max(mass, 0) / 500, 3)) ?? .green
    }
}

print("--- 1.2 AlarmLevel ---")
print(AlarmLevel.level(forTotalMass: 0))     
print(AlarmLevel.level(forTotalMass: 940))   
print(AlarmLevel.level(forTotalMass: 1500))  
print(AlarmLevel.level(forTotalMass: 4000))  
print(AlarmLevel.red.rawValue)               



enum ManifestEntry {
    case crate(id: Int, massKg: Int)
    case container(code: String, massKg: Int)
    case livestock(species: String, count: Int, massPerUnitKg: Int)
    case unknown(raw: String)
}

func parseEntry(_ line: String) -> ManifestEntry {
    let parts = fields(line)
    guard let tag = parts.first else { return .unknown(raw: line) }

    switch (tag, parts.count) {
    case ("crate", 3):
        if let id = Int(parts[1]), let massKg = Int(parts[2]) {
            return .crate(id: id, massKg: massKg)
        }
    case ("container", 3):
        if parts[1].isEmpty == false, let massKg = Int(parts[2]) {
            return .container(code: parts[1], massKg: massKg)
        }
    case ("livestock", 4):
        if parts[1].isEmpty == false, let count = Int(parts[2]), let perUnit = Int(parts[3]) {
            return .livestock(species: parts[1], count: count, massPerUnitKg: perUnit)
        }
    default:
        break
    }
    return .unknown(raw: line)
}

func mass(of entry: ManifestEntry) -> Int {
    switch entry {
    case .crate(_, let massKg):
        return massKg
    case .container(_, let massKg):
        return massKg
    case .livestock(_, let count, let massPerUnitKg):
        return count * massPerUnitKg
    case .unknown:
        return 0
    }
}

print("--- 2.2 / 2.3 Manifest ---")
var manifestEntries: [ManifestEntry] = []
for line in rawManifest {
    manifestEntries.append(parseEntry(line))
}

var totalMass = 0
var unknownCount = 0
for entry in manifestEntries {
    print("\(entry) -> \(mass(of: entry)) kg")
    totalMass += mass(of: entry)
    if case .unknown = entry {
        unknownCount += 1
    }
}
print("Total mass: \(totalMass) kg, unknown lines: \(unknownCount)")

let A = totalMass



struct CrewSnapshot {
    let name: String
    var deck: Deck
    var oxygen: Int

  
    mutating func breathe(_ amount: Int) {
        oxygen = max(0, oxygen - amount)
    }

    mutating func move(to deck: Deck) {
        self.deck = deck
    }

  
    mutating func reviveInMedbay() {
        self = CrewSnapshot(name: name, deck: .medbay, oxygen: 100)
    }

    static func rookie(named name: String) -> CrewSnapshot {
        return CrewSnapshot(name: name, deck: .bridge, oxygen: 100)
    }
}

func makeRoster(from records: [(name: String, deck: String, oxygen: Int)]) -> [CrewSnapshot] {
    var result: [CrewSnapshot] = []
    for record in records {
        guard let deck = Deck(rawValue: record.deck) else {
            print("Warning: \(record.name) is on unknown deck '\(record.deck)', skipped")
            continue
        }
        result.append(CrewSnapshot(name: record.name, deck: deck, oxygen: record.oxygen))
    }
    return result
}

let crewRoster: [CrewSnapshot] = makeRoster(from: crewData)

func findSnapshot(named name: String, in list: [CrewSnapshot]) -> CrewSnapshot? {
    for member in list {
        if member.name == name { return member }
    }
    return nil
}

print("--- 3.1 / 3.2 CrewSnapshot ---")
for member in crewRoster {
    print("\(member.name) on \(member.deck.rawValue), oxygen \(member.oxygen)")
}
let testRoster = makeRoster(from: [
    (name: "Ghost", deck: "attic", oxygen: 50),
    (name: "Test",  deck: "lab",   oxygen: 50)
])
print("test roster size: \(testRoster.count)")  

var demoMember = CrewSnapshot.rookie(named: "Demo")
print("rookie:", demoMember)
demoMember.breathe(150)
print("after breathe(150):", demoMember.oxygen)  
demoMember.move(to: .cargo)
demoMember.reviveInMedbay()
print("after revive:", demoMember)

func drainPlain(_ snapshot: CrewSnapshot) -> Int {
    var local = snapshot         
    local.breathe(30)
    return local.oxygen
}

func drainInPlace(_ snapshot: inout CrewSnapshot) {
    snapshot.breathe(30)
}

print("--- 3.3 Value semantics ---")
var original = CrewSnapshot(name: "Timur", deck: .engine, oxygen: 62)

var copyOfOriginal = original
print("copy, before: original = \(original.oxygen), copy = \(copyOfOriginal.oxygen)")
copyOfOriginal.breathe(10)
copyOfOriginal.move(to: .lab)
print("copy, after:  original = \(original.oxygen) on \(original.deck.rawValue), copy = \(copyOfOriginal.oxygen) on \(copyOfOriginal.deck.rawValue)")

print("plain func, before: original = \(original.oxygen)")
let insideResult = drainPlain(original)
print("plain func, inside the function it became \(insideResult); after: original = \(original.oxygen)")

print("inout, before: original = \(original.oxygen)")
drainInPlace(&original)
print("inout, after:  original = \(original.oxygen)")



final class TeleportPod {
    let id: String
    var chargeLevel: Int
    var occupant: CrewSnapshot?

  
  
  
  
    init(id: String, chargeLevel: Int) {
        self.id = id
        self.chargeLevel = chargeLevel
        self.occupant = nil
    }

  
    deinit {
        print("deinit: pod \(id) is gone")
    }

  
    func load(_ crew: CrewSnapshot) -> Bool {
        guard occupant == nil, chargeLevel >= 20 else { return false }
        occupant = crew
        return true
    }

  
    func fire() -> CrewSnapshot? {
        guard let passenger = occupant else { return nil }
        chargeLevel -= 20
        occupant = nil
        return passenger
    }
}

print("--- 4.2 Charge ledger ---")
let pod = TeleportPod(id: "P-1", chargeLevel: 100)
var step = 1
for name in ["Timur", "Dana", "Nurlan"] {
    guard let member = findSnapshot(named: name, in: crewRoster) else {
        print("No such crew member: \(name)")
        continue
    }
    let loaded = pod.load(member)
    let sent = pod.fire()
    print("Step \(step): load \(name) -> \(loaded), fire -> \(sent?.name ?? "nobody"), charge = \(pod.chargeLevel)")
    step += 1
}
let emptyShot = pod.fire()
print("Step 4: fire empty pod -> \(emptyShot?.name ?? "nobody"), charge = \(pod.chargeLevel)")

let C = pod.chargeLevel

print("--- 4.3 Reference semantics ---")
let pod2 = TeleportPod(id: "P-2", chargeLevel: 100)
let alias = pod2
print("pod, before: pod2 = \(pod2.chargeLevel), alias = \(alias.chargeLevel)")
alias.chargeLevel = 35
print("pod, after:  pod2 = \(pod2.chargeLevel), alias = \(alias.chargeLevel)")

var snapshotA = CrewSnapshot.rookie(named: "Dana")
var snapshotB = snapshotA
print("struct, before: A = \(snapshotA.oxygen), B = \(snapshotB.oxygen)")
snapshotB.oxygen = 35
print("struct, after:  A = \(snapshotA.oxygen), B = \(snapshotB.oxygen)")



final class Station {
  
    let callSign: String

  
    var hullIntegrity: Int = 100 {
        willSet {
            print("Hull integrity: \(hullIntegrity) -> \(newValue)")
        }
        didSet {
          
          
            hullIntegrity = min(max(hullIntegrity, 0), 100)
        }
    }

  
    var oxygenByDeck: [Deck: Int]

  
    lazy var fullDiagnostics: String = {
        print("Running full scan...")
        var text = "Station \(self.callSign): hull \(self.hullIntegrity)%"
        for deck in Deck.allCases {
            if let level = self.oxygenByDeck[deck] {
                text += ", \(deck.rawValue) \(level)"
            }
        }
        return text
    }()

  
    var totalOxygen: Int {
        var sum = 0
        for level in oxygenByDeck.values {
            sum += level
        }
        return sum
    }

  
    var averageOxygen: Int {
        get {
            guard oxygenByDeck.count > 0 else { return 0 }
            return totalOxygen / oxygenByDeck.count
        }
        set {
            let decks = Array(oxygenByDeck.keys)
            for deck in decks {
                oxygenByDeck[deck] = newValue
            }
        }
    }

    init(callSign: String, readings: [(deck: String, oxygen: Int)]) {
        self.callSign = callSign
        var built: [Deck: Int] = [:]
        for reading in readings {
            guard let deck = Deck(rawValue: reading.deck) else {
                print("Warning: reading for unknown deck '\(reading.deck)' skipped")
                continue
            }
            built[deck] = reading.oxygen
        }
        self.oxygenByDeck = built
    }
}

print("--- 5.1 Station ---")
let station = Station(callSign: "ALMA-7", readings: deckReadings)
let B = station.averageOxygen    

print("decks tracked: \(station.oxygenByDeck.count)")
print("total oxygen: \(station.totalOxygen)")
print("average oxygen at start-up: \(B)")

let quietStation = Station(callSign: "ALMA-8", readings: [])
print("quiet station created, diagnostics NOT touched, average = \(quietStation.averageOxygen)")

print("before first access to fullDiagnostics")
print(station.fullDiagnostics)      
print("second access:")
print(station.fullDiagnostics)      

station.averageOxygen = 70
print("after setting average = 70: average \(station.averageOxygen), total \(station.totalOxygen)")
print("diagnostics are still the first (cached) text:")
print(station.fullDiagnostics)

print("--- 5.2 hullIntegrity clamp ---")
station.hullIntegrity = 130
print("hull = \(station.hullIntegrity)")   
station.hullIntegrity = -40
print("hull = \(station.hullIntegrity)")   
station.hullIntegrity = 55
print("hull = \(station.hullIntegrity)")   



struct Logbook {
    var entries: [String] = []
    mutating func add(_ entry: String) {  
        entries.append(entry)
    }
}

func demonstrateFixedReports() {
    print("--- 6 Fixed reports ---")

  
    var fixedRoster = crewRoster
    for index in 0..<fixedRoster.count {
        fixedRoster[index].oxygen -= 10
    }
    print("Report 1: \(crewRoster[0].oxygen) -> \(fixedRoster[0].oxygen)")

  
    let podA = TeleportPod(id: "A", chargeLevel: 100)
    let podB = TeleportPod(id: "B-copy", chargeLevel: podA.chargeLevel)
    podB.chargeLevel = 0
    print("Report 2: podA = \(podA.chargeLevel), podB = \(podB.chargeLevel)")

  
    var logbook = Logbook()
    logbook.add("Day ten: teleporter failure")
    logbook.add("Crew relocated")
    print("Report 3: \(logbook.entries.count) entries")

  
    var snapshot = CrewSnapshot.rookie(named: "Dana")
    snapshot.oxygen = 40
    let localPod = TeleportPod(id: "B", chargeLevel: 50)
    localPod.chargeLevel = 10
    print("Report 4: snapshot oxygen \(snapshot.oxygen), pod charge \(localPod.chargeLevel)")
}
demonstrateFixedReports()




final class FlightRecorder {
  
    private var entries: [String] = []

  
  
    private(set) var isSealed = false

  
    internal var entryCount: Int {
        return entries.count
    }

  
    internal var transcript: String {
        var text = ""
        var number = 1
        for entry in entries {
            text += "\(number). \(entry)\n"
            number += 1
        }
        return text
    }

  
    @discardableResult
    internal func add(_ entry: String) -> Bool {
        guard isSealed == false else { return false }
        entries.append(entry)
        return true
    }

  
    internal func seal() {
        isSealed = true
    }

  
  
    fileprivate func entriesForAudit() -> [String] {
        return entries
    }
}

func auditTranscript(of recorder: FlightRecorder) -> String {
    let lines = recorder.entriesForAudit()
    let state = recorder.isSealed ? "SEALED" : "OPEN"
    return "AUDIT [\(state)]: \(lines.count) entries, last: \(lines.last ?? "none")"
}

print("--- 7 FlightRecorder ---")
let recorder = FlightRecorder()
recorder.add("Teleporter online")
recorder.add("Crew transferred")
print("entries: \(recorder.entryCount), sealed: \(recorder.isSealed)")
print(auditTranscript(of: recorder))
recorder.seal()
let acceptedAfterSeal = recorder.add("Tampered entry")
print("add after seal accepted: \(acceptedAfterSeal), entries: \(recorder.entryCount)")
print(recorder.transcript)
print(auditTranscript(of: recorder))




let D = AlarmLevel.level(forTotalMass: A).rawValue
let integrityCode = "\(A)-\(B)-\(C)-\(D)"
print("INTEGRITY CODE: \(integrityCode)")   



print("--- Bonus ---")

var keeper: TeleportPod?
print("before the block")
do {
    let temp = TeleportPod(id: "T-1", chargeLevel: 100)
    keeper = temp                                  
    let lost = TeleportPod(id: "T-2", chargeLevel: 100)
    print("inside the block: created \(temp.id) and \(lost.id)")
}  
print("after the block: T-1 is still alive, because keeper holds it")
keeper = nil   
print("after keeper = nil")

func relation(_ a: TeleportPod, _ b: TeleportPod) -> String {
    if a === b {
        return "same pod (one object, two references)"
    } else if a.id == b.id && a.chargeLevel == b.chargeLevel {
        return "two different pods with equal contents"
    } else {
        return "two different pods"
    }
}

let twin = TeleportPod(id: "P-1", chargeLevel: pod.chargeLevel)
print("pod vs pod:    \(relation(pod, pod))")
print("pod vs twin:   \(relation(pod, twin))")
print("pod vs pod2:   \(relation(pod, pod2))")
print("pod2 vs alias: \(relation(pod2, alias))")


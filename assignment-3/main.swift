



typealias Reading = (sensor: String, value: Int)

func splitOnce(_ line: String, by separator: Character) -> (String, String)? {
    guard let index = line.firstIndex(of: separator) else { return nil }
    let left = String(line[..<index])
    let right = String(line[line.index(after: index)...])
    return (left, right)
}

let rawLog = [
    "O2:87", "TEMP:-12", "O2:9x", "PRESS:101", "TEMP:abc", "O2:",
    "RAD:3", "O2:64", ":55", "TEMP:31", "PRESS:98", "O2:71",
    "RAD:-1", "TEMP:4", "PRESS:1o2", "O2:90"
]

class Tank {
    var level: Int
    init(level: Int) { self.level = level }
}

class Module {
    let name: String
    var oxygenTank: Tank?
    init(name: String, oxygenTank: Tank?) {
        self.name = name
        self.oxygenTank = oxygenTank
    }
}

class CrewMember {
    let name: String
    let role: String
    let priority: Int     
    var module: Module?   
    init(name: String, role: String, priority: Int, module: Module?) {
        self.name = name
        self.role = role
        self.priority = priority
        self.module = module
    }
}

let lab  = Module(name: "Lab",  oxygenTank: Tank(level: 40))
let hab  = Module(name: "Hab",  oxygenTank: Tank(level: 12))
let dock = Module(name: "Dock", oxygenTank: nil)

let crew = [
    CrewMember(name: "Timur",   role: "Engineer",  priority: 3, module: lab),
    CrewMember(name: "Dana",    role: "Scientist", priority: 4, module: dock),
    CrewMember(name: "Aigerim", role: "Commander", priority: 1, module: hab),
    CrewMember(name: "Nurlan",  role: "Pilot",     priority: 2, module: nil)
]

var roster: [String: CrewMember] = [:]
for member in crew { roster[member.name] = member }

print("ALMA-7 systems online: \(rawLog.count) log lines, \(crew.count) crew members.")






func parseReading(_ raw: String) -> Reading? {
    guard let (sensor, valueText) = splitOnce(raw, by: ":"),
          sensor.isEmpty == false,
          let value = Int(valueText),
          value >= 0 || sensor == "TEMP"
    else { return nil }
    return (sensor: sensor, value: value)
}

print("--- 1.1 parseReading ---")
print(parseReading("O2:87") as Any)     
print(parseReading("TEMP:-12") as Any)  
print(parseReading("RAD:-1") as Any)    
print(parseReading(":55") as Any)       
print(parseReading("hello") as Any)     
print(parseReading("O2:") as Any)       

func parseLog(_ lines: [String]) -> (valid: [Reading], invalidCount: Int) {
    var valid: [Reading] = []
    var invalidCount = 0
    for line in lines {
        if let reading = parseReading(line) {
            valid.append(reading)
        } else {
            invalidCount += 1
        }
    }
    return (valid: valid, invalidCount: invalidCount)
}

let parsed = parseLog(rawLog)
let validReadings = parsed.valid
let A = parsed.invalidCount

print("--- 1.2 parseLog ---")
print("valid: \(validReadings.count), invalid: \(A)")
let tiny = parseLog(["O2:1", "bad", "TEMP:-5"])
print("tiny log -> valid: \(tiny.valid.count), invalid: \(tiny.invalidCount)")



func select(_ readings: [Reading], where isIncluded: (Reading) -> Bool) -> [Reading] {
    var result: [Reading] = []
    for reading in readings {
        if isIncluded(reading) {
            result.append(reading)
        }
    }
    return result
}

func values(of readings: [Reading]) -> [Int] {
    var result: [Int] = []
    for reading in readings {
        result.append(reading.value)
    }
    return result
}

let o2Readings = select(validReadings) { $0.sensor == "O2" }
let o2Values = values(of: o2Readings)

print("--- 2.1 select / values ---")
print("O2 values: \(o2Values)")
print("PRESS values: \(values(of: select(validReadings) { $0.sensor == "PRESS" }))")

func stats(of values: [Int]) -> (min: Int, max: Int, average: Double)? {
    guard let first = values.first else { return nil }
    var minValue = first
    var maxValue = first
    var sum = 0
    for v in values {
        if v < minValue { minValue = v }
        if v > maxValue { maxValue = v }
        sum += v
    }
    return (min: minValue, max: maxValue, average: Double(sum) / Double(values.count))
}

func stats(_ values: Int...) -> (min: Int, max: Int, average: Double)? {
    stats(of: values)
}

print("--- 2.2 stats ---")
print(stats(3, 8, 1) as Any)         
print(stats() as Any)                
print(stats(of: o2Values) as Any)
print(stats(of: []) as Any)          

let B = Int(stats(of: o2Values)?.average ?? 0)

func sameOrder(_ a: [Reading], _ b: [Reading]) -> Bool {
    guard a.count == b.count else { return false }
    for i in 0..<a.count {
        if a[i].sensor == b[i].sensor && a[i].value == b[i].value {
            continue
        } else {
            return false
        }
    }
    return true
}

let sorted1 = validReadings.sorted(by: { (a: Reading, b: Reading) -> Bool in
    return a.value > b.value
})
let sorted2 = validReadings.sorted(by: { a, b in
    return a.value > b.value
})
let sorted3 = validReadings.sorted(by: { a, b in a.value > b.value })
let sorted4 = validReadings.sorted(by: { $0.value > $1.value })
let sorted5 = validReadings.sorted { $0.value > $1.value }

print("--- 2.3 Closure Ladder ---")
print(values(of: sorted1))
print("all five match:",
      sameOrder(sorted1, sorted2) && sameOrder(sorted1, sorted3) &&
      sameOrder(sorted1, sorted4) && sameOrder(sorted1, sorted5))



func heatUp(_ t: Int) -> Int { return t + 5 }
func coolDown(_ t: Int) -> Int { return t - 3 }
func hold(_ t: Int) -> Int { return t }

func chooseProtocol(for temp: Int) -> (Int) -> Int {
    if temp < 18 {
        return heatUp
    } else if temp > 24 {
        return coolDown
    } else {
        return hold
    }
}

print("--- 3.1 chooseProtocol ---")
print(chooseProtocol(for: 10)(10))  
print(chooseProtocol(for: 30)(30))  
print(chooseProtocol(for: 20)(20))  

func runUntilStable(from start: Int, maxSteps: Int = 10) -> (finalTemp: Int, steps: Int, isStable: Bool) {
    var temp = start
    var steps = 0
    while (temp < 18 || temp > 24) && steps < maxSteps {
        let protocolFunc = chooseProtocol(for: temp)
        temp = protocolFunc(temp)
        steps += 1
    }
    return (finalTemp: temp, steps: steps, isStable: temp >= 18 && temp <= 24)
}

print("--- 3.2 runUntilStable ---")
print(runUntilStable(from: 31))                 
print(runUntilStable(from: -100, maxSteps: 5))  
print(runUntilStable(from: 20))                 

let tempValues = values(of: select(validReadings) { $0.sensor == "TEMP" })
let lowestTemp = stats(of: tempValues)?.min ?? 20  
let C = runUntilStable(from: lowestTemp).steps



func oxygenLevel(of member: CrewMember) -> Int? {
    return member.module?.oxygenTank?.level
}

print("--- 4.1 oxygenLevel ---")
for member in crew {
    print("\(member.name): \(oxygenLevel(of: member) as Any)")
}

func status(of member: CrewMember) -> String {
    guard let level = oxygenLevel(of: member) else {
        return "\(member.name): no data (\(member.module?.name ?? "open space"))"
    }
    if level < 20 {
        return "\(member.name): \(level)% CRITICAL"
    }
    return "\(member.name): \(level)% OK"
}

print("--- 4.2 status ---")
for member in crew {
    print(status(of: member))
}

@discardableResult
func transferOxygen(from source: inout Int, to target: inout Int, amount: Int) -> Int {
    guard amount > 0 else { return 0 }
    let room = 100 - target
    let actual = max(0, min(amount, source, room))
    source -= actual
    target += actual
    return actual
}

print("--- 4.3 transferOxygen (tests on plain Ints) ---")
var x = 50
var y = 90
print(transferOxygen(from: &x, to: &y, amount: 30), x, y)  
var p = 20
var q = 10
print(transferOxygen(from: &p, to: &q, amount: 50), p, q)  
print(transferOxygen(from: &p, to: &q, amount: -5), p, q)  

if let labTank = lab.oxygenTank, let habTank = hab.oxygenTank {
    let moved = transferOxygen(from: &labTank.level, to: &habTank.level, amount: 30)
    print("Moved \(moved) units from Lab to Hab")
} else {
    print("Transfer impossible: a tank is missing")
}

let D = hab.oxygenTank?.level ?? 0  

print("After transfer:")
for member in crew {
    print(status(of: member))
}

func evacuationOrder(_ names: String..., roster: [String: CrewMember]) -> [String] {
    var found: [CrewMember] = []
    for name in names {
        guard let member = roster[name] else {
            print("Unknown crew member: \(name)")
            continue
        }
        found.append(member)
    }
    found.sort { $0.priority < $1.priority }

    var result: [String] = []
    for member in found {
        result.append(member.name)
    }
    return result
}

print("--- 4.4 evacuationOrder ---")
print(evacuationOrder("Dana", "Ghost", "Aigerim", "Timur", roster: roster))  
print(evacuationOrder("Nurlan", "Timur", roster: roster))                    



func reportOxygen(for member: CrewMember) -> String {
    guard let level = oxygenLevel(of: member) else {
        return "\(member.name): no data"
    }
    return "\(member.name): \(level)%"
}

func firstCritical(in crew: [CrewMember]) -> String? {
    for member in crew {
        if let level = oxygenLevel(of: member), level < 20 {
            return member.name  
        }
    }
    return nil
}

print("--- Level 5 tests ---")
for member in crew {
    print(reportOxygen(for: member))  
}
print("starter crew:", firstCritical(in: crew) as Any)  

let m1 = Module(name: "M1", oxygenTank: Tank(level: 50))
let m2 = Module(name: "M2", oxygenTank: Tank(level: 5))
let m3 = Module(name: "M3", oxygenTank: Tank(level: 3))
let testCrew = [
    CrewMember(name: "NoData",  role: "Test", priority: 1, module: nil),
    CrewMember(name: "Fine",    role: "Test", priority: 2, module: m1),
    CrewMember(name: "First",   role: "Test", priority: 3, module: m2),
    CrewMember(name: "Second",  role: "Test", priority: 4, module: m3)
]
print("two critical:", firstCritical(in: testCrew) as Any)
print("logic bug fixed:", firstCritical(in: testCrew) == "First")

let healthyCrew = [CrewMember(name: "Fine", role: "Test", priority: 1, module: m1)]
print("nobody critical:", firstCritical(in: healthyCrew) as Any)  



let launchCode = "\(A)-\(B)-\(C)-\(D)"
print("LAUNCH CODE: \(launchCode)")  



func makeAlarm(threshold: Int) -> (Int) -> Bool {
    var count = 0
    return { level in
        if level < threshold {
            count += 1
            print("Alarm #\(count)")
            return true
        }
        return false
    }
}

print("--- Bonus ---")
let alarm = makeAlarm(threshold: 20)
print(alarm(12))  
print(alarm(40))  
print(alarm(5))   

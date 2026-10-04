



let fleetData: [(kind: String, id: String, charge: Int)] = [
    (kind: "welder",  id: "W-1", charge: 80),
    (kind: "scanner", id: "S-1", charge: 45),
    (kind: "cargo",   id: "C-1", charge: 100),
    (kind: "welder",  id: "W-2", charge: 15),
    (kind: "scanner", id: "S-2", charge: 60),
    (kind: "tug",     id: "T-1", charge: 50)
]

let sensorData: [(id: String, charge: Int)] = [
    (id: "hull-cam", charge: 12),
    (id: "thermal",  charge: 77)
]

struct LegacyBeacon {
    let name: String
    let signalStrength: Int
}

let beacon = LegacyBeacon(name: "ALMA-BEACON", signalStrength: 8)

print("Fleet registry online: \(fleetData.count) drone records, \(sensorData.count) sensors, beacon \(beacon.name).")






final class PowerCell {
    private var charge: Int

  
    init(charge: Int) {
        self.charge = charge.clamped(to: 0...100)
    }

  
    func level() -> Int {
        return charge
    }

  
    func spend(_ amount: Int) -> Bool {
        guard amount > 0, amount <= charge else { return false }
        charge -= amount
        return true
    }

  
    func recharge(by amount: Int) {
        guard amount > 0 else { return }
        charge += min(amount, 100 - charge)  
    }
}

print("--- Level 1 PowerCell ---")
let cell = PowerCell(charge: 150)
print("start (clamped from 150): \(cell.level())")    
print("spend 30: \(cell.spend(30)), level \(cell.level())")  
print("spend 0: \(cell.spend(0)), spend -5: \(cell.spend(-5)), level \(cell.level())")  
print("spend 500: \(cell.spend(500)), level \(cell.level())")
cell.recharge(by: 50)
print("recharge 50: \(cell.level())")                 
cell.recharge(by: -20)
print("recharge -20: \(cell.level())")                
print("negative start: \(PowerCell(charge: -7).level())")  




class Drone {
    let id: String
    let cell: PowerCell

    init(id: String, cell: PowerCell) {
        self.id = id
        self.cell = cell
    }

    var powerCost: Int { 10 }  

  
    var statusLine: String {
        return "\(id): \(cell.level())% \(cell.level().powerBar)"
    }

  
    func performTask() -> Int { 0 }

  
    var canRunAnotherTask: Bool {
        return cell.level() >= powerCost
    }

    final func runOnce() -> Int {
        guard cell.spend(powerCost) else { return 0 }
        return performTask()
    }
}

final class WelderDrone: Drone {
    override var powerCost: Int { 25 }
    override func performTask() -> Int { 40 }
    func weldSeam() -> String {
        return "\(id) welds a seam"
    }
}

class ScannerDrone: Drone {
    override var powerCost: Int { 10 }
    override func performTask() -> Int { 15 }
    override var statusLine: String {
        return super.statusLine + " [scanner]"  
    }
}

final class CargoDrone: Drone {
    override var powerCost: Int { 20 }
    override func performTask() -> Int { 25 }
}

func makeDrone(kind: String, id: String, charge: Int) -> Drone? {
    let newCell = PowerCell(charge: charge)
    switch kind {
    case "welder":
        return WelderDrone(id: id, cell: newCell)
    case "scanner":
        return ScannerDrone(id: id, cell: newCell)
    case "cargo":
        return CargoDrone(id: id, cell: newCell)
    default:
        return nil
    }
}

func buildFleet(from records: [(kind: String, id: String, charge: Int)]) -> [Drone] {
    var result: [Drone] = []
    for record in records {
        if let drone = makeDrone(kind: record.kind, id: record.id, charge: record.charge) {
            result.append(drone)
        } else {
            print("Warning: unknown drone kind '\(record.kind)' (\(record.id)), skipped")
        }
    }
    return result
}

print("--- Level 2 Fleet ---")
let fleet: [Drone] = buildFleet(from: fleetData)
print("fleet size: \(fleet.count)")
for drone in fleet {
    print(drone.statusLine)
}
let testWelder = WelderDrone(id: "W-test", cell: PowerCell(charge: 100))
print(testWelder.weldSeam())
print("bare drone work: \(Drone(id: "D-0", cell: PowerCell(charge: 100)).runOnce())")  
print("welder runOnce: \(testWelder.runOnce()), charge \(testWelder.cell.level())")    



func runShift(_ fleet: [Drone], rounds: Int) -> Int {
    guard rounds > 0 else { return 0 }
    var total = 0
    var round = 0
    while round < rounds {
        for drone in fleet {
            total += drone.runOnce()
        }
        round += 1
    }
    return total
}

print("--- Level 3 Shift ---")
let A = runShift(fleet, rounds: 3)
print("total work units: \(A)")

print("status after the shift:")
for drone in fleet {
    print(drone.statusLine)
}

var remainingCharge = 0
var ableToWork = 0
for drone in fleet {
    remainingCharge += drone.cell.level()
    if drone.canRunAnotherTask {
        ableToWork += 1
    }
}
let B = remainingCharge
let C = ableToWork
print("drones with enough charge for one more task: \(C)")
print("remaining charge in total: \(B)")



protocol Diagnosable {
    var componentID: String { get }
    var statusCode: Int { get }
    func diagnose() -> String
}

protocol Rechargeable {
    mutating func recharge(by amount: Int)
}

extension Drone: Diagnosable, Rechargeable {
    var componentID: String { return id }
    var statusCode: Int { return healthCode(forCharge: cell.level()) }  

    func recharge(by amount: Int) {
        cell.recharge(by: amount)
    }
}

struct SensorModule: Diagnosable, Rechargeable {
    let componentID: String
    var chargeLevel: Int

    init(id: String, charge: Int) {
        self.componentID = id
      
        self.chargeLevel = PowerCell(charge: charge).level()
    }

    var statusCode: Int { return healthCode(forCharge: chargeLevel) }

  
    mutating func recharge(by amount: Int) {
        let temporaryCell = PowerCell(charge: chargeLevel)  
        temporaryCell.recharge(by: amount)
        chargeLevel = temporaryCell.level()
    }
}

func diagnosticsReport(_ components: [Diagnosable]) -> String {
    var lines: [String] = []
    for component in components {
        lines.append(component.diagnose())
    }
    return lines.joined(separator: "\n")
}

print("--- Level 4 Diagnostics ---")
var sensors: [SensorModule] = []
for record in sensorData {
    sensors.append(SensorModule(id: record.id, charge: record.charge))
}

var components: [Diagnosable] = []
for drone in fleet {
    components.append(drone)
}
for sensor in sensors {
    components.append(sensor)
}
print(diagnosticsReport(components))

func topUp<T: Rechargeable>(_ item: inout T, by amount: Int) {
    item.recharge(by: amount)
}
var spareDrone = WelderDrone(id: "W-spare", cell: PowerCell(charge: 10))
var spareSensor = SensorModule(id: "spare-sensor", charge: 10)
topUp(&spareDrone, by: 50)
topUp(&spareSensor, by: 50)
print("spare drone: \(spareDrone.cell.level()), spare sensor: \(spareSensor.chargeLevel)")  



extension Diagnosable {
    func diagnose() -> String {
        return "\(componentID): code \(statusCode)"
    }

  
    func healthCode(forCharge charge: Int) -> Int {
        if charge < 20 {
            return 2
        } else if charge < 50 {
            return 1
        } else {
            return 0
        }
    }
}

extension LegacyBeacon: Diagnosable {
    var componentID: String { return name }
    var statusCode: Int { return healthCode(forCharge: signalStrength) }

  
    func diagnose() -> String {
        return "[LEGACY HARDWARE] \(name): signal \(signalStrength), code \(statusCode)"
    }
}

print("--- Level 5 Shared behaviour ---")
components.append(beacon)
print(diagnosticsReport(components))

func totalStatusCode(_ components: [Diagnosable]) -> Int {
    var sum = 0
    for component in components {
        sum += component.statusCode
    }
    return sum
}

let D = totalStatusCode(components)
print("sum of status codes: \(D)")

extension Int {
  
    var powerBar: String {
        let filled = (self / 10).clamped(to: 0...10)
        return String(repeating: "#", count: filled) + String(repeating: ".", count: 10 - filled)
    }

    func clamped(to range: ClosedRange<Int>) -> Int {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

print(42.powerBar)    
print((-5).powerBar)  
print(250.powerBar)   



final class PatchDrone: Drone {
    override func performTask() -> Int {          
        return 30
    }
}

final class HeavyWelder: Drone {                  
    override var powerCost: Int { 25 }
    override func performTask() -> Int { 999 }
}

protocol LabelledBroken {
    var componentID: String { get }
}
extension LabelledBroken {
    func label() -> String { "generic component" }
}
struct BrokenThruster: LabelledBroken {
    let componentID: String
    func label() -> String { "thruster \(componentID)" }
}

protocol Labelled {
    var componentID: String { get }
    func label() -> String
}
extension Labelled {
    func label() -> String { "generic component" }
}
struct Thruster: Labelled {
    let componentID: String
    func label() -> String { "thruster \(componentID)" }
}

func demonstrateFixedReports() {
    print("--- Level 6 Fixed reports ---")

  
    let patch = PatchDrone(id: "P-1", cell: PowerCell(charge: 100))
    print("Report 1: \(patch.runOnce()) units")

  
    let heavy = HeavyWelder(id: "H-1", cell: PowerCell(charge: 100))
    print("Report 2: \(heavy.runOnce()) units, charge left \(heavy.cell.level())")

  
    let reportFleet: [Drone] = [WelderDrone(id: "W-9", cell: PowerCell(charge: 100)),
                                ScannerDrone(id: "S-9", cell: PowerCell(charge: 100))]
    for member in reportFleet {
        if let welder = member as? WelderDrone {
            print("Report 3: \(welder.weldSeam())")
        } else {
            print("Report 3: \(member.id) is not a welder, cast returned nil")
        }
    }

  
    let brokenParts: [LabelledBroken] = [BrokenThruster(componentID: "T-1")]
    print("Report 4 (broken): \(brokenParts[0].label())")   
    let parts: [Labelled] = [Thruster(componentID: "T-1")]
    print("Report 4 (fixed):  \(parts[0].label())")         
}
demonstrateFixedReports()



let missionCode = "\(A)-\(B)-\(C)-\(D)"
print("MISSION CODE: \(missionCode)")   



print("--- Bonus ---")

class StrictDrone {
    let id: String
    init(id: String) {
        self.id = id
        if type(of: self) == StrictDrone.self {
            fatalError("StrictDrone is abstract: create a subclass")
        }
    }
    func performTask() -> Int {
        fatalError("subclasses must override performTask()")
    }
}
final class StrictWelder: StrictDrone {
    override func performTask() -> Int { 40 }
}
print("strict subclass works: \(StrictWelder(id: "SW-1").performTask())")


protocol DroneBehavior {
    var id: String { get }
    var cell: PowerCell { get }
    var powerCost: Int { get }
    func performTask() -> Int
}

extension DroneBehavior {
    var powerCost: Int { 10 }
    func performTask() -> Int { 0 }

  
    func runOnce() -> Int {
        guard cell.spend(powerCost) else { return 0 }
        return performTask()
    }
}

struct WelderUnit: DroneBehavior {
    let id: String
    let cell: PowerCell
    var powerCost: Int { 25 }
    func performTask() -> Int { 40 }
}

let unit = WelderUnit(id: "WU-1", cell: PowerCell(charge: 80))
print("struct welder: \(unit.runOnce()), \(unit.runOnce()), \(unit.runOnce()), \(unit.runOnce()) (4th fails, charge \(unit.cell.level()))")


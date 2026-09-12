var fruits = ["Apple", "Banana", "Orange", "Mango", "Grape"]
print("Third fruit: \(fruits[2])")


var favoriteNumbers: Set<Int> = [7, 13, 21, 42]
favoriteNumbers.insert(9)
print("Updated numbers: \(favoriteNumbers)")


let languageReleaseYears = [
    "Python": 1991,
    "Java": 1995,
    "Swift": 2014
]
print("Swift release year: \(languageReleaseYears["Swift"]!)")


var colors = ["Red", "Blue", "Green", "Yellow"]
colors[1] = "Purple"
print("Updated colors: \(colors)")


let firstSet: Set<Int> = [1, 2, 3, 4]
let secondSet: Set<Int> = [3, 4, 5, 6]
let commonNumbers = firstSet.intersection(secondSet)
print("Intersection: \(commonNumbers)")


var studentScores = [
    "Alice": 85,
    "Bob": 90,
    "Charlie": 78
]
studentScores.updateValue(95, forKey: "Bob")
print("Updated scores: \(studentScores)")



let firstFruits = ["apple", "banana"]
let secondFruits = ["cherry", "date"]
let allFruits = firstFruits + secondFruits
print("Merged fruits: \(allFruits)")



var countryPopulations = [
    "Kazakhstan": 20_000_000,
    "Japan": 123_000_000,
    "Canada": 41_000_000
]
countryPopulations["Australia"] = 27_000_000
print("Updated populations: \(countryPopulations)")


let animals1: Set<String> = ["cat", "dog"]
let animals2: Set<String> = ["dog", "mouse"]
let combinedAnimals = animals1.union(animals2)
let finalAnimals = combinedAnimals.subtracting(animals2)
print("Final set: \(finalAnimals)")


let studentGrades: [String: [Int]] = [
    "Alice": [90, 85, 92],
    "Bob": [78, 88, 95],
    "Charlie": [89, 91, 84]
]
print("Alice's second grade: \(studentGrades["Alice"]![1])")

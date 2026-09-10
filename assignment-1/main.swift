
import Foundation

// Step 1: Personal Information
let firstName: String = "Robert"
let lastName: String = "Lipnau"
let birthYear: Int = 2006
let currentYear: Int = 2026
let age: Int = currentYear - birthYear
let isStudent: Bool = true
let height: Double = 1.78
let country: String = "Kazakhstan"
let favoriteLanguage: String = "JavaScript"

let hobby: String = "coding"
let secondHobby: String = "gaming"
let numberOfHobbies: Int = 4
let favoriteNumber: Int = 7
let isHobbyCreative: Bool = true
let enjoysLearning: Bool = true
let dailyStudyHours: Double = 10


let favoriteEmoji: String = "🚀"
let moodEmoji: String = "😎"

let futureGoals: String = "I want to become a senior software engineer."
let dreamProject: String = "my own mobile startup"

let lifeStory = """
Hello! My name is \(firstName) \(lastName).
I am \(age) years old and was born in \(birthYear).
I live in \(country) and my height is \(height) meters.
Student status: \(isStudent).
My favorite programming language is \(favoriteLanguage).
My hobbies are \(hobby) and \(secondHobby).
I have \(numberOfHobbies) hobbies in total, and my favorite number is \(favoriteNumber).
Coding is a creative hobby: \(isHobbyCreative).
I enjoy learning new things: \(enjoysLearning).
I study for approximately \(dailyStudyHours) hours a day.
My favorite emoji is \(favoriteEmoji), and my mood is \(moodEmoji).`
In the future, \(futureGoals)
I also dream of creating \(dreamProject).
Keep learning and moving forward! \(favoriteEmoji)
"""

print(lifeStory)
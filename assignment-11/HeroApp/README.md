# Superheroes: List & Detail

**Author:** EraEKV (replace with your full name)

A UIKit app with two screens. The list loads all 563 heroes from the [Superhero API](https://akabab.github.io/superhero-api/) with one request and shows each one's name and gender. Tapping a row pushes a detail page with the hero's image, name, badges, animated powerstats and an Appearance / Biography card.

UI is built in Storyboard only. Networking uses `URLSession` and `Codable`, no third-party libraries.

## Screenshots

| List | All three genders | Detail: Batman | Batman: Appearance |
|---|---|---|---|
| ![List](screenshots/list.png) | ![Genders](screenshots/list-genders.png) | ![Batman](screenshots/batman.png) | ![Batman appearance](screenshots/batman-appearance.png) |

| Detail: Joker | Joker: Biography | Messy data (Bird-Brain) |
|---|---|---|
| ![Joker](screenshots/joker.png) | ![Joker biography](screenshots/joker-biography.png) | ![Unknown data](screenshots/unknown-data.png) |

## The properties and how each is shown

Besides the required image (`images.lg`) and name, the detail page shows 16 properties from 3 groups.

| # | Property | Group | How it is shown |
|---|---|---|---|
| 1 | intelligence | powerstats | Blue progress bar plus the number |
| 2 | strength | powerstats | Red progress bar plus the number |
| 3 | speed | powerstats | Yellow progress bar plus the number |
| 4 | durability | powerstats | Green progress bar plus the number |
| 5 | power | powerstats | Purple progress bar plus the number |
| 6 | combat | powerstats | Orange progress bar plus the number |
| 7 | race | appearance | Row in the Appearance tab |
| 8 | height (metric) | appearance | Row in the Appearance tab |
| 9 | weight (metric) | appearance | Row in the Appearance tab |
| 10 | eyeColor | appearance | Row in the Appearance tab |
| 11 | hairColor | appearance | Row in the Appearance tab |
| 12 | fullName | biography | Grey subtitle under the name (hidden if empty or same as the name) and a row in the Biography tab |
| 13 | alignment | biography | Coloured capsule badge: green "Hero", red "Villain", orange "Neutral", grey "Unknown" |
| 14 | publisher | biography | Indigo capsule badge with a book icon |
| 15 | placeOfBirth | biography | Row in the Biography tab |
| 16 | firstAppearance | biography | Row in the Biography tab |

**Interactive parts**
- On opening, the powerstats bars fill one after another. Tapping the Powerstats card replays the animation.
- A segmented control switches the info card between Appearance and Biography with a cross-fade.
- The image fades in over a placeholder once it has downloaded.

## List cell

- Shows only the name and gender. Gender is an SF Symbol with a colour and a matching card tint: blue `figure.stand` for Male, pink `figure.stand.dress` for Female, grey `questionmark` for unknown (`"-"`).
- Interaction: while a finger is on the cell, the card shrinks with a spring animation and dims (`setHighlighted(_:animated:)`), then springs back on release.
- `configure(with:)` sets every field on each call and `prepareForReuse()` resets the transform, so fast scrolling never shows a wrong name or gender.

## Code

- `Hero.swift`: `Decodable` models for the fields the app uses (nullable `race` and `publisher` are `Optional`), the `Gender` enum, and the `cleaned` / `orUnknown` helpers that turn `"-"`, `""`, `null`, `"0 cm"` and `"0 kg"` into "Unknown".
- `HeroService.swift`: the `HeroServicing` protocol and `HeroService`. It loads `all.json` with `URLSession.shared.dataTask`, checks the error, status code and data, decodes `[Hero]`, and returns a `Result` through a completion handler.
- `HeroesViewController.swift`: the list. It shows the activity indicator while loading, calls the service once in `viewDidLoad`, and handles the error with an alert that has Retry. In `prepare(for:sender:)` it passes the selected hero to the detail page, so the hero is not downloaded again.
- `HeroCell.swift`: the cell's outlets, `configure(with:)` and the press animation.
- `HeroDetailViewController.swift`: fills the detail page. It downloads the image with `URLSession` and shows it with `UIImage(data:)`, with a placeholder until it arrives.

## From URLSession to the table view

1. `viewDidLoad` starts the spinner and calls `service.fetchHeroes`.
2. `dataTask` sends the request. `resume()` starts it, and the completion handler later runs on a **background** thread.
3. In that handler the error, the HTTP status (2xx) and the data are checked. `JSONDecoder` then turns the data into `[Hero]`, still on the background thread so the UI does not freeze.
4. The result comes back as `Result<[Hero], Error>`. The view controller wraps its work in `DispatchQueue.main.async`, then stores the array, stops the spinner and calls `tableView.reloadData()`.
5. The table asks `cellForRowAt` for each visible row, and the cell configures itself from `heroes[indexPath.row]`.

**Why `DispatchQueue.main`:** UIKit is not thread-safe. Views can only be changed on the main thread, which also draws the screen and handles touches. Updating views from the background can crash, show stale UI or trigger the Main Thread Checker. So networking and decoding stay in the background, and every UIKit call goes back to main.

## Storyboard

- Navigation Controller is the initial view controller, with large titles. The list title is "Heroes".
- List: a table view pinned to the edges, prototype cell `HeroCell`, and a large activity indicator in the center.
- A **Show segue** `showDetail` goes from the cell to the detail page.
- Detail: a scroll view with a vertical stack of the image (4:5, rounded), the name and badges, the Powerstats card and the info card. All layout uses stack views and constraints, so it adapts to every iPhone width. System colours make Dark Mode work.

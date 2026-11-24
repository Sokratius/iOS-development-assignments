import UIKit

class HeroDetailViewController: UIViewController {

    // Set by HeroesViewController in prepare(for:sender:)
    var hero: Hero?

    @IBOutlet private var heroImageView: UIImageView!
    @IBOutlet private var nameLabel: UILabel!
    @IBOutlet private var fullNameLabel: UILabel!
    @IBOutlet private var alignmentBadge: UIButton!
    @IBOutlet private var publisherBadge: UIButton!

    // Tags 1...6: intelligence, strength, speed, durability, power, combat
    @IBOutlet private var statBars: [UIProgressView]!
    @IBOutlet private var statValueLabels: [UILabel]!

    @IBOutlet private var infoSegmentedControl: UISegmentedControl!
    @IBOutlet private var infoStackView: UIStackView!
    // Tags 1...5, one per row of the info card
    @IBOutlet private var infoTitleLabels: [UILabel]!
    @IBOutlet private var infoValueLabels: [UILabel]!

    private var imageTask: URLSessionDataTask?

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let hero else { return }

        title = hero.name
        nameLabel.text = hero.name
        // Hidden when it is empty or just repeats the hero name
        let fullName = hero.biography.fullName.cleaned
        fullNameLabel.text = fullName
        fullNameLabel.isHidden = fullName == nil || fullName == hero.name

        configureBadges(for: hero)
        configureStats(for: hero, animated: false)
        showInfo(for: infoSegmentedControl.selectedSegmentIndex)
        loadImage(from: hero.images.lg)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let hero else { return }
        configureStats(for: hero, animated: true)
    }

    deinit {
        imageTask?.cancel()
    }

    // MARK: - Actions

    @IBAction private func infoSegmentChanged(_ sender: UISegmentedControl) {
        UIView.transition(with: infoStackView, duration: 0.25, options: .transitionCrossDissolve) {
            self.showInfo(for: sender.selectedSegmentIndex)
        }
    }

    // Tapping the Powerstats card replays the bar animation
    @IBAction private func statsCardTapped(_ sender: UITapGestureRecognizer) {
        guard let hero else { return }
        statBars.forEach { $0.setProgress(0, animated: false) }
        statValueLabels.forEach { $0.text = "0" }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.configureStats(for: hero, animated: true)
        }
    }

    // MARK: - Header

    private func configureBadges(for hero: Hero) {
        let alignment = hero.biography.alignment.cleaned?.lowercased()
        let (alignmentTitle, alignmentColor, alignmentIcon): (String, UIColor, String) = switch alignment {
        case "good": ("Hero", .systemGreen, "shield.fill")
        case "bad": ("Villain", .systemRed, "flame.fill")
        case "neutral": ("Neutral", .systemOrange, "circle.lefthalf.filled")
        default: ("Unknown", .systemGray, "questionmark.circle.fill")
        }
        alignmentBadge.configuration?.title = alignmentTitle
        alignmentBadge.configuration?.image = UIImage(systemName: alignmentIcon)
        alignmentBadge.tintColor = alignmentColor

        publisherBadge.configuration?.title = hero.biography.publisher.orUnknown
    }

    // MARK: - Powerstats

    private func statValues(for hero: Hero) -> [Int: Int] {
        let stats = hero.powerstats
        return [1: stats.intelligence, 2: stats.strength, 3: stats.speed,
                4: stats.durability, 5: stats.power, 6: stats.combat]
    }

    private func configureStats(for hero: Hero, animated: Bool) {
        let values = statValues(for: hero)
        for bar in statBars {
            let value = min(max(values[bar.tag] ?? 0, 0), 100)
            guard animated else {
                bar.setProgress(0, animated: false)
                continue
            }
            // Bars fill one after another
            UIView.animate(withDuration: 0.8, delay: Double(bar.tag - 1) * 0.07, options: .curveEaseOut) {
                bar.setProgress(Float(value) / 100, animated: false)
                bar.layoutIfNeeded()
            }
        }
        for label in statValueLabels {
            label.text = animated ? "\(values[label.tag] ?? 0)" : "0"
        }
    }

    // MARK: - Info card

    private func infoRows(for segment: Int) -> [(String, String)] {
        guard let hero else { return [] }
        let appearance = hero.appearance
        let biography = hero.biography

        if segment == 0 {
            return [
                ("Race", appearance.race.orUnknown),
                ("Height", appearance.height.last.orUnknown),
                ("Weight", appearance.weight.last.orUnknown),
                ("Eye color", appearance.eyeColor.orUnknown),
                ("Hair color", appearance.hairColor.orUnknown)
            ]
        } else {
            return [
                ("Full name", biography.fullName.orUnknown),
                ("Publisher", biography.publisher.orUnknown),
                ("Alignment", biography.alignment.cleaned?.capitalized ?? "Unknown"),
                ("Born in", biography.placeOfBirth.orUnknown),
                ("First seen", biography.firstAppearance.orUnknown)
            ]
        }
    }

    private func showInfo(for segment: Int) {
        let rows = infoRows(for: segment)
        for label in infoTitleLabels where (1...rows.count).contains(label.tag) {
            label.text = rows[label.tag - 1].0
        }
        for label in infoValueLabels where (1...rows.count).contains(label.tag) {
            let value = rows[label.tag - 1].1
            label.text = value
            label.textColor = value == "Unknown" ? .tertiaryLabel : .label
        }
    }

    // MARK: - Image

    private func loadImage(from urlString: String) {
        // Placeholder until the real image arrives
        heroImageView.image = UIImage(systemName: "person.crop.rectangle.fill")
        heroImageView.contentMode = .center
        heroImageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 64, weight: .light)

        guard let url = URL(string: urlString) else { return }
        imageTask = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard error == nil,
                  let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
                  let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                guard let self else { return }
                UIView.transition(with: self.heroImageView, duration: 0.3, options: .transitionCrossDissolve) {
                    self.heroImageView.contentMode = .scaleAspectFill
                    self.heroImageView.image = image
                }
            }
        }
        imageTask?.resume()
    }
}

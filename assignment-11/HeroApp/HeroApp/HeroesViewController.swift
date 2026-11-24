import UIKit

class HeroesViewController: UIViewController, UITableViewDataSource {

    // Must match the prototype cell's reuse identifier in Main.storyboard
    private let cellIdentifier = "HeroCell"
    // Must match the Show segue identifier in Main.storyboard
    private let detailSegueIdentifier = "showDetail"

    private let service: HeroServicing = HeroService()
    private var heroes: [Hero] = []

    @IBOutlet private var tableView: UITableView!
    @IBOutlet private var activityIndicator: UIActivityIndicatorView!

    override func viewDidLoad() {
        super.viewDidLoad()
        loadHeroes()   // all.json is loaded once, when the screen opens
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selectedIndexPath = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selectedIndexPath, animated: animated)
        }
    }

    // MARK: - Networking

    private func loadHeroes() {
        activityIndicator.startAnimating()
        tableView.isHidden = true

        service.fetchHeroes { [weak self] result in
            // The completion runs on a background thread; every UIKit call goes to main
            DispatchQueue.main.async {
                guard let self else { return }
                self.activityIndicator.stopAnimating()
                switch result {
                case .success(let heroes):
                    self.heroes = heroes
                    self.tableView.isHidden = false
                    self.tableView.reloadData()
                case .failure(let error):
                    self.showError(error)
                }
            }
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Couldn't load heroes",
                                      message: error.localizedDescription,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.loadHeroes()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    // MARK: - Navigation

    // The already downloaded hero is passed forward, the Detail screen does not fetch it again
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == detailSegueIdentifier,
              let detailViewController = segue.destination as? HeroDetailViewController,
              let indexPath = tableView.indexPathForSelectedRow else { return }
        detailViewController.hero = heroes[indexPath.row]
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        heroes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath) as! HeroCell
        cell.configure(with: heroes[indexPath.row])
        return cell
    }
}

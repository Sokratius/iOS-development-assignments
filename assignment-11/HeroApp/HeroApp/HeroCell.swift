import UIKit

class HeroCell: UITableViewCell {

    @IBOutlet private var cardView: UIView!
    @IBOutlet private var genderImageView: UIImageView!
    @IBOutlet private var nameLabel: UILabel!

    // Every field is set on each call, so a reused cell never keeps the previous hero's name or gender
    func configure(with hero: Hero) {
        nameLabel.text = hero.name

        switch hero.gender {
        case .male:
            genderImageView.image = UIImage(systemName: "figure.stand")
            genderImageView.tintColor = .systemBlue
            cardView.backgroundColor = .systemBlue.withAlphaComponent(0.12)
        case .female:
            genderImageView.image = UIImage(systemName: "figure.stand.dress")
            genderImageView.tintColor = .systemPink
            cardView.backgroundColor = .systemPink.withAlphaComponent(0.12)
        case .unknown:
            genderImageView.image = UIImage(systemName: "questionmark")
            genderImageView.tintColor = .systemGray
            cardView.backgroundColor = .systemGray.withAlphaComponent(0.12)
        }
    }

    // Press-down effect: the card shrinks while the finger is on it and springs back on release
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: 0.35, delay: 0,
                       usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8,
                       options: [.allowUserInteraction, .beginFromCurrentState]) {
            self.contentView.transform = highlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
            self.contentView.alpha = highlighted ? 0.75 : 1
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        contentView.transform = .identity
        contentView.alpha = 1
    }
}

import UIKit

final class LearningCatalogCell: UITableViewCell {
    static let reuseID = "LearningCatalogCell"
    private let icon = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let metadataLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) { super.init(style: style, reuseIdentifier: reuseIdentifier); build() }
    required init?(coder: NSCoder) { super.init(coder: coder); build() }

    private func build() {
        selectionStyle = .default; backgroundColor = .clear
        let card = UIView(); card.backgroundColor = .white; card.layer.cornerRadius = 17; card.layer.borderWidth = 1; card.layer.borderColor = Theme.tile.cgColor; card.translatesAutoresizingMaskIntoConstraints = false; contentView.addSubview(card)
        icon.translatesAutoresizingMaskIntoConstraints = false; icon.contentMode = .scaleAspectFit; icon.tintColor = Theme.blue
        titleLabel.font = .systemFont(ofSize: 15, weight: .bold); titleLabel.textColor = Theme.ink; titleLabel.numberOfLines = 2
        subtitleLabel.font = .systemFont(ofSize: 12); subtitleLabel.textColor = Theme.muted; subtitleLabel.numberOfLines = 2
        metadataLabel.font = .systemFont(ofSize: 10, weight: .semibold); metadataLabel.textColor = Theme.blue; metadataLabel.numberOfLines = 1
        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, metadataLabel]); textStack.axis = .vertical; textStack.spacing = 5; textStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(icon); card.addSubview(textStack)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5), card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5), card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor), card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            icon.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14), icon.centerYAnchor.constraint(equalTo: card.centerYAnchor), icon.widthAnchor.constraint(equalToConstant: 28), icon.heightAnchor.constraint(equalToConstant: 28),
            textStack.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 12), textStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14), textStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 12), textStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
        ])
    }

    func configure(title: String, subtitle: String, metadata: String, symbol: String) {
        titleLabel.text = title; subtitleLabel.text = subtitle; metadataLabel.text = metadata; icon.image = UIImage(systemName: symbol)
    }
}

import UIKit
import DataQuestImageCache

final class ResourceCell: UITableViewCell {
    static let reuseID = "ResourceCell"
    var onSave: (() -> Void)?
    private let cover = UIImageView()
    private let titleLabel = UILabel()
    private let authorLabel = UILabel()
    private let metaLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) { super.init(style: style, reuseIdentifier: reuseIdentifier); build() }
    required init?(coder: NSCoder) { super.init(coder: coder); build() }
    private func build() {
        selectionStyle = .none; backgroundColor = .clear; contentView.backgroundColor = .clear
        let card = UIView(); card.backgroundColor = .white; card.layer.cornerRadius = 16; card.layer.borderWidth = 1; card.layer.borderColor = Theme.tile.cgColor; card.translatesAutoresizingMaskIntoConstraints = false; contentView.addSubview(card)
        cover.translatesAutoresizingMaskIntoConstraints = false; cover.contentMode = .scaleAspectFill; cover.backgroundColor = Theme.tile; cover.layer.cornerRadius = 10; cover.clipsToBounds = true
        titleLabel.font = .systemFont(ofSize: 14, weight: .bold); titleLabel.textColor = Theme.ink; titleLabel.numberOfLines = 2
        authorLabel.font = .systemFont(ofSize: 11); authorLabel.textColor = Theme.muted; authorLabel.numberOfLines = 1
        metaLabel.font = .systemFont(ofSize: 10, weight: .medium); metaLabel.textColor = Theme.muted
        saveButton.addTarget(self, action: #selector(save), for: .touchUpInside); saveButton.tintColor = Theme.navy
        let labels = UIStackView(arrangedSubviews: [titleLabel,authorLabel,metaLabel]); labels.axis = .vertical; labels.spacing = 5; labels.translatesAutoresizingMaskIntoConstraints = false
        [cover,labels,saveButton].forEach(card.addSubview)
        NSLayoutConstraint.activate([card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),cover.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 10),cover.centerYAnchor.constraint(equalTo: card.centerYAnchor),cover.widthAnchor.constraint(equalToConstant: 66),cover.heightAnchor.constraint(equalToConstant: 86),labels.leadingAnchor.constraint(equalTo: cover.trailingAnchor, constant: 12),labels.centerYAnchor.constraint(equalTo: card.centerYAnchor),labels.trailingAnchor.constraint(lessThanOrEqualTo: saveButton.leadingAnchor, constant: -4),saveButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -8),saveButton.topAnchor.constraint(equalTo: card.topAnchor, constant: 8),saveButton.widthAnchor.constraint(equalToConstant: 32)])
    }
    func configure(_ item: StudyResource) {
        titleLabel.text = item.title; authorLabel.text = item.author; metaLabel.text = "★ 4.8   ·   \(item.year)   ·   FREE"
        cover.image = UIImage(systemName: "book.closed.fill")
        ImageLoader.load(item.coverURL, into: cover, placeholder: UIImage(systemName: "book.closed.fill"))
        let isSaved = LearningStore.shared.saved.contains(item.key); saveButton.setImage(UIImage(systemName: isSaved ? "bookmark.fill" : "bookmark"), for: .normal)
    }
    @objc private func save() { onSave?() }
}

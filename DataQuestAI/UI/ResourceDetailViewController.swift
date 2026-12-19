import UIKit
import DataQuestImageCache

final class ResourceDetailViewController: UIViewController {
    private let resource: StudyResource
    init(resource: StudyResource) { self.resource = resource; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { return nil }
    override func viewDidLoad() {
        super.viewDidLoad(); view.backgroundColor = Theme.canvas; title = "Материал"
        let scroll = UIScrollView(); scroll.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(scroll)
        NSLayoutConstraint.activate([scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor)])
        let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 16; stack.translatesAutoresizingMaskIntoConstraints = false; scroll.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24),stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 22),stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -22)])
        let cover = UIImageView(); cover.contentMode = .scaleAspectFill; cover.backgroundColor = Theme.tile; cover.layer.cornerRadius = 18; cover.clipsToBounds = true; cover.heightAnchor.constraint(equalToConstant: 235).isActive = true
        cover.image = UIImage(systemName: "book.closed.fill")
        ImageLoader.load(resource.coverURL, into: cover, placeholder: UIImage(systemName: "book.closed.fill"))
        let badge = UILabel(); badge.text = "  OPEN LIBRARY  ·  БЕСПЛАТНО  "; badge.font = .systemFont(ofSize: 10, weight: .bold); badge.textColor = Theme.navy; badge.backgroundColor = Theme.tile; badge.layer.cornerRadius = 10; badge.clipsToBounds = true
        let heading = UILabel(); heading.text = resource.title; heading.font = .systemFont(ofSize: 25, weight: .bold); heading.textColor = Theme.ink; heading.numberOfLines = 0
        let author = UILabel(); author.text = "\(resource.author)  ·  \(resource.year)"; author.font = .systemFont(ofSize: 14); author.textColor = Theme.muted
        let section = UILabel(); section.text = "Об этом материале"; section.font = .systemFont(ofSize: 17, weight: .bold); section.textColor = Theme.ink
        let description = UILabel(); description.text = resource.descriptionText; description.font = .systemFont(ofSize: 15); description.textColor = Theme.ink; description.numberOfLines = 0; description.lineBreakMode = .byWordWrapping
        let hint = UILabel(); hint.text = "Вопрос для размышления"; hint.font = .systemFont(ofSize: 13, weight: .bold); hint.textColor = Theme.navy
        let prompt = UILabel(); prompt.text = "Какой вопрос можно исследовать с помощью идей из этого материала? Сформулируй гипотезу, прежде чем искать ответ."; prompt.numberOfLines = 0; prompt.font = .systemFont(ofSize: 13); prompt.textColor = Theme.ink
        let promptCard = UIStackView(arrangedSubviews: [hint,prompt]); promptCard.axis = .vertical; promptCard.spacing = 8; promptCard.backgroundColor = UIColor(red: 0.91, green: 0.93, blue: 0.99, alpha: 1); promptCard.isLayoutMarginsRelativeArrangement = true; promptCard.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 14, leading: 15, bottom: 14, trailing: 15); promptCard.layer.cornerRadius = 16
        let done = UIButton(type: .system); done.setTitle("Отметить завершённым  ✓", for: .normal); done.backgroundColor = Theme.navy; done.setTitleColor(.white, for: .normal); done.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold); done.layer.cornerRadius = 14; done.heightAnchor.constraint(equalToConstant: 52).isActive = true; done.addTarget(self, action: #selector(markDone), for: .touchUpInside)
        [cover,badge,heading,author,section,description,promptCard,done].forEach(stack.addArrangedSubview)
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "bookmark"), style: .plain, target: self, action: #selector(toggleSave))
    }
    @objc private func markDone() { LearningStore.shared.complete(resource); let alert = UIAlertController(title: "Прогресс сохранён", message: "В профиль DataQuest добавлено +120 XP.", preferredStyle: .alert); alert.addAction(UIAlertAction(title: "Отлично", style: .default)); present(alert, animated: true) }
    @objc private func toggleSave() { LearningStore.shared.toggleSaved(resource); let isSaved = LearningStore.shared.saved.contains(resource.key); navigationItem.rightBarButtonItem?.image = UIImage(systemName: isSaved ? "bookmark.fill" : "bookmark") }
}

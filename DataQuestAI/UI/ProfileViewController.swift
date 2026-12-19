import UIKit

final class ProfileViewController: UIViewController {
    private let levelLabel = UILabel()
    private let xpLabel = UILabel()
    private let completedLabel = UILabel()
    private let savedLabel = UILabel()
    private let quizLabel = UILabel()
    private let bar = UIProgressView(progressViewStyle: .default)

    override func viewDidLoad() {
        super.viewDidLoad(); title = "Личный кабинет"; view.backgroundColor = Theme.canvas
        buildLayout(); refreshProgress()
    }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); refreshProgress() }

    private func buildLayout() {
        let scroll = UIScrollView(); scroll.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(scroll)
        NSLayoutConstraint.activate([scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor), scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor), scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor), scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor)])
        let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 18; stack.translatesAutoresizingMaskIntoConstraints = false; scroll.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 22), stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28), stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20), stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20)])

        let avatar = UIImageView(image: UIImage(systemName: "person.crop.circle.fill")); avatar.tintColor = Theme.blue; avatar.contentMode = .scaleAspectFit; avatar.translatesAutoresizingMaskIntoConstraints = false; avatar.widthAnchor.constraint(equalToConstant: 64).isActive = true; avatar.heightAnchor.constraint(equalToConstant: 64).isActive = true
        let name = UILabel(); name.text = "Исследователь данных"; name.font = .systemFont(ofSize: 21, weight: .bold); name.textColor = Theme.ink
        let sub = UILabel(); sub.text = "Твой путь в Data Science"; sub.font = .systemFont(ofSize: 13); sub.textColor = Theme.muted
        let user = UIStackView(arrangedSubviews: [avatar, UIStackView(arrangedSubviews: [name, sub])]); user.spacing = 14; user.alignment = .center; (user.arrangedSubviews[1] as? UIStackView)?.axis = .vertical; (user.arrangedSubviews[1] as? UIStackView)?.spacing = 4
        stack.addArrangedSubview(user)

        let progressCard = UIView(); progressCard.backgroundColor = Theme.navy; progressCard.layer.cornerRadius = 22
        levelLabel.font = .systemFont(ofSize: 13, weight: .bold); levelLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        xpLabel.font = .systemFont(ofSize: 28, weight: .bold); xpLabel.textColor = .white
        bar.progressTintColor = Theme.gold; bar.trackTintColor = UIColor.white.withAlphaComponent(0.2)
        let progressCaption = UILabel(); progressCaption.text = "До следующего уровня"; progressCaption.font = .systemFont(ofSize: 12); progressCaption.textColor = UIColor.white.withAlphaComponent(0.78)
        let progStack = UIStackView(arrangedSubviews: [levelLabel, xpLabel, bar, progressCaption]); progStack.axis = .vertical; progStack.spacing = 10; progStack.translatesAutoresizingMaskIntoConstraints = false; progressCard.addSubview(progStack)
        NSLayoutConstraint.activate([progStack.topAnchor.constraint(equalTo: progressCard.topAnchor, constant: 19), progStack.bottomAnchor.constraint(equalTo: progressCard.bottomAnchor, constant: -19), progStack.leadingAnchor.constraint(equalTo: progressCard.leadingAnchor, constant: 19), progStack.trailingAnchor.constraint(equalTo: progressCard.trailingAnchor, constant: -19)])
        stack.addArrangedSubview(progressCard)

        let statsTitle = heading("Твоя статистика")
        let stats = UIStackView(arrangedSubviews: [statCard("checkmark.seal.fill", completedLabel, "Завершено"), statCard("bookmark.fill", savedLabel, "Сохранено")]); stats.spacing = 12; stats.distribution = .fillEqually
        stack.addArrangedSubview(statsTitle); stack.addArrangedSubview(stats)

        let quizCard = UIView(); quizCard.backgroundColor = .white; quizCard.layer.cornerRadius = 18; quizCard.layer.borderWidth = 1; quizCard.layer.borderColor = Theme.tile.cgColor
        quizLabel.font = .systemFont(ofSize: 14, weight: .medium); quizLabel.textColor = Theme.ink; quizLabel.numberOfLines = 0
        let quizButton = actionButton("Пройти тест", symbol: "checklist"); quizButton.addTarget(self, action: #selector(openQuiz), for: .touchUpInside)
        let quizStack = UIStackView(arrangedSubviews: [heading("Проверка знаний"), quizLabel, quizButton]); quizStack.axis = .vertical; quizStack.spacing = 12; quizStack.translatesAutoresizingMaskIntoConstraints = false; quizCard.addSubview(quizStack)
        NSLayoutConstraint.activate([quizStack.topAnchor.constraint(equalTo: quizCard.topAnchor, constant: 16), quizStack.bottomAnchor.constraint(equalTo: quizCard.bottomAnchor, constant: -16), quizStack.leadingAnchor.constraint(equalTo: quizCard.leadingAnchor, constant: 16), quizStack.trailingAnchor.constraint(equalTo: quizCard.trailingAnchor, constant: -16), quizButton.heightAnchor.constraint(equalToConstant: 46)])
        stack.addArrangedSubview(quizCard)

        let note = UILabel(); note.text = "Прогресс хранится на этом устройстве. XP начисляются за завершённые материалы и правильные ответы в тесте."; note.font = .systemFont(ofSize: 12); note.textColor = Theme.muted; note.numberOfLines = 0; stack.addArrangedSubview(note)
    }

    private func statCard(_ symbol: String, _ value: UILabel, _ caption: String) -> UIView {
        let card = UIView(); card.backgroundColor = .white; card.layer.cornerRadius = 17; card.layer.borderWidth = 1; card.layer.borderColor = Theme.tile.cgColor
        let icon = UIImageView(image: UIImage(systemName: symbol)); icon.tintColor = Theme.blue; icon.contentMode = .scaleAspectFit; icon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        value.font = .systemFont(ofSize: 24, weight: .bold); value.textColor = Theme.ink
        let label = UILabel(); label.text = caption; label.font = .systemFont(ofSize: 11); label.textColor = Theme.muted
        let content = UIStackView(arrangedSubviews: [icon, value, label]); content.axis = .vertical; content.spacing = 7; content.translatesAutoresizingMaskIntoConstraints = false; card.addSubview(content)
        NSLayoutConstraint.activate([content.topAnchor.constraint(equalTo: card.topAnchor, constant: 14), content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14), content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14), content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)])
        return card
    }
    private func heading(_ text: String) -> UILabel { let l = UILabel(); l.text = text; l.font = .systemFont(ofSize: 17, weight: .bold); l.textColor = Theme.ink; return l }
    private func actionButton(_ title: String, symbol: String) -> UIButton {
        var config = UIButton.Configuration.filled(); config.title = title; config.image = UIImage(systemName: symbol); config.imagePadding = 8; config.baseBackgroundColor = Theme.navy; config.baseForegroundColor = .white
        let button = UIButton(configuration: config); button.layer.cornerRadius = 13; return button
    }
    private func refreshProgress() {
        let store = LearningStore.shared; let next = (store.xp / 500 + 1) * 500
        levelLabel.text = "УРОВЕНЬ \(store.xp / 500 + 1)"; xpLabel.text = "\(store.xp) XP"; bar.progress = Float(store.xp % 500) / 500
        completedLabel.text = "\(store.completedCount)"; savedLabel.text = "\(store.saved.count)"
        quizLabel.text = store.quizAttempts == 0 ? "Ты ещё не проходил тест. Проверь знания и получи XP за правильные ответы." : "Попыток: \(store.quizAttempts)   ·   Лучший результат: \(store.bestQuizScore)/6   ·   До уровня \(store.xp / 500 + 1) осталось \(next - store.xp) XP"
    }
    @objc private func openQuiz() { tabBarController?.selectedIndex = 3 }
}

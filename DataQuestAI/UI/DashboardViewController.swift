import UIKit

final class DashboardViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, FilterViewControllerDelegate, UISearchBarDelegate {
    private let service = LibraryService()
    private var resources: [StudyResource] = []
    private var selectedTopic: StudyTopic = .dataScience
    private var isLoading = false
    private var savedOnly = false
    private let scroll = UIScrollView()
    private let content = UIStackView()
    private let search = UISearchBar()
    private let table = UITableView(frame: .zero, style: .plain)
    private let status = UIStackView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let progressLabel = UILabel()
    private let errorLabel = UILabel()
    private var tableHeight: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Главная"; view.backgroundColor = Theme.canvas
        navigationController?.navigationBar.prefersLargeTitles = false
        buildLayout(); loadResources()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        progressLabel.text = "УРОВЕНЬ \(LearningStore.shared.xp / 500 + 1)  ·  \(LearningStore.shared.xp) XP"
    }

    private func buildLayout() {
        scroll.translatesAutoresizingMaskIntoConstraints = false; scroll.alwaysBounceVertical = true
        view.addSubview(scroll)
        NSLayoutConstraint.activate([scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor), scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor), scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor), scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor)])
        content.axis = .vertical; content.spacing = 20; content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)
        NSLayoutConstraint.activate([content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 14), content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28), content.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20), content.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20)])

        let greeting = UILabel(); greeting.text = "ТВОЁ ПРОСТРАНСТВО ДЛЯ УЧЁБЫ"; greeting.font = .systemFont(ofSize: 11, weight: .bold); greeting.textColor = Theme.muted; greeting.letterSpacing(1.2)
        let headline = UILabel(); headline.text = "Изучай данные.\nСоздавай проекты."; headline.numberOfLines = 0; headline.font = .systemFont(ofSize: 29, weight: .bold); headline.textColor = Theme.ink
        let top = UIStackView(arrangedSubviews: [greeting, headline]); top.axis = .vertical; top.spacing = 6; content.addArrangedSubview(top)

        search.placeholder = "Поиск учебных материалов"; search.delegate = self; search.searchBarStyle = .minimal; content.addArrangedSubview(search)
        content.addArrangedSubview(makeHero())
        let progressCard = makeProgressCard(); content.addArrangedSubview(progressCard)
        content.addArrangedSubview(sectionHeader("Направления", action: "Все треки"))
        content.addArrangedSubview(makeTopics())
        let header = sectionHeader("Рекомендации для тебя", action: "Фильтр")
        let filterButton = header.arrangedSubviews.last as? UIButton; filterButton?.addTarget(self, action: #selector(openFilters), for: .touchUpInside)
        content.addArrangedSubview(header)
        spinner.hidesWhenStopped = true
        let stateRow = UIStackView(arrangedSubviews: [spinner, errorLabel]); stateRow.spacing = 8; content.addArrangedSubview(stateRow)
        errorLabel.font = .systemFont(ofSize: 13); errorLabel.textColor = Theme.muted; errorLabel.numberOfLines = 0
        table.translatesAutoresizingMaskIntoConstraints = false; table.dataSource = self; table.delegate = self; table.isScrollEnabled = false; table.separatorStyle = .none; table.backgroundColor = .clear; table.register(ResourceCell.self, forCellReuseIdentifier: ResourceCell.reuseID); content.addArrangedSubview(table)
        tableHeight = table.heightAnchor.constraint(equalToConstant: 0); tableHeight.isActive = true
        let bottom = UILabel(); bottom.text = "Твоя следующая идея начинается здесь ✦"; bottom.textColor = Theme.muted; bottom.font = .systemFont(ofSize: 12, weight: .medium); bottom.textAlignment = .center; content.addArrangedSubview(bottom)
        progressLabel.text = "УРОВЕНЬ 1  ·  0 XP"; progressLabel.font = .systemFont(ofSize: 11, weight: .bold); progressLabel.textColor = Theme.navy
    }

    private func makeHero() -> UIView {
        let box = UIView(); box.backgroundColor = Theme.navy; Theme.card(box, radius: 24)
        let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 10; stack.translatesAutoresizingMaskIntoConstraints = false; box.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: box.topAnchor, constant: 20), stack.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -20), stack.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 20), stack.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -20)])
        let eyebrow = UILabel(); eyebrow.text = "DATAQUEST AI  ·  ТВОЙ ПУТЬ В DATA SCIENCE"; eyebrow.textColor = UIColor.white.withAlphaComponent(0.76); eyebrow.font = .systemFont(ofSize: 10, weight: .bold)
        let title = UILabel(); title.text = "Учись с умом,\nсоздавай уверенно."; title.numberOfLines = 0; title.font = .systemFont(ofSize: 25, weight: .bold); title.textColor = .white
        let subtitle = UILabel(); subtitle.text = "Изучай Data Science на практике: уроки, датасеты и персональный прогресс."; subtitle.numberOfLines = 0; subtitle.font = .systemFont(ofSize: 14); subtitle.textColor = UIColor.white.withAlphaComponent(0.85)
        let chips = UIStackView(); chips.spacing = 8; chips.addArrangedSubview(chip("01  Изучай")); chips.addArrangedSubview(chip("02  Практикуйся")); chips.addArrangedSubview(chip("03  Расти"))
        let button = UIButton(type: .system); button.setTitle("  Перейти к урокам     →", for: .normal); button.setTitleColor(Theme.navy, for: .normal); button.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold); button.backgroundColor = Theme.canvas; button.layer.cornerRadius = 14; button.heightAnchor.constraint(equalToConstant: 48).isActive = true; button.addTarget(self, action: #selector(scrollToLibrary), for: .touchUpInside)
        [eyebrow,title,subtitle,chips,button].forEach(stack.addArrangedSubview)
        return box
    }
    private func chip(_ text: String) -> UILabel { let l = UILabel(); l.text = text; l.textColor = .white; l.font = .systemFont(ofSize: 10, weight: .semibold); l.textAlignment = .center; l.backgroundColor = UIColor.white.withAlphaComponent(0.13); l.layer.cornerRadius = 10; l.layer.masksToBounds = true; return l }
    private func makeProgressCard() -> UIView {
        let box = UIView(); box.backgroundColor = .white; box.layer.cornerRadius = 18; box.layer.borderWidth = 1; box.layer.borderColor = Theme.tile.cgColor
        let icon = UIImageView(image: UIImage(systemName: "sparkles")); icon.tintColor = Theme.gold; icon.setContentHuggingPriority(.required, for: .horizontal)
        let title = UILabel(); title.text = "Твой прогресс"; title.font = .systemFont(ofSize: 14, weight: .bold); title.textColor = Theme.ink
        progressLabel.text = "УРОВЕНЬ 1  ·  0 XP"
        let top = UIStackView(arrangedSubviews: [icon,title,UIView(),progressLabel]); top.spacing = 8
        let bar = UIProgressView(progressViewStyle: .default); bar.progressTintColor = Theme.blue; bar.trackTintColor = Theme.tile; bar.progress = Float(LearningStore.shared.xp % 500) / 500
        let caption = UILabel(); caption.text = "Завершено материалов: \(LearningStore.shared.completedCount)   ·   Следующий уровень: \((LearningStore.shared.xp / 500 + 1) * 500) XP"; caption.font = .systemFont(ofSize: 11); caption.textColor = Theme.muted
        let stack = UIStackView(arrangedSubviews: [top,bar,caption]); stack.axis = .vertical; stack.spacing = 10; stack.translatesAutoresizingMaskIntoConstraints = false; box.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: box.topAnchor, constant: 15),stack.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -15),stack.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 15),stack.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -15)])
        return box
    }
    private func makeTopics() -> UIView {
        let row = UIStackView(); row.spacing = 10; row.distribution = .fillEqually
        for topic in StudyTopic.allCases {
            let b = UIButton(type: .system); b.tag = StudyTopic.allCases.firstIndex(of: topic) ?? 0; b.backgroundColor = Theme.tile; b.layer.cornerRadius = 16; b.heightAnchor.constraint(equalToConstant: 92).isActive = true
            var c = UIButton.Configuration.plain(); c.image = UIImage(systemName: topic.symbol); c.title = topic.rawValue; c.imagePlacement = .top; c.imagePadding = 8; c.baseForegroundColor = Theme.navy; c.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in var x = a; x.font = .systemFont(ofSize: 10, weight: .semibold); return x }; b.configuration = c; b.addTarget(self, action: #selector(topicTapped(_:)), for: .touchUpInside); row.addArrangedSubview(b)
        }
        return row
    }
    private func sectionHeader(_ title: String, action: String) -> UIStackView {
        let label = UILabel(); label.text = title; label.font = .systemFont(ofSize: 18, weight: .bold); label.textColor = Theme.ink
        let button = UIButton(type: .system); button.setTitle("\(action)  →", for: .normal); button.titleLabel?.font = .systemFont(ofSize: 12, weight: .medium); button.setTitleColor(Theme.muted, for: .normal)
        let row = UIStackView(arrangedSubviews: [label,UIView(),button]); row.alignment = .center
        return row
    }
    private func loadResources(query: String = "") {
        isLoading = true; spinner.startAnimating(); errorLabel.text = "Загружаю учебные материалы…"; errorLabel.textColor = Theme.muted
        service.search(topic: selectedTopic, query: query) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }; self.isLoading = false; self.spinner.stopAnimating()
                switch result {
                case .success(let list): self.resources = self.savedOnly ? list.filter { LearningStore.shared.saved.contains($0.key) } : list; self.errorLabel.text = self.resources.isEmpty ? "Ничего не найдено. Попробуй другой запрос." : ""; self.table.reloadData(); self.tableHeight.constant = CGFloat(self.resources.count) * 118
                case .failure: self.errorLabel.text = "Не удалось загрузить материалы. Проверь интернет и попробуй снова."; self.errorLabel.textColor = .systemRed; self.tableHeight.constant = 0
                }
                self.view.layoutIfNeeded()
            }
        }
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder(); loadResources(query: searchBar.text ?? "") }
    @objc private func topicTapped(_ sender: UIButton) { selectedTopic = StudyTopic.allCases[sender.tag]; loadResources(query: search.text ?? "") }
    @objc private func openFilters() { let vc = FilterViewController(); vc.delegate = self; vc.selectedTopic = selectedTopic; let nav = UINavigationController(rootViewController: vc); nav.modalPresentationStyle = .formSheet; present(nav, animated: true) }
    @objc private func scrollToLibrary() { scroll.setContentOffset(CGPoint(x: 0, y: 470), animated: true) }
    func filterViewController(_ controller: FilterViewController, didSelect topic: StudyTopic, savedOnly: Bool) { selectedTopic = topic; self.savedOnly = savedOnly; loadResources(query: search.text ?? "") }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { resources.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { let cell = tableView.dequeueReusableCell(withIdentifier: ResourceCell.reuseID, for: indexPath) as! ResourceCell; cell.configure(resources[indexPath.row]); cell.onSave = { [weak self] in guard let self else { return }; LearningStore.shared.toggleSaved(self.resources[indexPath.row]); self.table.reloadRows(at: [indexPath], with: .none) }; return cell }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { tableView.deselectRow(at: indexPath, animated: true); let vc = ResourceDetailViewController(resource: resources[indexPath.row]); navigationController?.pushViewController(vc, animated: true) }
}

private extension UILabel { func letterSpacing(_ value: CGFloat) { let text = self.text ?? ""; attributedText = NSAttributedString(string: text, attributes: [.kern: value]) } }

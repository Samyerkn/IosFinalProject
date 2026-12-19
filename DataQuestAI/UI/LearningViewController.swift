import UIKit

final class LearningViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    private enum Section: Int { case lessons, topics, datasets }
    private let library = LibraryService()
    private let datasetService = DatasetService()
    private var section: Section = .lessons
    private var topic: StudyTopic = .dataScience
    private var lessons: [StudyResource] = []
    private var datasets: [DatasetResource] = []
    private let search = UISearchBar()
    private let picker = UISegmentedControl(items: ["Уроки", "Темы", "Датасеты"])
    private let table = UITableView(frame: .zero, style: .plain)
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let stateLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Обучение"; view.backgroundColor = Theme.canvas
        buildLayout(); loadContent()
    }

    private func buildLayout() {
        search.translatesAutoresizingMaskIntoConstraints = false; search.placeholder = "Найти урок или датасет"; search.searchBarStyle = .minimal; search.delegate = self
        picker.translatesAutoresizingMaskIntoConstraints = false; picker.selectedSegmentIndex = 0; picker.selectedSegmentTintColor = Theme.navy
        picker.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected); picker.setTitleTextAttributes([.foregroundColor: Theme.ink], for: .normal); picker.addTarget(self, action: #selector(sectionChanged), for: .valueChanged)
        spinner.hidesWhenStopped = true
        stateLabel.font = .systemFont(ofSize: 13); stateLabel.textColor = Theme.muted; stateLabel.numberOfLines = 0
        let status = UIStackView(arrangedSubviews: [spinner, stateLabel]); status.axis = .horizontal; status.spacing = 8; status.alignment = .center; status.translatesAutoresizingMaskIntoConstraints = false
        table.translatesAutoresizingMaskIntoConstraints = false; table.dataSource = self; table.delegate = self; table.backgroundColor = .clear; table.separatorStyle = .none; table.rowHeight = UITableView.automaticDimension; table.estimatedRowHeight = 92; table.register(LearningCatalogCell.self, forCellReuseIdentifier: LearningCatalogCell.reuseID)
        [search, picker, status, table].forEach(view.addSubview)
        NSLayoutConstraint.activate([
            search.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8), search.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14), search.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            picker.topAnchor.constraint(equalTo: search.bottomAnchor, constant: 8), picker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18), picker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18), picker.heightAnchor.constraint(equalToConstant: 42),
            status.topAnchor.constraint(equalTo: picker.bottomAnchor, constant: 6), status.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20), status.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20), status.heightAnchor.constraint(greaterThanOrEqualToConstant: 24),
            table.topAnchor.constraint(equalTo: status.bottomAnchor, constant: 4), table.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16), table.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16), table.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        let refresh = UIRefreshControl(); refresh.addTarget(self, action: #selector(refreshContent), for: .valueChanged); table.refreshControl = refresh
    }

    @objc private func sectionChanged() { section = Section(rawValue: picker.selectedSegmentIndex) ?? .lessons; search.text = ""; loadContent() }
    @objc private func refreshContent() { loadContent() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder(); loadContent() }

    private func loadContent() {
        spinner.startAnimating(); stateLabel.text = section == .topics ? "Выберите направление для своей учебной дорожки." : "Загружаю материалы…"
        guard section != .topics else { spinner.stopAnimating(); table.reloadData(); table.refreshControl?.endRefreshing(); return }
        let query = search.text ?? ""
        let finish: (String?) -> Void = { [weak self] error in
            DispatchQueue.main.async {
                guard let self else { return }; self.spinner.stopAnimating(); self.table.refreshControl?.endRefreshing()
                if let error { self.stateLabel.text = error } else { self.stateLabel.text = self.countOfCurrentItems == 0 ? "Ничего не найдено. Попробуйте другой запрос." : "" }
                self.table.reloadData()
            }
        }
        switch section {
        case .lessons:
            library.search(topic: topic, query: query) { [weak self] result in
                guard let self else { return }; switch result { case .success(let items): self.lessons = items; finish(nil); case .failure: finish("Не удалось загрузить уроки. Проверьте интернет и потяните список вниз для повтора.") }
            }
        case .datasets:
            datasetService.search(query: query.isEmpty ? topic.query : query) { [weak self] result in
                guard let self else { return }; switch result { case .success(let items): self.datasets = items; finish(nil); case .failure: finish("Не удалось загрузить датасеты. Проверьте интернет и попробуйте снова.") }
            }
        case .topics: finish(nil)
        }
    }

    private var countOfCurrentItems: Int { switch section { case .lessons: lessons.count; case .topics: StudyTopic.allCases.count; case .datasets: datasets.count } }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { countOfCurrentItems }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LearningCatalogCell.reuseID, for: indexPath) as! LearningCatalogCell
        switch section {
        case .lessons:
            let item = lessons[indexPath.row]; cell.configure(title: item.title, subtitle: "\(item.author) · \(item.year)", metadata: "УРОК  ·  OPEN LIBRARY", symbol: "book.closed")
        case .topics:
            let item = StudyTopic.allCases[indexPath.row]; cell.configure(title: item.rawValue, subtitle: topicDescription(item), metadata: "УЧЕБНОЕ НАПРАВЛЕНИЕ", symbol: item.symbol)
        case .datasets:
            let item = datasets[indexPath.row]; cell.configure(title: item.title, subtitle: "Автор: \(item.author) · \(item.summary)", metadata: "\(item.downloads ?? 0) загрузок  ·  ♥ \(item.likes ?? 0)", symbol: "tablecells")
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch section {
        case .lessons: navigationController?.pushViewController(ResourceDetailViewController(resource: lessons[indexPath.row]), animated: true)
        case .topics: topic = StudyTopic.allCases[indexPath.row]; picker.selectedSegmentIndex = Section.lessons.rawValue; section = .lessons; loadContent()
        case .datasets: showDataset(datasets[indexPath.row])
        }
    }
    private func showDataset(_ item: DatasetResource) {
        let alert = UIAlertController(title: item.title, message: "\(item.summary)\n\nЗагрузки: \(item.downloads ?? 0) · Нравится: \(item.likes ?? 0)", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Открыть датасет", style: .default) { _ in if let url = item.pageURL { UIApplication.shared.open(url) } })
        alert.addAction(UIAlertAction(title: "Закрыть", style: .cancel))
        if let popover = alert.popoverPresentationController { popover.sourceView = view; popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1) }
        present(alert, animated: true)
    }
    private func topicDescription(_ item: StudyTopic) -> String {
        switch item { case .dataScience: "Исследование данных, поиск закономерностей и гипотез"; case .python: "Основы Python и практика написания кода"; case .machineLearning: "Обучение моделей и оценка качества прогнозов"; case .statistics: "Вероятность, метрики и статистический анализ" }
    }
}

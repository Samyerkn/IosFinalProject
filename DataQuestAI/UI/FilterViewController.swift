import UIKit

protocol FilterViewControllerDelegate: AnyObject { func filterViewController(_ controller: FilterViewController, didSelect topic: StudyTopic, savedOnly: Bool) }

final class FilterViewController: UIViewController {
    weak var delegate: FilterViewControllerDelegate?
    var selectedTopic: StudyTopic = .dataScience
    private let picker = UISegmentedControl(items: StudyTopic.allCases.map(\.rawValue))
    private let savedSwitch = UISwitch()
    override func viewDidLoad() {
        super.viewDidLoad(); title = "Фильтры обучения"; view.backgroundColor = Theme.canvas
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(close))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Применить", style: .done, target: self, action: #selector(apply))
        let titleLabel = UILabel(); titleLabel.text = "Выбери направление"; titleLabel.font = .systemFont(ofSize: 24, weight: .bold); titleLabel.textColor = Theme.ink
        picker.selectedSegmentIndex = StudyTopic.allCases.firstIndex(of: selectedTopic) ?? 0; picker.selectedSegmentTintColor = Theme.navy; picker.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected); picker.setTitleTextAttributes([.foregroundColor: Theme.ink], for: .normal)
        let desc = UILabel(); desc.text = "Обновим рекомендации для выбранного направления."; desc.font = .systemFont(ofSize: 14); desc.textColor = Theme.muted; desc.numberOfLines = 0
        let savedLabel = UILabel(); savedLabel.text = "Только сохранённые материалы"; savedLabel.font = .systemFont(ofSize: 15, weight: .semibold); savedLabel.textColor = Theme.ink
        let row = UIStackView(arrangedSubviews: [savedLabel,UIView(),savedSwitch]); row.alignment = .center
        let note = UILabel(); note.text = "Выбранные параметры применятся на главной странице."; note.font = .systemFont(ofSize: 12); note.textColor = Theme.muted; note.numberOfLines = 0
        let stack = UIStackView(arrangedSubviews: [titleLabel,picker,desc,UIView(),row,note]); stack.axis = .vertical; stack.spacing = 18; stack.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(stack)
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 28),stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 22),stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -22),picker.heightAnchor.constraint(equalToConstant: 42)])
    }
    @objc private func close() { dismiss(animated: true) }
    @objc private func apply() { let topic = StudyTopic.allCases[max(0,picker.selectedSegmentIndex)]; delegate?.filterViewController(self, didSelect: topic, savedOnly: savedSwitch.isOn); dismiss(animated: true) }
}

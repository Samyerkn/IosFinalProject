import UIKit

private struct QuizQuestion {
    let prompt: String
    let choices: [String]
    let answer: Int
    let explanation: String
}

final class QuizViewController: UIViewController {
    private let questions: [QuizQuestion] = [
        QuizQuestion(prompt: "Что лучше сделать перед обучением модели?", choices: ["Сначала оценить и очистить данные", "Удалить все пропуски без проверки", "Сразу выбрать самую сложную модель", "Скрыть тестовую выборку"], answer: 0, explanation: "Сначала изучают качество данных: пропуски, типы, диапазоны и возможные ошибки."),
        QuizQuestion(prompt: "Для чего обычно разделяют данные на train и test?", choices: ["Чтобы модель обучалась быстрее", "Чтобы проверить качество на невидимых данных", "Чтобы увеличить число признаков", "Чтобы убрать целевую переменную"], answer: 1, explanation: "Тестовая выборка показывает, как модель работает на данных, которых не видела при обучении."),
        QuizQuestion(prompt: "Что означает утечка данных (data leakage)?", choices: ["Слишком медленная загрузка CSV", "Использование информации, недоступной в реальном прогнозе", "Удаление дубликатов", "Сжатие датасета"], answer: 1, explanation: "Утечка даёт модели подсказку из будущего или из тестовых данных и завышает метрики."),
        QuizQuestion(prompt: "Какая метрика часто подходит для несбалансированной классификации?", choices: ["Только accuracy", "F1-score", "Среднее значение признака", "Размер файла"], answer: 1, explanation: "F1 объединяет precision и recall, поэтому полезен, когда классы представлены неравномерно."),
        QuizQuestion(prompt: "Что показывает корреляция двух признаков?", choices: ["Наличие связи, но не причинность", "Что один признак вызывает другой", "Точную важность признака для любой модели", "Количество строк"], answer: 0, explanation: "Корреляция описывает совместное изменение. Сама по себе она не доказывает причинную связь."),
        QuizQuestion(prompt: "Зачем сохранять random seed в эксперименте?", choices: ["Чтобы скрыть исходный код", "Чтобы сделать случайные шаги воспроизводимыми", "Чтобы улучшить точность автоматически", "Чтобы загрузить больше данных"], answer: 1, explanation: "Фиксированное seed помогает повторить разбиение данных и сравнить эксперименты." )
    ]
    private var questionIndex = 0
    private var score = 0
    private var answered = false
    private var finished = false
    private let scroll = UIScrollView()
    private let content = UIStackView()
    private let eyebrow = UILabel()
    private let progress = UIProgressView(progressViewStyle: .default)
    private let prompt = UILabel()
    private let choiceButtons = (0..<4).map { _ in UIButton(type: .system) }
    private let feedback = UILabel()
    private let continueButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad(); title = "Тест"; view.backgroundColor = Theme.canvas
        buildLayout(); showQuestion()
    }

    private func buildLayout() {
        scroll.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(scroll)
        NSLayoutConstraint.activate([scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor), scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor), scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor), scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor)])
        content.axis = .vertical; content.spacing = 18; content.translatesAutoresizingMaskIntoConstraints = false; scroll.addSubview(content)
        NSLayoutConstraint.activate([content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 24), content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28), content.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20), content.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20)])
        eyebrow.font = .systemFont(ofSize: 12, weight: .bold); eyebrow.textColor = Theme.blue
        progress.progressTintColor = Theme.blue; progress.trackTintColor = Theme.tile
        prompt.font = .systemFont(ofSize: 23, weight: .bold); prompt.textColor = Theme.ink; prompt.numberOfLines = 0
        feedback.font = .systemFont(ofSize: 14, weight: .medium); feedback.textColor = Theme.ink; feedback.numberOfLines = 0; feedback.isHidden = true
        content.addArrangedSubview(eyebrow); content.addArrangedSubview(progress); content.addArrangedSubview(prompt)
        for (index, button) in choiceButtons.enumerated() {
            var configuration = UIButton.Configuration.plain(); configuration.contentInsets = NSDirectionalEdgeInsets(top: 15, leading: 16, bottom: 15, trailing: 16); configuration.baseForegroundColor = Theme.ink; configuration.background.backgroundColor = .white; configuration.background.cornerRadius = 15; configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in var updated = attributes; updated.font = .systemFont(ofSize: 15, weight: .medium); return updated }; button.configuration = configuration; button.tag = index; button.contentHorizontalAlignment = .left; button.titleLabel?.numberOfLines = 0; button.titleLabel?.textAlignment = .left; button.layer.cornerRadius = 15; button.layer.borderWidth = 1; button.layer.borderColor = Theme.tile.cgColor; button.addTarget(self, action: #selector(selectAnswer(_:)), for: .touchUpInside); content.addArrangedSubview(button)
        }
        content.addArrangedSubview(feedback)
        continueButton.setTitle("Ответить", for: .normal); continueButton.setTitleColor(.white, for: .normal); continueButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold); continueButton.backgroundColor = Theme.navy; continueButton.layer.cornerRadius = 14; continueButton.heightAnchor.constraint(equalToConstant: 52).isActive = true; continueButton.addTarget(self, action: #selector(continueQuiz), for: .touchUpInside); content.addArrangedSubview(continueButton)
    }

    private func showQuestion() {
        answered = false; feedback.isHidden = true
        if finished { showResults(); return }
        let item = questions[questionIndex]; eyebrow.text = "ВОПРОС \(questionIndex + 1) ИЗ \(questions.count)  ·  \(score) БАЛЛОВ"; progress.progress = Float(questionIndex) / Float(questions.count); prompt.text = item.prompt
        for (index, button) in choiceButtons.enumerated() { button.setTitle(item.choices[index], for: .normal); button.isHidden = false; button.isEnabled = true; button.backgroundColor = .white; button.layer.borderColor = Theme.tile.cgColor }
        continueButton.isHidden = false; continueButton.isEnabled = false; continueButton.alpha = 0.55; continueButton.setTitle("Выберите ответ", for: .normal)
    }

    @objc private func selectAnswer(_ sender: UIButton) {
        guard !answered, !finished else { return }; answered = true
        let item = questions[questionIndex]; let correct = sender.tag == item.answer
        if correct { score += 1 }
        for button in choiceButtons { button.isEnabled = false; button.layer.borderColor = button.tag == item.answer ? UIColor.systemGreen.cgColor : Theme.tile.cgColor }
        feedback.text = "\(correct ? "Верно!" : "Пока нет.") \(item.explanation)"; feedback.textColor = correct ? UIColor(red: 0.10, green: 0.48, blue: 0.25, alpha: 1) : Theme.ink; feedback.isHidden = false
        continueButton.isEnabled = true; continueButton.alpha = 1; continueButton.setTitle(questionIndex == questions.count - 1 ? "Посмотреть результат" : "Следующий вопрос", for: .normal)
    }

    @objc private func continueQuiz() {
        guard answered else { return }
        if questionIndex == questions.count - 1 { finished = true; LearningStore.shared.recordQuiz(score: score); showResults() }
        else { questionIndex += 1; showQuestion() }
    }

    private func showResults() {
        progress.progress = 1; eyebrow.text = "ТЕСТ ЗАВЕРШЁН"; prompt.text = "\(score) из \(questions.count) правильных ответов"; feedback.text = "\(score >= 5 ? "Отличный результат!" : score >= 3 ? "Хорошая база — продолжай практиковаться." : "Повтори темы и попробуй ещё раз.")\n\nТы получил(а) +\(score * 15) XP. Лучший результат сохраняется в личном кабинете."; feedback.textColor = Theme.ink; feedback.isHidden = false
        choiceButtons.forEach { $0.isHidden = true }; continueButton.isHidden = false; continueButton.alpha = 1; continueButton.isEnabled = true; continueButton.setTitle("Пройти ещё раз", for: .normal)
        continueButton.removeTarget(self, action: #selector(continueQuiz), for: .touchUpInside); continueButton.addTarget(self, action: #selector(restartQuiz), for: .touchUpInside)
    }

    @objc private func restartQuiz() {
        questionIndex = 0; score = 0; finished = false
        continueButton.removeTarget(self, action: #selector(restartQuiz), for: .touchUpInside); continueButton.addTarget(self, action: #selector(continueQuiz), for: .touchUpInside)
        showQuestion()
    }
}

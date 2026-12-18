import SwiftUI
import SafariServices
import QuickLook

// MARK: - Мягкая анимация нажатия

struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - Встроенный браузер

private struct SafariContainer: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

private struct StudyWebLink: Identifiable, Hashable {
    let title: String
    let subtitle: String
    let url: String
    var id: String { url }
}

private struct StudyWebLinkRow: View {
    let link: StudyWebLink
    @State private var showBrowser = false

    var body: some View {
        Button { showBrowser = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "safari")
                    .font(.title3)
                    .foregroundStyle(.tint)
                    .frame(width: 34)
                VStack(alignment: .leading, spacing: 3) {
                    Text(link.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                    Text(link.subtitle).font(.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .formulaCard()
        }
        .buttonStyle(PressScaleButtonStyle())
        .sheet(isPresented: $showBrowser) {
            if let url = URL(string: link.url) {
                SafariContainer(url: url).ignoresSafeArea()
            }
        }
    }
}

private enum FIPIStudyLinks {
    static let egeNavigator = StudyWebLink(title: "Навигатор подготовки к ЕГЭ", subtitle: "Рекомендации и темы по всем предметам", url: "https://fipi.ru/navigator-podgotovki/navigator-ege")
    static let ogeNavigator = StudyWebLink(title: "Навигатор подготовки к ОГЭ", subtitle: "Материалы для самостоятельной подготовки", url: "https://fipi.ru/navigator-podgotovki/navigator-oge")
    static let egeDemos = StudyWebLink(title: "Демоверсии ЕГЭ · 2027", subtitle: "Утверждённые демоверсии, спецификации и кодификаторы", url: "https://fipi.ru/ege/demoversii-specifikacii-kodifikatory")
    static let ogeDemos = StudyWebLink(title: "Демоверсии ОГЭ · 2027", subtitle: "Утверждённые демоверсии, спецификации и кодификаторы", url: "https://fipi.ru/oge/demoversii-specifikacii-kodifikatory")
    static let historyRussia = StudyWebLink(title: "История России · Президентская библиотека", subtitle: "Материалы по эпохам от Древней Руси до современной России", url: "https://www.prlib.ru/additional_education/history_Russia")
    static let historyCollection = StudyWebLink(title: "Исторические документы и коллекции", subtitle: "Конституции, архивные документы и материалы для самостоятельной работы", url: "https://www.prlib.ru/education/collection/history")
    static let historyStandard = StudyWebLink(title: "Историко-культурный стандарт", subtitle: "Тематические ориентиры курса отечественной истории", url: "https://k.historyrussia.org/home-old.html?catid=122&id=365%3Aistoriko-kulturnyj-standart&view=article")
    static let egeBank = StudyWebLink(title: "Открытый банк заданий ЕГЭ", subtitle: "Официальный банк ФИПИ", url: "https://fipi.ru/ege/otkrytyy-bank-zadaniy-ege")
    static let egeVideoConsultations = StudyWebLink(title: "Видеоконсультации разработчиков КИМ ЕГЭ", subtitle: "Официальные видеоматериалы ФИПИ", url: "https://fipi.ru/ege/videokonsultatsii-razrabotchikov-kim-yege")
    static let ogeBank = StudyWebLink(title: "Открытый банк заданий ОГЭ", subtitle: "Официальный банк ФИПИ", url: "https://fipi.ru/oge/otkrytyy-bank-zadaniy-oge")
    static let egeRussianStress = StudyWebLink(title: "Орфоэпический список ФИПИ · 2026", subtitle: "Официальный PDF: фонетика и орфоэпия", url: "https://doc.fipi.ru/navigator-podgotki/navigator-ege/2026/ru-1-fonetika.pdf")

    static let dictionaries = [
        StudyWebLink(title: "Грамота.ру — словари", subtitle: "Каталог нормативных и справочных словарей", url: "https://gramota.ru/biblioteka"),
        StudyWebLink(title: "Орфографический словарь: ударение и произношение", subtitle: "Проверка нормативного написания и произношения", url: "https://gramota.ru/biblioteka/slovari/russkij-orfograficheskij-slovar/udarenie-proiznoshenie"),
        StudyWebLink(title: "Русское словесное ударение", subtitle: "Справочник по постановке ударения", url: "https://gramota.ru/biblioteka/slovari/russkoe-slovesnoe-udarenie/udareniya"),
        StudyWebLink(title: "Словарь трудностей русского языка", subtitle: "Сложные случаи употребления и грамматические нормы", url: "https://gramota.ru/biblioteka/slovari/slovar-trudnostej-russkogo-yazyka")
    ]
}

// MARK: - Главный экран русского языка: ровно три раздела

struct RussianHomeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Выбери направление подготовки")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)

                NavigationLink { RussianEGEView() } label: {
                    russianTile("Подготовка к ЕГЭ", subtitle: "Материалы из архива, задания и официальные источники", icon: "graduationcap.fill", color: .red)
                }
                .buttonStyle(PressScaleButtonStyle())

                NavigationLink { RussianVocabularyView() } label: {
                    russianTile("Словарные слова", subtitle: "Написание, ударения и ссылки на словари", icon: "text.book.closed.fill", color: .orange)
                }
                .buttonStyle(PressScaleButtonStyle())

                NavigationLink { GradeListView(subject: .russian) } label: {
                    russianTile("Темы · 7–11 классы", subtitle: "Статьи, правила, примеры и тренировка", icon: "books.vertical.fill", color: .blue)
                }
                .buttonStyle(PressScaleButtonStyle())
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Русский язык")
    }

    private func russianTile(_ title: String, subtitle: String, icon: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.title2).foregroundStyle(color).frame(width: 42)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundStyle(.primary)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .formulaCard()
    }
}

// MARK: - Файлы русского ЕГЭ из присланного архива

private struct RussianExamDocument: Identifiable {
    let id: String
    let title: String
    let file: String
    let ext: String
    let description: String

    var resourceName: String { file }
}

struct RussianEGEView: View {
    @State private var previewURL: URL?

    private let documents: [RussianExamDocument] = [
        .init(id: "r1", title: "Задание 1. Средства связи предложений", file: "ege_rus_task_1_communication", ext: "docx", description: "Материал из загруженного архива"),
        .init(id: "r4a", title: "Задание 4. Справочник по ударениям", file: "ege_rus_task_4_stress_reference", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r4b", title: "Задание 4. Теория орфоэпии", file: "ege_rus_task_4_stress_theory", ext: "doc", description: "Материал из загруженного архива"),
        .init(id: "r4c", title: "Задание 4. Словарь ударений", file: "ege_rus_task_4_stress_dictionary", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r5", title: "Задание 5. Паронимы", file: "ege_rus_task_5_paronyms", ext: "doc", description: "Материал из загруженного архива"),
        .init(id: "r6a", title: "Задание 6. Словарь плеоназмов", file: "ege_rus_task_6_pleonasm_dictionary", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r6b", title: "Задание 6. Лексические нормы", file: "ege_rus_task_6_lexical_norms", ext: "docx", description: "Материал из загруженного архива"),
        .init(id: "r7a", title: "Задание 7. Формы имён существительных", file: "ege_rus_task_7_noun_forms", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r7b", title: "Задание 7. Грамматические нормы: теория", file: "ege_rus_task_7_grammar_theory", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r8", title: "Задание 8. Синтаксические нормы", file: "ege_rus_task_8_syntax_theory", ext: "pdf", description: "Материал из загруженного архива"),
        .init(id: "r9", title: "Задание 9. Словарные слова", file: "ege_rus_task_9_dictionary_words", ext: "docx", description: "Материал из загруженного архива")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Материалы из твоего архива")
                        .font(.headline)
                    Text("Все 11 документов включены в проект приложения. Нажми на файл, чтобы открыть его во встроенном просмотрщике iOS.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .formulaCard()

                ForEach(documents) { doc in
                    Button {
                        if let url = Bundle.main.url(forResource: doc.resourceName, withExtension: doc.ext) {
                            previewURL = url
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: doc.ext == "pdf" ? "doc.richtext.fill" : "doc.text.fill")
                                .font(.title2).foregroundStyle(.red).frame(width: 36)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(doc.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                Text("\(doc.ext.uppercased()) · \(doc.description)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary)
                        }
                        .formulaCard()
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }

                Text("Официальные материалы и актуальные требования")
                    .font(.headline).padding(.top, 8)
                StudyWebLinkRow(link: FIPIStudyLinks.egeNavigator)
                StudyWebLinkRow(link: FIPIStudyLinks.egeDemos)
                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.egeRussianStress)
                Text("Список ударений внутри приложения помечен годом источника: ФИПИ · 2026. Перед экзаменом сверяй его с последней публикацией ФИПИ.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Подготовка к ЕГЭ")
        .navigationBarTitleDisplayMode(.inline)
        .quickLookPreview($previewURL)
    }
}

// MARK: - Словарные слова и ударения

struct RussianVocabularyView: View {
    @State private var mode = 0
    @State private var query = ""
    private let data = StudyLibrary.vocabulary()

    private var words: [RussianWord] {
        let source = mode == 0 ? (data?.spelling ?? []) : (data?.stress ?? [])
        let filtered = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !filtered.isEmpty else { return source }
        return source.filter { $0.word.localizedCaseInsensitiveContains(filtered) || $0.note?.localizedCaseInsensitiveContains(filtered) == true }
    }

    var body: some View {
        List {
            Section {
                Picker("Тип словаря", selection: $mode) {
                    Text("Написание").tag(0)
                    Text("Ударения").tag(1)
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text(mode == 0 ? "Словарные слова" : "Орфоэпический список")) {
                ForEach(words) { word in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(word.word)
                            .font(.headline)
                            .textSelection(.enabled)
                        Text(word.category).font(.caption.weight(.medium)).foregroundStyle(.tint)
                        if let note = word.note {
                            Text(note).font(.footnote).foregroundStyle(.secondary)
                        }
                        if let source = word.source {
                            Text(source).font(.caption2).foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.vertical, 3)
                }
            }

            Section(header: Text("Проверить по словарям")) {
                ForEach(FIPIStudyLinks.dictionaries) { link in
                    StudyWebLinkRow(link: link)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .listRowBackground(Color.clear)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(BackgroundView())
        .navigationTitle("Словарные слова")
        .searchable(text: $query, prompt: "Найти слово")
        .animation(.easeInOut(duration: 0.2), value: mode)
    }
}

// MARK: - Упражнения на вставку пропущенной буквы

struct LetterPracticeView: View {
    @ObservedObject private var store = StudyStore.shared
    let title: String
    let exercises: [LetterExercise]

    @State private var index = 0
    @State private var typed = ""
    @State private var checked = false
    @State private var score = 0

    private var current: LetterExercise? { exercises.indices.contains(index) ? exercises[index] : nil }
    private var isCorrect: Bool { typed.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == current?.answer.lowercased() }

    var body: some View {
        VStack(spacing: 18) {
            if index >= exercises.count {
                Image(systemName: "checkmark.seal.fill").font(.system(size: 48)).foregroundStyle(.green)
                Text("Тренировка завершена").font(.title2.bold())
                Text("Верных ответов: \(score) из \(exercises.count)").foregroundStyle(.secondary)
                Button("Повторить") { index = 0; score = 0; typed = ""; checked = false }
                    .buttonStyle(.borderedProminent)
            } else if let task = current {
                ProgressView(value: Double(index), total: Double(max(exercises.count, 1)))
                Text("Задание \(index + 1) из \(exercises.count)").font(.footnote).foregroundStyle(.secondary)
                Text(task.pattern.replacingOccurrences(of: "_", with: "◯"))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .padding(.vertical, 12)
                Text("Вставь пропущенную букву")
                    .font(.headline)
                TextField("Одна буква", text: $typed)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .multilineTextAlignment(.center)
                    .font(.title2.bold())
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 150)
                    .disabled(checked)
                    .onChange(of: typed) { _, value in
                        if value.count > 1 { typed = String(value.suffix(1)) }
                    }
                if checked {
                    Label(isCorrect ? "Верно" : "Нужно повторить", systemImage: isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(isCorrect ? .green : .orange)
                    Text(task.explain).font(.body).frame(maxWidth: .infinity, alignment: .leading)
                        .formulaCard()
                }
                Spacer(minLength: 4)
                Button(checked ? (index == exercises.count - 1 ? "Завершить" : "Следующее задание") : "Проверить") {
                    if checked {
                        index += 1
                        typed = ""
                        checked = false
                    } else if !typed.isEmpty {
                        checked = true
                        if isCorrect { score += 1 }
                        store.record(task.id, correct: isCorrect)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(!checked && typed.isEmpty)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BackgroundView())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Общие навигаторы и экзаменационные источники

struct ExamPrepView: View {
    let subject: StudySubject

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(subject.title).font(.title2.bold())
                    Text("Официальные материалы ФИПИ для подготовки. На страницах демоверсий можно выбрать документ нужного предмета.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .formulaCard()

                Text("Каталог заданий по экзаменам").font(.headline).padding(.top, 4)
                NavigationLink { ExamTaskCatalogView(subject: subject, kind: "ОГЭ") } label: {
                    examTile("Задания ОГЭ", "Авторские разборы и мини-тесты по типам заданий", icon: "doc.text.magnifyingglass", color: .blue)
                }.buttonStyle(PressScaleButtonStyle())
                NavigationLink { ExamTaskCatalogView(subject: subject, kind: "ЕГЭ") } label: {
                    examTile("Задания ЕГЭ", "Авторские разборы и мини-тесты по типам заданий", icon: "graduationcap.fill", color: .purple)
                }.buttonStyle(PressScaleButtonStyle())

                Text("Навигаторы самостоятельной подготовки").font(.headline).padding(.top, 4)
                StudyWebLinkRow(link: FIPIStudyLinks.egeNavigator)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeNavigator)

                Text("Демоверсии, спецификации и кодификаторы · 2027").font(.headline).padding(.top, 4)
                StudyWebLinkRow(link: FIPIStudyLinks.egeDemos)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeDemos)

                Text("Открытые банки заданий").font(.headline).padding(.top, 4)
                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.egeVideoConsultations)

                if subject == .math {
                    Text("Каталог номеров ЕГЭ по математике").font(.headline).padding(.top, 4)
                    NavigationLink { MathTaskIndexView(level: .base) } label: {
                        examTile("Базовый уровень", "21 номер · пример, разбор и мини-тест", icon: "list.number", color: .orange)
                    }
                    .buttonStyle(PressScaleButtonStyle())
                    NavigationLink { MathTaskIndexView(level: .profile) } label: {
                        examTile("Профильный уровень", "19 номеров · пример, разбор и мини-тест", icon: "function", color: .purple)
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }

                if subject == .russian {
                    Text("Справочники русского языка").font(.headline).padding(.top, 4)
                    ForEach(FIPIStudyLinks.dictionaries) { StudyWebLinkRow(link: $0) }
                }

                Text("Ссылки открываются во встроенном окне браузера приложения. Официальный банк содержит задания; локальные примеры в каталоге математики — учебные аналоги, а не копии КИМ.")
                    .font(.footnote).foregroundStyle(.secondary).padding(.top, 6)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("ОГЭ и ЕГЭ")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func examTile(_ title: String, _ subtitle: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.title2).foregroundStyle(color).frame(width: 38)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline).foregroundStyle(.primary)
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .formulaCard()
    }
}

struct FIPIStudyResourcesView: View {
    var body: some View {
        List {
            Section("Навигаторы") {
                StudyWebLinkRow(link: FIPIStudyLinks.egeNavigator)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeNavigator)
            }
            Section("Демоверсии 2027") {
                StudyWebLinkRow(link: FIPIStudyLinks.egeDemos)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeDemos)
            }
            Section("Открытые банки") {
                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeBank)
            }
        }
        .scrollContentBackground(.hidden)
        .background(BackgroundView())
        .navigationTitle("Материалы ФИПИ")
    }
}

struct TopicSourceLinksView: View {
    let subject: StudySubject

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(subject.title): официальные источники")
                    .font(.title3.bold())
                Text("На навигаторах выбери нужную тему и год подготовки. Банк ФИПИ открывается отдельно, чтобы не смешивать учебный конспект и официальные экзаменационные задания.")
                    .font(.footnote).foregroundStyle(.secondary)
                StudyWebLinkRow(link: FIPIStudyLinks.egeNavigator)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeNavigator)
                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.egeDemos)
                StudyWebLinkRow(link: FIPIStudyLinks.ogeDemos)
                if subject == .russian {
                    Text("Словари и справочники русского языка").font(.headline).padding(.top, 4)
                    ForEach(FIPIStudyLinks.dictionaries) { link in
                        StudyWebLinkRow(link: link)
                    }
                }
                if subject == .history {
                    Text("Исторические источники и материалы").font(.headline).padding(.top, 4)
                    StudyWebLinkRow(link: FIPIStudyLinks.historyRussia)
                    StudyWebLinkRow(link: FIPIStudyLinks.historyCollection)
                    StudyWebLinkRow(link: FIPIStudyLinks.historyStandard)
                }
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Источники ФИПИ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Поэлементная подготовка к ОГЭ и ЕГЭ

private enum ExamKind: String, Identifiable {
    case oge = "ОГЭ"
    case ege = "ЕГЭ"
    var id: String { rawValue }
    var navigatorURL: String { self == .oge ? "https://fipi.ru/navigator-podgotovki/navigator-oge" : "https://fipi.ru/navigator-podgotovki/navigator-ege" }
    var demoURL: String { self == .oge ? "https://fipi.ru/oge/demoversii-specifikacii-kodifikatory" : "https://fipi.ru/ege/demoversii-specifikacii-kodifikatory" }
    var bankURL: String { self == .oge ? "https://fipi.ru/oge/otkrytyy-bank-zadaniy-oge" : "https://fipi.ru/ege/otkrytyy-bank-zadaniy-ege" }
}

private struct ExamTaskCard: Identifiable {
    let id: String
    let number: Int
    let title: String
    let skill: String
    let example: String
    let solution: [String]
    let answer: String
    let quiz: String
    let options: [String]
    let correct: Int
    let explanation: String
}

private enum ExamTaskLibrary {
    // Это авторские тренировочные карточки, а не копии заданий КИМ.
    // Каталог будет расширяться после сверки каждого номера с актуальной спецификацией ФИПИ.
    static func tasks(subject: StudySubject, kind: ExamKind) -> [ExamTaskCard] {
        switch (subject, kind) {
        case (.math, .oge): return [
            task("moge1",1,"Вычисления с числами","Действия с рациональными числами","Вычислите: 2,4 · 5 − 3,6.",["Сначала выполняем умножение: 2,4 · 5 = 12.","Затем вычитание: 12 − 3,6 = 8,4."],"8,4","Чему равно 1,2 · 4 + 0,5?",["4,8","5,3","5,8","6,2"],1,"Сначала умножение, затем сложение: 4,8 + 0,5 = 5,3."),
            task("moge2",2,"Практическая задача","Чтение таблицы и вычисление стоимости","Тетрадь стоит 48 рублей. Сколько стоят 5 таких тетрадей?",["Цена одной тетради — 48 рублей.","Умножаем цену на количество: 48 · 5 = 240."],"240 рублей","Один билет стоит 350 рублей. Сколько стоят 3 билета?",["700","950","1050","1150"],2,"Стоимость нескольких одинаковых билетов равна цене одного билета, умноженной на количество: 350 · 3 = 1050.")]
        case (.math, .ege): return [
            task("mege1",1,"Планиметрия","Площадь прямоугольника","Стороны прямоугольника равны 7 см и 4 см. Найдите площадь.",["Площадь прямоугольника равна произведению его сторон.","S = 7 · 4 = 28 см²."],"28 см²","Стороны прямоугольника 9 см и 6 см. Найдите площадь.",["15 см²","30 см²","54 см²","60 см²"],2,"Площадь равна произведению длины и ширины: 9 · 6 = 54 см²."),
            task("mege2",2,"Вероятность","Классическая вероятность","В коробке 3 красных и 2 синих шара. Какова вероятность достать красный шар?",["Всего шаров: 3 + 2 = 5.","Благоприятных исходов 3, поэтому P = 3/5."],"0,6","В мешке 4 белых и 6 чёрных жетонов. Найдите вероятность выбрать белый.",["0,4","0,6","0,25","0,75"],0,"Всего 10 жетонов, белых 4. Вероятность 4/10 = 0,4.")]
        case (.physics, .oge): return [
            task("poge1",1,"Механическое движение","Скорость, путь и время","Автомобиль проехал 120 км за 2 часа. Найдите среднюю скорость.",["Используем формулу v = s/t.","Подставляем: v = 120/2 = 60 км/ч."],"60 км/ч","Путь 150 км пройден за 3 часа. Чему равна скорость?",["30 км/ч","45 км/ч","50 км/ч","60 км/ч"],2,"Средняя скорость равна пути, делённому на время: 150/3 = 50 км/ч."),
            task("poge2",2,"Плотность вещества","Масса и объём","Масса тела 600 г, объём 200 см³. Найдите плотность.",["Формула плотности: ρ = m/V.","ρ = 600/200 = 3 г/см³."],"3 г/см³","Масса 500 г, объём 100 см³. Плотность равна…",["2 г/см³","5 г/см³","10 г/см³","50 г/см³"],1,"Плотность — масса, делённая на объём: 500/100 = 5 г/см³.")]
        case (.physics, .ege): return [
            task("pege1",1,"Кинематика","Равноускоренное движение","Тело начинает движение из состояния покоя с ускорением 2 м/с². Найдите скорость через 5 с.",["Для равноускоренного движения v = v₀ + at.","v₀ = 0, a = 2 м/с², t = 5 с.","v = 0 + 2 · 5 = 10 м/с."],"10 м/с","Тело стартует из покоя с ускорением 3 м/с². Скорость через 4 с?",["7 м/с","12 м/с","14 м/с","24 м/с"],1,"v = at = 3 · 4 = 12 м/с."),
            task("pege2",2,"Динамика","Второй закон Ньютона","На тело массой 4 кг действует равнодействующая сила 12 Н. Найдите ускорение.",["Второй закон Ньютона: F = ma.","Выражаем ускорение: a = F/m.","a = 12/4 = 3 м/с²."],"3 м/с²","Сила 20 Н действует на тело массой 5 кг. Найдите ускорение.",["2 м/с²","4 м/с²","5 м/с²","100 м/с²"],1,"a = F/m = 20/5 = 4 м/с².")]
        case (.russian, .oge): return [
            task("roge1",1,"Понимание текста","Определение основной мысли","Прочитай небольшой текст и сформулируй, какую главную мысль должен передать автор.",["Определи тему: о чём говорится в тексте.","Найди мысль, которая объединяет все примеры и детали.","Не подменяй основную мысль отдельной подробностью."],"Главная мысль формулируется одним законченным предложением.","Что помогает определить основную мысль текста?",["Только первое слово","Общая мысль, объединяющая содержание","Количество абзацев","Самое длинное предложение"],1,"Основная мысль выражает то, ради чего автор создал текст; её нужно подтверждать всем содержанием."),
            task("roge2",2,"Средства выразительности","Распознавание эпитета","Определи средство выразительности в сочетании «золотая осень».",["Эпитет — образное определение, подчёркивающее признак.","Слово «золотая» передаёт не материал, а цвет и красоту осени."],"Эпитет","Какое средство выразительности использовано в выражении «лес задумался»?",["Олицетворение","Гипербола","Сравнение","Антитеза"],0,"Неживому объекту приписано действие человека — это олицетворение.")]
        case (.russian, .ege): return [
            task("rege1",1,"Средства связи предложений","Лексический повтор и местоименная связь","В двух соседних предложениях найди слово или местоимение, которое связывает их по смыслу.",["Сопоставь ключевые слова соседних предложений.","Проверь, заменяет ли местоимение ранее названное существительное.","Убедись, что связь относится именно к указанным предложениям."],"Зависит от предложенного текста.","Какое средство связи использовано: «На столе лежала книга. Она была раскрыта»?",["Антоним","Местоименная связь","Вводное слово","Союз между частями сложного предложения"],1,"Местоимение «она» заменяет существительное «книга» из предыдущего предложения."),
            task("rege2",2,"Лексические нормы","Точность словоупотребления","Выбери нормативное сочетание: «оказать помощь» или «произвести помощь».",["Проверь устойчивую сочетаемость глагола и существительного.","Нормативный вариант — «оказать помощь»."],"Оказать помощь","Выбери нормативное сочетание.",["Одеть пальто","Надеть пальто","Оплатить за проезд","Уверенность в победу"],1,"Правильно: надеть пальто; оплатить проезд; уверенность в победе.")]
        case (.history, .oge): return [
            task("hoge1",1,"Хронология","Расположение событий по времени","Расположи события: Крещение Руси; призвание варягов; Ледовое побоище.",["Призвание варягов традиционно датируется 862 годом.","Крещение Руси произошло в 988 году.","Ледовое побоище состоялось в 1242 году."],"862 → 988 → 1242","Какое событие произошло раньше?",["Крещение Руси","Ледовое побоище","Призвание варягов","Куликовская битва"],2,"Призвание варягов относится к IX веку и предшествует остальным перечисленным событиям."),
            task("hoge2",2,"Исторические источники","Работа с письменным источником","При анализе отрывка летописи определи эпоху, автора (если известен) и описываемое событие.",["Выдели имена, географические названия и даты.","Сопоставь детали с изученными событиями.","Не делай вывод только по одному незнакомому слову."],"Ответ подтверждается признаками текста.","Что является письменным историческим источником?",["Берестяная грамота","Курган","Монета без надписи","Остатки жилища"],0,"Берестяная грамота содержит письменный текст и относится к письменным источникам.")]
        case (.history, .ege): return [
            task("hege1",1,"Историческая хронология","Соотнесение событий и дат","Укажи век события, произошедшего в 1612 году.",["Для определения века раздели год на сотни.","Годы 1601–1700 относятся к XVII веку."],"XVII век","К какому веку относится 1812 год?",["XVII","XVIII","XIX","XX"],2,"1812 год входит в промежуток 1801–1900 годов — это XIX век."),
            task("hege2",2,"Исторические личности","Связь личности и события","Назови российского императора, при котором началась Отечественная война 1812 года.",["Событие относится к периоду правления Александра I.","Сверь имя правителя с хронологическими рамками."],"Александр I","Кто был российским императором в 1812 году?",["Пётр I","Александр I","Николай I","Александр II"],1,"В 1812 году российским императором был Александр I.")]
        case (.social, .oge): return [
            task("soge1",1,"Человек и общество","Сферы общественной жизни","Определи, к какой сфере относится деятельность школы по обучению учеников.",["Обучение связано с передачей знаний и социализацией.","Это относится к духовной сфере общественной жизни."],"Духовная сфера","К какой сфере относится производство автомобилей?",["Экономическая","Политическая","Духовная","Социальная"],0,"Производство товаров относится к экономической сфере."),
            task("soge2",2,"Экономика","Факторы производства","Назови фактор производства, который включает оборудование и здания.",["Оборудование и здания используются для создания товаров и услуг.","В экономике их относят к капиталу."],"Капитал","Какой фактор производства обозначает труд работников?",["Земля","Труд","Капитал","Предпринимательство"],1,"Труд — деятельность людей по производству товаров и оказанию услуг.")]
        case (.social, .ege): return [
            task("sege1",1,"Человек и общество","Познание и истина","Объясни различие между абсолютной и относительной истиной.",["Абсолютная истина — полное и неизменное знание о предмете.","Относительная истина — знание неполное и уточняемое по мере развития науки."],"Абсолютная истина полна; относительная уточняется.","Какое знание называют относительной истиной?",["Полное и окончательное","Неполное, исторически развивающееся","Заведомо ложное","Не связанное с действительностью"],1,"Относительная истина отражает объект верно, но не исчерпывает его полностью."),
            task("sege2",2,"Экономика","Спрос и предложение","Объясни, что обычно происходит со спросом на товар при снижении его цены при прочих равных условиях.",["По закону спроса при прочих равных условиях снижение цены обычно увеличивает величину спроса.","Важно учитывать оговорку «при прочих равных условиях»."],"Величина спроса обычно увеличивается.","Что показывает закон спроса?",["При росте цены величина спроса обычно растёт","При снижении цены величина спроса обычно растёт","Цена не влияет на спрос","Спрос всегда равен предложению"],1,"Закон спроса описывает обратную зависимость между ценой и величиной спроса при прочих равных условиях.")]
        case (.english, .oge): return [
            task("engoge1",1,"Reading","Understanding the main idea","Read a short text and choose the sentence that best describes its main idea.",["Read the whole text first.","Find the repeated topic and the author's main message.","Avoid choosing an answer that mentions only one small detail."],"The answer depends on the text.","Which strategy is best for finding the main idea?",["Read only the title","Look for the central message of the whole text","Choose the longest option","Ignore the final paragraph"],1,"The main idea summarizes the whole text, not just one detail."),
            task("engoge2",2,"Grammar","Present Simple","Complete: She ___ to school every day.",["The subject is third-person singular: she.","In Present Simple, add -s to most verbs after he/she/it."],"goes","Choose the correct form: He ___ football on Sundays.",["play","plays","playing","played"],1,"With he/she/it in Present Simple, the verb usually takes -s: plays.")]
        case (.english, .ege): return [
            task("enge1",1,"Listening","Understanding key information","Listen for names, numbers, places and the speaker's main intention.",["Read the answer options before listening.","Listen once for the general idea.","Listen again for the detail that distinguishes the options."],"Depends on the recording.","What should you do before listening?",["Read the answer options","Translate every word","Choose randomly","Ignore the task"],0,"Reading the options prepares you to listen for relevant information."),
            task("enge2",2,"Grammar and vocabulary","Word formation","Choose the correct form of the word in brackets to complete the sentence.",["Identify the part of speech required by the sentence.","Check whether a prefix or suffix is needed.","Read the completed sentence to verify meaning and grammar."],"Depends on the sentence.","Which suffix commonly forms an adjective from care?",["-ful","-ness","-ly","-ment"],0,"Careful is an adjective formed with the suffix -ful.")]
        default: return []
        }
    }

    private static func task(_ id: String, _ number: Int, _ title: String, _ skill: String, _ example: String, _ solution: [String], _ answer: String, _ quiz: String, _ options: [String], _ correct: Int, _ explanation: String) -> ExamTaskCard {
        ExamTaskCard(id: id, number: number, title: title, skill: skill, example: example, solution: solution, answer: answer, quiz: quiz, options: options, correct: correct, explanation: explanation)
    }
}

struct ExamTaskCatalogView: View {
    let subject: StudySubject
    let kind: String

    private var exam: ExamKind { kind == "ОГЭ" ? .oge : .ege }
    private var tasks: [ExamTaskCard] { ExamTaskLibrary.tasks(subject: subject, kind: exam) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Тренировочные типы заданий")
                    .font(.title3.bold())
                Text("Это авторские учебные карточки, а не официальные номера КИМ и не копии заданий ФИПИ. Номер карточки нужен только для навигации. Реальную нумерацию и формулировки сверяй с демоверсией и спецификацией ФИПИ соответствующего года.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .formulaCard()
                ForEach(tasks) { task in
                    NavigationLink {
                        ExamTaskDetailView(subject: subject, kind: exam, task: task)
                    } label: {
                        HStack(spacing: 12) {
                            Text("\(task.number)").font(.title2.bold()).foregroundStyle(subject.color).frame(width: 38)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(task.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                Text(task.skill).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .formulaCard()
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                Text("Официальные источники") .font(.headline).padding(.top, 4)
                StudyWebLinkRow(link: StudyWebLink(title: "Навигатор ФИПИ · \(exam.rawValue)", subtitle: "Теория и рекомендации по темам предмета", url: exam.navigatorURL))
                StudyWebLinkRow(link: StudyWebLink(title: "Открытый банк ФИПИ · \(exam.rawValue)", subtitle: "Официальные задания для самостоятельной практики", url: exam.bankURL))
                StudyWebLinkRow(link: StudyWebLink(title: "Демоверсия и спецификация · 2027", subtitle: "Проверь актуальную структуру и номера заданий", url: exam.demoURL))
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("\(subject.title) · \(exam.rawValue)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ExamTaskDetailView: View {
    let subject: StudySubject
    let kind: ExamKind
    let task: ExamTaskCard
    @State private var selected = -1
    @State private var checked = false

    private var videoSearchQuery: String {
        let query = "разбор \(kind.rawValue) \(subject.title) \(task.title) \(task.skill) 2027"
        return query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
    }

    private var videoSearchURL: String {
        "https://www.youtube.com/results?search_query=\(videoSearchQuery)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                Text(task.title).font(.title2.bold())
                Text(task.skill).font(.subheadline).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Пример с разбором").font(.headline)
                    Text(task.example).font(.body)
                    ForEach(Array(task.solution.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(index + 1).").fontWeight(.semibold).foregroundStyle(subject.color)
                            Text(step).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Text("Ответ: \(task.answer)").font(.headline).foregroundStyle(.green)
                }
                .formulaCard()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Проверь себя").font(.headline)
                    Text(task.quiz)
                    ForEach(Array(task.options.enumerated()), id: \.offset) { index, option in
                        Button {
                            if !checked { selected = index }
                        } label: {
                            HStack {
                                Text(option).foregroundStyle(.primary)
                                Spacer()
                                if selected == index { Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint) }
                            }
                            .padding(10)
                            .background(selected == index ? subject.color.opacity(0.13) : Color.secondary.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                    Button(checked ? "Попробовать ещё раз" : "Проверить ответ") {
                        if checked { selected = -1; checked = false } else { checked = true }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selected < 0 && !checked)
                    if checked {
                        Label(selected == task.correct ? "Верно" : "Разберём ошибку", systemImage: selected == task.correct ? "checkmark.circle.fill" : "info.circle.fill")
                            .foregroundStyle(selected == task.correct ? .green : .orange)
                        Text(task.explanation).font(.callout)
                        Text("Правильный ответ: \(task.options[task.correct])").font(.subheadline.weight(.semibold))
                    }
                }
                .formulaCard()

                Text("Дополнительные материалы").font(.headline)
                StudyWebLinkRow(link: StudyWebLink(title: "Навигатор ФИПИ", subtitle: "Официальное объяснение тематического блока", url: kind.navigatorURL))
                StudyWebLinkRow(link: StudyWebLink(title: "Открытый банк ФИПИ", subtitle: "Подбор официальных заданий", url: kind.bankURL))
                StudyWebLinkRow(link: StudyWebLink(title: "YouTube · поиск видеоразбора", subtitle: "Результаты поиска по предмету и теме тренировочной карточки", url: videoSearchURL))
                StudyWebLinkRow(link: StudyWebLink(title: "Rutube · поиск видеоразбора", subtitle: "Поиск роликов по теме карточки", url: "https://rutube.ru/search/?query=\(videoSearchQuery)"))
                StudyWebLinkRow(link: StudyWebLink(title: "VK Видео · поиск видеоразбора", subtitle: "Поиск роликов по теме карточки", url: "https://vkvideo.ru/video?q=\(videoSearchQuery)"))
                Text("Видеоссылки пока ведут на результаты поиска, а не на конкретные проверенные ролики. Перед добавлением в постоянную подборку нужно проверить, что видео разбирает именно этот номер и актуальную модель экзамена.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Задание \(task.number)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Конспекты истории из имеющейся библиотеки приложения

struct HistoryConspectusView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Тематические конспекты по классам")
                    .font(.title2.bold())
                Text("В загруженных архивах не было файлов школьных учебников истории. Поэтому здесь собраны темы, уже имеющиеся в приложении; они не обозначаются как пересказ конкретных параграфов учебника.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .formulaCard()
                ForEach(7...11, id: \.self) { grade in
                    if let course = StudyLibrary.course(.history, grade: grade) {
                        NavigationLink { TopicListView(subject: .history, grade: grade) } label: {
                            HStack(spacing: 12) {
                                Text("\(grade)").font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(.brown).frame(width: 40)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(grade) класс").font(.headline).foregroundStyle(.primary)
                                    Text("\(course.topics.count) тем в библиотеке").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                            .formulaCard()
                        }
                        .buttonStyle(PressScaleButtonStyle())
                    }
                }
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("История · конспекты")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Задания ЕГЭ по математике: базовый и профильный уровни

struct MathExamTask: Identifiable {
    let number: Int
    let title: String
    let example: String
    let steps: [String]
    let answer: String
    let question: String
    let options: [String]
    let correctIndex: Int
    let explain: String
    var id: String { "math-\(number)-\(title)" }
}

enum MathExamLevel: String, CaseIterable, Identifiable {
    case base, profile
    var id: String { rawValue }
    var title: String { self == .base ? "Базовый уровень" : "Профильный уровень" }
    var tasks: [MathExamTask] { self == .base ? MathExamTaskData.base : MathExamTaskData.profile }
}

private enum MathExamTaskData {
    static let base: [MathExamTask] = [
        t(1, "Простейшие текстовые задачи", "Товар стоил 2400 рублей. После скидки 25% найдите новую цену.", ["25% от 2400: 2400 × 0,25 = 600.", "Вычтем скидку: 2400 − 600 = 1800."], "1800 рублей", "Цена 1000 рублей уменьшилась на 10%. Какова новая цена?", ["900", "990", "100", "1100"], 0, "10% от 1000 — это 100. Новая цена: 1000 − 100 = 900."),
        t(2, "Размеры и единицы измерения", "Переведите 3,5 часа в минуты.", ["В одном часе 60 минут.", "3,5 × 60 = 210 минут."], "210 минут", "Сколько минут составляют 2,4 часа?", ["124", "140", "144", "240"], 2, "2,4 × 60 = 144 минуты."),
        t(3, "Чтение графиков и диаграмм", "По графику видно, что за 4 часа пройдено 180 км. Найдите среднюю скорость.", ["Средняя скорость равна пути, делённому на время.", "180 : 4 = 45 км/ч."], "45 км/ч", "За 3 часа автомобиль прошёл 210 км. Какова средняя скорость?", ["60", "65", "70", "75"], 2, "210 : 3 = 70 км/ч."),
        t(4, "Преобразования выражений и формулы", "Упростите выражение 2(x + 3) − x.", ["Раскроем скобки: 2x + 6 − x.", "Приведём подобные: x + 6."], "x + 6", "При a = 3 найдите (a + 2)² − a².", ["10", "12", "16", "25"], 2, "(3 + 2)² − 3² = 25 − 9 = 16."),
        t(5, "Начала теории вероятностей", "В коробке 4 красных и 6 синих шаров. Найдите вероятность достать красный шар.", ["Всего шаров: 4 + 6 = 10.", "Благоприятных исходов 4, поэтому P = 4/10 = 0,4."], "0,4", "В мешке 3 белых и 7 чёрных фишек. Какова вероятность выбрать белую?", ["0,3", "0,7", "3", "0,1"], 0, "Всего 10 фишек, белых 3. Вероятность равна 3/10 = 0,3."),
        t(6, "Выбор оптимального варианта", "Пакет из 6 билетов стоит 540 рублей, а пакет из 4 — 400 рублей. Сравните цену одного билета.", ["Первый вариант: 540 : 6 = 90 рублей.", "Второй вариант: 400 : 4 = 100 рублей.", "Выгоднее первый вариант."], "Пакет из 6 билетов", "8 одинаковых предметов стоят 560 рублей, а 5 — 375 рублей. Где цена одного предмета ниже?", ["В наборе из 8", "В наборе из 5", "Одинакова", "Недостаточно данных"], 0, "560 : 8 = 70 рублей; 375 : 5 = 75 рублей. Выгоднее набор из 8."),
        t(7, "Анализ графиков и диаграмм", "Для функции y = 2x + 3 найдите y при x = 4.", ["Подставим x = 4: y = 2 × 4 + 3.", "Получаем y = 11."], "11", "Для функции y = 3x − 2 найдите y при x = 5.", ["8", "13", "15", "17"], 1, "3 × 5 − 2 = 13."),
        t(8, "Анализ утверждений", "Проверьте утверждение: сумма чётного и нечётного числа всегда нечётная.", ["Чётное число делится на 2 без остатка.", "При прибавлении нечётного числа результат не делится на 2 без остатка.", "Утверждение верно."], "Верно", "Какое утверждение верно для любого целого n?", ["2n — нечётное", "2n + 1 — чётное", "2n + 1 — нечётное", "n всегда положительно"], 2, "2n — чётное число, поэтому 2n + 1 нечётно."),
        t(9, "Задачи на квадратной решётке", "Прямоугольник на клетчатой бумаге имеет стороны 5 и 3 клетки. Найдите площадь.", ["Площадь прямоугольника равна произведению сторон.", "5 × 3 = 15 квадратных клеток."], "15", "Прямоугольник занимает 6 клеток по горизонтали и 2 по вертикали. Сколько клеток внутри?", ["8", "12", "14", "16"], 1, "Площадь равна 6 × 2 = 12 клеток."),
        t(10, "Прикладная геометрия", "Найдите периметр прямоугольника со сторонами 5 см и 8 см.", ["Периметр: P = 2(a + b).", "P = 2(5 + 8) = 26 см."], "26 см", "Найдите периметр прямоугольника со сторонами 4 см и 9 см.", ["13", "18", "26", "36"], 2, "P = 2 × (4 + 9) = 26 см."),
        t(11, "Прикладная стереометрия", "Прямоугольная коробка имеет размеры 2 см, 3 см и 5 см. Найдите её объём.", ["Объём прямоугольного параллелепипеда V = abc.", "V = 2 × 3 × 5 = 30 см³."], "30 см³", "Коробка имеет размеры 2 × 4 × 3 см. Чему равен объём?", ["9", "12", "18", "24"], 3, "V = 2 × 4 × 3 = 24 см³."),
        t(12, "Планиметрия", "Найдите площадь треугольника с основанием 10 см и высотой 6 см.", ["Площадь треугольника S = ah/2.", "S = 10 × 6 / 2 = 30 см²."], "30 см²", "Основание треугольника 8 см, высота 5 см. Найдите площадь.", ["13", "20", "40", "80"], 1, "S = 8 × 5 / 2 = 20 см²."),
        t(13, "Задачи по стереометрии", "Основание прямой призмы имеет площадь 6 см², высота призмы 4 см. Найдите объём.", ["Объём призмы равен площади основания, умноженной на высоту.", "V = 6 × 4 = 24 см³."], "24 см³", "У куба ребро 2 см. Найдите объём.", ["6", "8", "12", "16"], 1, "V = 2³ = 8 см³."),
        t(14, "Вычисления", "Вычислите (7 × 8 − 12) : 2.", ["Сначала умножение: 7 × 8 = 56.", "Вычитание: 56 − 12 = 44.", "Деление: 44 : 2 = 22."], "22", "Вычислите (36 + 12) : 4.", ["10", "12", "14", "16"], 1, "Сначала 36 + 12 = 48, затем 48 : 4 = 12."),
        t(15, "Проценты в текстовых задачах", "Найдите 15% от 360.", ["15% = 0,15.", "360 × 0,15 = 54."], "54", "Найдите 20% от 250.", ["25", "40", "50", "80"], 2, "250 × 0,2 = 50."),
        t(16, "Вычисления и преобразования", "Вычислите 3/4 + 1/8.", ["Общий знаменатель — 8.", "3/4 = 6/8; 6/8 + 1/8 = 7/8."], "7/8", "Вычислите 1/2 + 1/6.", ["1/3", "2/3", "3/8", "1"], 1, "1/2 = 3/6; 3/6 + 1/6 = 4/6 = 2/3."),
        t(17, "Простейшие уравнения", "Решите уравнение 4x − 9 = 15.", ["Прибавим 9: 4x = 24.", "Разделим на 4: x = 6."], "6", "Решите 3x + 5 = 20.", ["3", "5", "7", "15"], 1, "3x = 15, значит x = 5."),
        t(18, "Неравенства", "Решите неравенство 3x − 6 > 9.", ["Прибавим 6: 3x > 15.", "Разделим на 3: x > 5."], "x > 5", "Решите 2x + 1 > 7.", ["x > 2", "x > 3", "x < 3", "x > 4"], 1, "2x > 6, следовательно x > 3."),
        t(19, "Числа и их свойства", "Найдите наименьшее трёхзначное число, кратное 12.", ["100 : 12 = 8 с остатком 4.", "Следующее целое кратное: 12 × 9 = 108."], "108", "Какое наименьшее натуральное число делится и на 4, и на 6?", ["8", "10", "12", "24"], 2, "Наименьшее общее кратное чисел 4 и 6 равно 12."),
        t(20, "Текстовые задачи", "Автомобиль ехал со скоростью 60 км/ч в течение 2,5 часа. Найдите путь.", ["Путь s = vt.", "s = 60 × 2,5 = 150 км."], "150 км", "Поезд двигался со скоростью 80 км/ч в течение 3 часов. Какой путь он прошёл?", ["160", "200", "240", "300"], 2, "s = 80 × 3 = 240 км."),
        t(21, "Задачи на смекалку", "Найдите наименьшее целое число от 10 до 20, которое делится и на 3, и на 4.", ["Число должно делиться на НОК(3, 4) = 12.", "В указанном промежутке подходит 12."], "12", "Какое наименьшее число больше 20 делится и на 5, и на 6?", ["24", "25", "30", "36"], 2, "Наименьшее общее кратное 5 и 6 равно 30; это ближайшее общее кратное больше 20.")
    ]

    static let profile: [MathExamTask] = [
        t(1, "Планиметрия", "Прямоугольный треугольник имеет катеты 6 см и 8 см. Найдите его площадь.", ["Площадь прямоугольного треугольника равна половине произведения катетов.", "S = 6 × 8 / 2 = 24 см²."], "24 см²", "Катеты прямоугольного треугольника равны 5 и 12. Найдите площадь.", ["17", "30", "60", "120"], 1, "S = 5 × 12 / 2 = 30."),
        t(2, "Векторы", "Даны векторы a = (2; −3) и b = (1; 5). Найдите a + b.", ["Складываем соответствующие координаты.", "(2 + 1; −3 + 5) = (3; 2)."], "(3; 2)", "Найдите сумму векторов (4; 1) и (−2; 3).", ["(2; 4)", "(6; −2)", "(−8; 3)", "(2; −4)"], 0, "(4 − 2; 1 + 3) = (2; 4)."),
        t(3, "Стереометрия", "Найдите объём куба с ребром 3 см.", ["Объём куба V = a³.", "V = 3³ = 27 см³."], "27 см³", "Найдите объём куба с ребром 2 см.", ["4", "6", "8", "12"], 2, "2³ = 8."),
        t(4, "Классическая вероятность", "В коробке 3 зелёных и 5 жёлтых шаров. Найдите вероятность достать зелёный шар.", ["Всего 3 + 5 = 8 шаров.", "Благоприятных исходов 3, поэтому P = 3/8."], "3/8", "В мешке 2 белых и 6 чёрных фишек. Найдите вероятность выбрать белую.", ["1/8", "1/4", "1/3", "3/4"], 1, "2 из 8 фишек белые: 2/8 = 1/4."),
        t(5, "Вероятности сложных событий", "События A и B независимы: P(A) = 0,2; P(B) = 0,5. Найдите вероятность наступления хотя бы одного из них.", ["Вероятность, что не наступит ни одно: (1 − 0,2)(1 − 0,5) = 0,4.", "Вероятность хотя бы одного: 1 − 0,4 = 0,6."], "0,6", "Независимые события имеют вероятности 0,4 и 0,5. Найдите вероятность хотя бы одного события.", ["0,2", "0,5", "0,7", "0,9"], 2, "P(хотя бы одно) = 1 − (1 − 0,4)(1 − 0,5) = 1 − 0,3 = 0,7."),
        t(6, "Простейшие уравнения", "Решите уравнение 5x − 4 = 21.", ["Прибавим 4: 5x = 25.", "Разделим на 5: x = 5."], "5", "Решите 7x + 2 = 30.", ["2", "3", "4", "5"], 2, "7x = 28, поэтому x = 4."),
        t(7, "Вычисления и преобразования", "Вычислите √81 + 2³.", ["√81 = 9.", "2³ = 8; 9 + 8 = 17."], "17", "Вычислите √64 + 3².", ["15", "17", "19", "21"], 1, "√64 = 8, 3² = 9, сумма равна 17."),
        t(8, "Производная и её применение", "Найдите значение производной f(x) = x² + 3x при x = 2.", ["f′(x) = 2x + 3.", "f′(2) = 4 + 3 = 7."], "7", "Для f(x) = x² − 4x найдите f′(3).", ["0", "2", "3", "6"], 1, "f′(x) = 2x − 4; f′(3) = 6 − 4 = 2."),
        t(9, "Задачи с прикладным содержанием", "Расстояние вычисляется по формуле s = vt. Найдите путь при v = 72 км/ч и t = 1,5 ч.", ["Подставим значения: s = 72 × 1,5.", "Получаем 108 км."], "108 км", "По формуле s = vt найдите путь при v = 60 км/ч и t = 2 ч.", ["30", "60", "120", "180"], 2, "s = 60 × 2 = 120 км."),
        t(10, "Текстовые задачи", "Три одинаковых насоса наполняют резервуар за 4 часа. За сколько часов наполнят его два таких насоса при одинаковой производительности?", ["Работа составляет 3 × 4 = 12 насосо-часов.", "Два насоса выполнят её за 12 : 2 = 6 часов."], "6 часов", "Четыре одинаковых рабочих выполняют работу за 3 дня. За сколько дней её выполнят 2 рабочих той же производительности?", ["4", "5", "6", "8"], 2, "Объём работы 4 × 3 = 12 человеко-дней; 12 : 2 = 6 дней."),
        t(11, "Графики функций", "Для функции y = 3x − 2 найдите y при x = 4.", ["Подставим x = 4.", "y = 3 × 4 − 2 = 10."], "10", "Для y = 2x + 1 найдите y при x = 5.", ["9", "10", "11", "12"], 2, "2 × 5 + 1 = 11."),
        t(12, "Наибольшее и наименьшее значения функции", "Найдите наименьшее значение f(x) = x² − 6x + 10 на отрезке [0; 5].", ["Вершина параболы имеет абсциссу x = −b/(2a) = 3.", "Точка 3 принадлежит отрезку; f(3) = 9 − 18 + 10 = 1.", "На концах: f(0) = 10, f(5) = 5. Минимум равен 1."], "1", "Найдите наименьшее значение x² − 4x + 8 на отрезке [0; 4].", ["2", "3", "4", "8"], 2, "Вершина при x = 2; значение 4 − 8 + 8 = 4."),
        t(13, "Уравнения", "Решите x² − 7x + 12 = 0.", ["Подберём разложение: (x − 3)(x − 4) = 0.", "Корни: x = 3 и x = 4."], "3; 4", "Решите x² − 5x + 6 = 0.", ["1 и 6", "2 и 3", "−2 и −3", "1 и 5"], 1, "(x − 2)(x − 3) = 0, поэтому корни 2 и 3."),
        t(14, "Стереометрическая задача", "Найдите объём куба с ребром 4 см.", ["Объём куба V = a³.", "V = 4³ = 64 см³."], "64 см³", "Найдите объём куба с ребром 5 см.", ["25", "75", "100", "125"], 3, "5³ = 125."),
        t(15, "Неравенства", "Решите неравенство (x − 1)(x − 5) > 0.", ["Нули множителей: x = 1 и x = 5.", "Произведение положительно вне промежутка между корнями.", "Ответ: x < 1 или x > 5."], "(−∞; 1) ∪ (5; +∞)", "Решите (x − 2)(x − 6) > 0.", ["2 < x < 6", "x < 2 или x > 6", "x > 2", "x < 6"], 1, "При положительном старшем коэффициенте произведение положительно вне корней: x < 2 или x > 6."),
        t(16, "Экономическая задача", "Сумма 20 000 рублей увеличилась на 5%. Найдите новую сумму.", ["5% от 20 000: 20 000 × 0,05 = 1000.", "20 000 + 1000 = 21 000 рублей."], "21 000 рублей", "Величина 10 000 рублей увеличилась на 8%. Какое значение получилось?", ["10 080", "10 800", "11 000", "18 000"], 1, "10 000 × 1,08 = 10 800."),
        t(17, "Планиметрическая задача", "В параллелограмме один угол равен 65°. Найдите смежный с ним угол.", ["Соседние углы параллелограмма в сумме дают 180°.", "180° − 65° = 115°."], "115°", "Один угол параллелограмма равен 72°. Чему равен соседний угол?", ["72°", "98°", "108°", "118°"], 2, "180° − 72° = 108°. "),
        t(18, "Задача с параметром", "При каких значениях параметра a уравнение x² = a имеет два различных действительных корня?", ["Если a > 0, корни равны √a и −√a и различны.", "При a = 0 корень один; при a < 0 действительных корней нет."], "a > 0", "Уравнение x² = a имеет два различных действительных корня, когда…", ["a < 0", "a = 0", "a > 0", "при любом a"], 2, "При положительном a существуют два различных корня ±√a."),
        t(19, "Числа и их свойства", "Найдите наибольший общий делитель чисел 36 и 60.", ["Разложим: 36 = 2² × 3²; 60 = 2² × 3 × 5.", "Общие простые множители в минимальных степенях: 2² × 3 = 12."], "12", "Найдите НОД чисел 48 и 72.", ["8", "12", "18", "24"], 3, "48 = 2⁴ × 3; 72 = 2³ × 3². НОД = 2³ × 3 = 24.")
    ]

    private static func t(_ number: Int, _ title: String, _ example: String, _ steps: [String], _ answer: String, _ question: String, _ options: [String], _ correct: Int, _ explain: String) -> MathExamTask {
        MathExamTask(number: number, title: title, example: example, steps: steps, answer: answer, question: question, options: options, correctIndex: correct, explain: explain)
    }
}

struct MathTaskIndexView: View {
    private let level: MathExamLevel

    init(level: MathExamLevel) { self.level = level }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("\(level.tasks.count) заданий в структуре ЕГЭ-2027")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(level.tasks) { task in
                    NavigationLink { MathTaskDetailView(task: task, level: level) } label: {
                        HStack(spacing: 12) {
                            Text("\(task.number)")
                                .font(.system(size: 23, weight: .bold, design: .rounded))
                                .foregroundStyle(.orange)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(task.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                Text("Пример · разбор · мини-тест").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .formulaCard()
                    }
                    .buttonStyle(PressScaleButtonStyle())
                }
                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle(level.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct MathTaskDetailView: View {
    let task: MathExamTask
    let level: MathExamLevel
    @State private var selected: Int?
    @State private var checked = false

    private var correct: Bool { selected == task.correctIndex }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Задание №\(task.number) · \(level.title)")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                Text(task.title).font(.title2.bold())

                VStack(alignment: .leading, spacing: 9) {
                    Text("Учебный пример").font(.headline)
                    Text(task.example).font(.body)
                    ForEach(Array(task.steps.enumerated()), id: \.offset) { i, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(i + 1).").font(.callout.weight(.semibold)).foregroundStyle(.secondary)
                            Text(step).font(.callout)
                        }
                    }
                    Text("Ответ: \(task.answer)").font(.callout.weight(.semibold)).foregroundStyle(.green)
                }
                .formulaCard()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Проверь себя").font(.headline)
                    Text(task.question).font(.body.weight(.medium))
                    ForEach(Array(task.options.enumerated()), id: \.offset) { i, option in
                        Button {
                            if !checked { selected = i }
                        } label: {
                            HStack {
                                Image(systemName: selected == i ? "largecircle.fill.circle" : "circle")
                                Text(option).multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .foregroundStyle(selected == i ? Color.accentColor : Color.primary)
                            .padding(10)
                            .background(selected == i ? Color.accentColor.opacity(0.10) : Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        .disabled(checked)
                    }
                    if checked {
                        Label(correct ? "Верно" : "Нужно повторить", systemImage: correct ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                            .font(.headline).foregroundStyle(correct ? .green : .orange)
                        Text(task.explain).font(.callout)
                    }
                    Button(checked ? "Пройти ещё раз" : "Проверить ответ") {
                        if checked { selected = nil; checked = false } else if selected != nil { checked = true }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selected == nil && !checked)
                    .padding(.top, 4)
                }
                .formulaCard()

                StudyWebLinkRow(link: FIPIStudyLinks.egeBank)
                StudyWebLinkRow(link: FIPIStudyLinks.egeDemos)
                Text("Мини-тест и пример созданы для тренировки и не являются официальным заданием КИМ. Для актуальных формулировок и полного банка открой материалы ФИПИ.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Задание №\(task.number)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Перевод величин в систему СИ

private struct SIUnit: Identifiable, Hashable {
    let name: String
    let symbol: String
    let toSI: Double
    let offsetToSI: Double
    init(name: String, symbol: String, toSI: Double, offsetToSI: Double = 0) {
        self.name = name
        self.symbol = symbol
        self.toSI = toSI
        self.offsetToSI = offsetToSI
    }
    var id: String { symbol }
}

private struct SIQuantity: Identifiable, Hashable {
    let name: String
    let siName: String
    let siSymbol: String
    let units: [SIUnit]
    var id: String { name }
}

struct SIConverterView: View {
    @State private var quantityIndex = 0
    @State private var unitIndex = 0
    @State private var rawValue = "1"

    private let quantities: [SIQuantity] = [
        .init(name: "Длина", siName: "метр", siSymbol: "м", units: [.init(name: "метр", symbol: "м", toSI: 1), .init(name: "километр", symbol: "км", toSI: 1000), .init(name: "сантиметр", symbol: "см", toSI: 0.01), .init(name: "миллиметр", symbol: "мм", toSI: 0.001), .init(name: "микрометр", symbol: "мкм", toSI: 0.000001)]),
        .init(name: "Масса", siName: "килограмм", siSymbol: "кг", units: [.init(name: "килограмм", symbol: "кг", toSI: 1), .init(name: "грамм", symbol: "г", toSI: 0.001), .init(name: "миллиграмм", symbol: "мг", toSI: 0.000001), .init(name: "тонна", symbol: "т", toSI: 1000)]),
        .init(name: "Время", siName: "секунда", siSymbol: "с", units: [.init(name: "секунда", symbol: "с", toSI: 1), .init(name: "минута", symbol: "мин", toSI: 60), .init(name: "час", symbol: "ч", toSI: 3600), .init(name: "миллисекунда", symbol: "мс", toSI: 0.001)]),
        .init(name: "Скорость", siName: "метр в секунду", siSymbol: "м/с", units: [.init(name: "метр в секунду", symbol: "м/с", toSI: 1), .init(name: "километр в час", symbol: "км/ч", toSI: 1.0 / 3.6)]),
        .init(name: "Площадь", siName: "квадратный метр", siSymbol: "м²", units: [.init(name: "квадратный метр", symbol: "м²", toSI: 1), .init(name: "квадратный сантиметр", symbol: "см²", toSI: 0.0001), .init(name: "гектар", symbol: "га", toSI: 10000)]),
        .init(name: "Объём", siName: "кубический метр", siSymbol: "м³", units: [.init(name: "кубический метр", symbol: "м³", toSI: 1), .init(name: "литр", symbol: "л", toSI: 0.001), .init(name: "миллилитр", symbol: "мл", toSI: 0.000001)]),
        .init(name: "Сила", siName: "ньютон", siSymbol: "Н", units: [.init(name: "ньютон", symbol: "Н", toSI: 1), .init(name: "килоньютон", symbol: "кН", toSI: 1000), .init(name: "миллиньютон", symbol: "мН", toSI: 0.001)]),
        .init(name: "Энергия", siName: "джоуль", siSymbol: "Дж", units: [.init(name: "джоуль", symbol: "Дж", toSI: 1), .init(name: "килоджоуль", symbol: "кДж", toSI: 1000), .init(name: "калория", symbol: "кал", toSI: 4.184)]),
        .init(name: "Давление", siName: "паскаль", siSymbol: "Па", units: [.init(name: "паскаль", symbol: "Па", toSI: 1), .init(name: "килопаскаль", symbol: "кПа", toSI: 1000), .init(name: "бар", symbol: "бар", toSI: 100000), .init(name: "атмосфера", symbol: "атм", toSI: 101325)]),
        .init(name: "Ускорение", siName: "метр в секунду в квадрате", siSymbol: "м/с²", units: [.init(name: "метр в секунду в квадрате", symbol: "м/с²", toSI: 1), .init(name: "сантиметр в секунду в квадрате", symbol: "см/с²", toSI: 0.01)]),
        .init(name: "Плотность", siName: "килограмм на кубический метр", siSymbol: "кг/м³", units: [.init(name: "килограмм на кубический метр", symbol: "кг/м³", toSI: 1), .init(name: "грамм на кубический сантиметр", symbol: "г/см³", toSI: 1000), .init(name: "грамм на литр", symbol: "г/л", toSI: 1)]),
        .init(name: "Частота", siName: "герц", siSymbol: "Гц", units: [.init(name: "герц", symbol: "Гц", toSI: 1), .init(name: "килогерц", symbol: "кГц", toSI: 1000), .init(name: "мегагерц", symbol: "МГц", toSI: 1_000_000), .init(name: "гигагерц", symbol: "ГГц", toSI: 1_000_000_000)]),
        .init(name: "Сила тока", siName: "ампер", siSymbol: "А", units: [.init(name: "ампер", symbol: "А", toSI: 1), .init(name: "миллиампер", symbol: "мА", toSI: 0.001), .init(name: "микроампер", symbol: "мкА", toSI: 0.000001)]),
        .init(name: "Электрический заряд", siName: "кулон", siSymbol: "Кл", units: [.init(name: "кулон", symbol: "Кл", toSI: 1), .init(name: "милликулон", symbol: "мКл", toSI: 0.001), .init(name: "микрокулон", symbol: "мкКл", toSI: 0.000001), .init(name: "нанокулон", symbol: "нКл", toSI: 0.000000001)]),
        .init(name: "Напряжение", siName: "вольт", siSymbol: "В", units: [.init(name: "вольт", symbol: "В", toSI: 1), .init(name: "милливольт", symbol: "мВ", toSI: 0.001), .init(name: "киловольт", symbol: "кВ", toSI: 1000)]),
        .init(name: "Сопротивление", siName: "ом", siSymbol: "Ом", units: [.init(name: "ом", symbol: "Ом", toSI: 1), .init(name: "килоом", symbol: "кОм", toSI: 1000), .init(name: "мегаом", symbol: "МОм", toSI: 1_000_000)]),
        .init(name: "Мощность", siName: "ватт", siSymbol: "Вт", units: [.init(name: "ватт", symbol: "Вт", toSI: 1), .init(name: "киловатт", symbol: "кВт", toSI: 1000), .init(name: "мегаватт", symbol: "МВт", toSI: 1_000_000)]),
        .init(name: "Количество вещества", siName: "моль", siSymbol: "моль", units: [.init(name: "моль", symbol: "моль", toSI: 1), .init(name: "миллимоль", symbol: "ммоль", toSI: 0.001)]),
        .init(name: "Температура", siName: "кельвин", siSymbol: "К", units: [.init(name: "кельвин", symbol: "К", toSI: 1), .init(name: "градус Цельсия", symbol: "°C", toSI: 1, offsetToSI: 273.15), .init(name: "градус Фаренгейта", symbol: "°F", toSI: 5.0 / 9.0, offsetToSI: 255.3722222222)])
    ]

    private var quantity: SIQuantity { quantities[quantityIndex] }
    private var unit: SIUnit { quantity.units[min(unitIndex, quantity.units.count - 1)] }
    private var value: Double? { Double(rawValue.replacingOccurrences(of: ",", with: ".")) }
    private var siValue: Double? { value.map { $0 * unit.toSI + unit.offsetToSI } }
    private var formattedSI: String {
        guard let siValue, siValue.isFinite else { return "—" }
        return siValue.formatted(.number.locale(Locale(identifier: "ru_RU")).precision(.significantDigits(1...8)))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Физическая величина").font(.headline)
                    Picker("Величина", selection: $quantityIndex) {
                        ForEach(Array(quantities.enumerated()), id: \.offset) { i, q in Text(q.name).tag(i) }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: quantityIndex) { _, _ in unitIndex = 0 }
                    Text("Исходное значение").font(.headline)
                    TextField("Например, 2,5", text: $rawValue)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    Picker("Единица", selection: $unitIndex) {
                        ForEach(Array(quantity.units.enumerated()), id: \.offset) { i, item in
                            Text("\(item.name) (\(item.symbol))").tag(i)
                        }
                    }
                    .pickerStyle(.menu)
                }
                .formulaCard()

                VStack(alignment: .leading, spacing: 8) {
                    Label("Результат в СИ", systemImage: "arrow.left.arrow.right").font(.headline)
                    Text("\(formattedSI) \(quantity.siSymbol)")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.tint)
                    if let value {
                        if unit.offsetToSI == 0 {
                            Text("\(value.formatted(.number.locale(Locale(identifier: "ru_RU")))) \(unit.symbol) → \(formattedSI) \(quantity.siSymbol)")
                                .font(.footnote).foregroundStyle(.secondary)
                        } else {
                            Text("\(value.formatted(.number.locale(Locale(identifier: "ru_RU")))) \(unit.symbol) × \(unit.toSI.formatted(.number.locale(Locale(identifier: "ru_RU")))) + \(unit.offsetToSI.formatted(.number.locale(Locale(identifier: "ru_RU")))) = \(formattedSI) \(quantity.siSymbol)")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    } else {
                        Text("Введи корректное число, чтобы выполнить перевод.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .formulaCard()

                Text("Перевод выполняется в основные единицы СИ. Для температуры учитывается сдвиг шкалы; для сложных составных единиц используй формулы из справочника.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(BackgroundView())
        .navigationTitle("Калькулятор СИ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

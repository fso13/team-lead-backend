import Foundation

struct MeetingTemplate: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let category: String
    let durationMinutes: Int
    let cadence: String
    let purpose: String
    let agenda: [String]
    let result: String

    var initialNotes: String {
        var lines: [String] = []
        lines.append("Цель: \(purpose)")
        lines.append("")
        lines.append("Повестка:")
        for item in agenda {
            lines.append("- \(item)")
        }
        lines.append("")
        lines.append("Решения:")
        lines.append("")
        lines.append("Следующие шаги:")
        return lines.joined(separator: "\n")
    }

    var referenceText: String {
        var lines: [String] = []
        lines.append(title)
        lines.append("")
        lines.append("Когда: \(cadence)")
        lines.append("Длительность: \(durationMinutes) минут")
        lines.append("Цель: \(purpose)")
        lines.append("")
        lines.append("Повестка:")
        for item in agenda {
            lines.append("• \(item)")
        }
        lines.append("")
        lines.append("Результат: \(result)")
        return lines.joined(separator: "\n")
    }
}

extension MeetingTemplate {
    static let all: [MeetingTemplate] = [
        MeetingTemplate(
            id: "oneOnOne",
            title: "1-on-1",
            icon: "bubble.left.and.bubble.right",
            category: "Люди",
            durationMinutes: 45,
            cadence: "Раз в 1–2 недели",
            purpose: "Разговор о человеке: рост, загрузка, блокеры, обратная связь и договорённости.",
            agenda: [
                "Check-in: как дела и что изменилось",
                "Прогресс: что получилось и что мешает",
                "Блокеры и поддержка",
                "Обратная связь",
                "Рост и развитие",
                "Договорённости и следующий шаг"
            ],
            result: "Договорённости, темы роста и следующий шаг"
        ),
        MeetingTemplate(
            id: "daily",
            title: "Daily",
            icon: "sunrise",
            category: "Команда",
            durationMinutes: 15,
            cadence: "Ежедневно",
            purpose: "Синхронизировать план дня и быстро вынести блокеры.",
            agenda: [
                "Цель спринта или недели",
                "Что сдвинулось",
                "Блокеры и что уже пробовали",
                "Что нужно от других"
            ],
            result: "Обновлённый план дня и блокеры с владельцами"
        ),
        MeetingTemplate(
            id: "weeklySync",
            title: "Недельный синк",
            icon: "calendar",
            category: "Команда",
            durationMinutes: 45,
            cadence: "Раз в неделю",
            purpose: "Посмотреть вперёд: фокус недели, риски, зависимости и ёмкость.",
            agenda: [
                "Фокус недели",
                "Риски и зависимости",
                "Ёмкость с учётом дежурств",
                "Решения и владельцы"
            ],
            result: "Фокус недели, риски и принятые решения"
        ),
        MeetingTemplate(
            id: "planning",
            title: "Planning",
            icon: "list.bullet.clipboard",
            category: "Планирование",
            durationMinutes: 90,
            cadence: "Раз в 1–2 недели",
            purpose: "Собрать следующий срез работы и честно посчитать ёмкость.",
            agenda: [
                "Цель среза",
                "Ёмкость и доступность людей",
                "DoR и зависимости",
                "Риски и что не берём",
                "Задачи с владельцами"
            ],
            result: "Цель среза, отобранные задачи и явные не-цели"
        ),
        MeetingTemplate(
            id: "grooming",
            title: "Grooming",
            icon: "square.and.pencil",
            category: "Планирование",
            durationMinutes: 60,
            cadence: "Раз в неделю",
            purpose: "Уточнить задачи, вопросы к требованиям и критерии приёмки.",
            agenda: [
                "Задачи из бэклога",
                "Вопросы к требованиям и API-контрактам",
                "Оценка и декомпозиция",
                "Критерии приёмки",
                "Зависимости"
            ],
            result: "Задачи с вопросами, оценкой и критериями приёмки"
        ),
        MeetingTemplate(
            id: "demo",
            title: "Demo / Review",
            icon: "play.rectangle",
            category: "Команда",
            durationMinutes: 45,
            cadence: "Раз в 1–2 недели или перед релизом",
            purpose: "Показать результат и получить обратную связь до релиза.",
            agenda: [
                "Что показываем и для кого",
                "Сценарий демонстрации",
                "Обратная связь",
                "Что меняем по итогам"
            ],
            result: "Обратная связь, приёмка и следующие шаги"
        ),
        MeetingTemplate(
            id: "retro",
            title: "Ретро",
            icon: "arrow.triangle.2.circlepath",
            category: "Качество",
            durationMinutes: 60,
            cadence: "Раз в 1–2 недели",
            purpose: "Найти одно-два улучшения процесса, которые реально проверить.",
            agenda: [
                "Факты и метрики",
                "Что работало",
                "Что мешало",
                "Один-два эксперимента с владельцем и сроком"
            ],
            result: "1–2 действия с владельцем и сроком"
        ),
        MeetingTemplate(
            id: "postmortem",
            title: "Postmortem",
            icon: "exclamationmark.triangle",
            category: "Качество",
            durationMinutes: 60,
            cadence: "После инцидента, в течение 2–5 рабочих дней",
            purpose: "Разобрать инцидент без поиска виноватых и закрыть причины.",
            agenda: [
                "Таймлайн инцидента",
                "Влияние на пользователей",
                "Что сработало",
                "Contributing factors",
                "Действия с владельцами и сроками"
            ],
            result: "Таймлайн, выводы и действия с владельцами"
        ),
        MeetingTemplate(
            id: "oncallHandover",
            title: "Передача дежурства",
            icon: "phone.arrow.up.right",
            category: "Качество",
            durationMinutes: 15,
            cadence: "При каждой смене дежурства",
            purpose: "Передать контекст без потери активных рисков.",
            agenda: [
                "Активные инциденты",
                "Риски и шумные алерты",
                "Что изменилось в системе",
                "Кому звонить при эскалации"
            ],
            result: "Контекст смены и активные риски"
        ),
        MeetingTemplate(
            id: "architectureReview",
            title: "Архитектурное ревью",
            icon: "building.columns",
            category: "Архитектура",
            durationMinutes: 60,
            cadence: "Перед существенным изменением",
            purpose: "Проверить решение, его альтернативы и последствия.",
            agenda: [
                "Контекст и ограничения",
                "Варианты и trade-offs",
                "Риски и влияние на другие сервисы",
                "Решение, владелец и запись в ADR"
            ],
            result: "Решение, риски, владельцы и ADR"
        ),
        MeetingTemplate(
            id: "stakeholderSync",
            title: "Синк со стейкхолдерами",
            icon: "person.2",
            category: "Стейкхолдеры",
            durationMinutes: 30,
            cadence: "Раз в неделю или по договорённости",
            purpose: "Сверить ожидания, статус, риски и запросы.",
            agenda: [
                "Статус в одном абзаце",
                "Риски и зависимости",
                "Запросы и решения",
                "Что меняется в планах"
            ],
            result: "Решения, запросы и владельцы"
        ),
        MeetingTemplate(
            id: "escalation",
            title: "Эскалация",
            icon: "exclamationmark.bubble",
            category: "Стейкхолдеры",
            durationMinutes: 30,
            cadence: "По ситуации",
            purpose: "Быстро вывести проблему на того, кто может её решить.",
            agenda: [
                "Факты и влияние",
                "Что уже пробовали",
                "Варианты и рекомендация",
                "Решение, владелец и срок"
            ],
            result: "Решение, владелец и срок"
        ),
        MeetingTemplate(
            id: "hiringDebrief",
            title: "Hiring debrief",
            icon: "person.badge.plus",
            category: "Найм",
            durationMinutes: 45,
            cadence: "После собеседования",
            purpose: "Сравнить независимые оценки и принять решение.",
            agenda: [
                "Независимые оценки интервьюеров",
                "Evidence по критериям",
                "Сомнения и красные флаги",
                "Решение и следующие шаги"
            ],
            result: "Решение по кандидату и следующие шаги"
        ),
        MeetingTemplate(
            id: "calibration",
            title: "Калибровка",
            icon: "scale.3d",
            category: "Люди",
            durationMinutes: 90,
            cadence: "Перед review-циклом или по графику",
            purpose: "Выровнять оценки по критериям и договориться о процедуре.",
            agenda: [
                "Критерии и шкала",
                "Факты и примеры",
                "Расхождения в оценках",
                "Итоговое решение по процедуре"
            ],
            result: "Выровненные оценки и решения"
        )
    ]

    static let defaultTemplate = all.first { $0.id == "weeklySync" } ?? all[0]

    static let teamTemplates: [MeetingTemplate] = all.filter { $0.id != "oneOnOne" }

    static func template(id: String) -> MeetingTemplate? {
        all.first { $0.id == id }
    }

    static let categories: [String] = {
        var result: [String] = []
        for template in all where !result.contains(template.category) {
            result.append(template.category)
        }
        return result
    }()
}

struct NoteTemplate: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let folder: String
}

extension NoteTemplate {
    static let all: [NoteTemplate] = [
        NoteTemplate(
            id: "one-on-one",
            title: "Заметка 1-on-1",
            body: """
            Дата:
            Человек:

            Что изменилось с прошлой встречи:

            Прогресс и сильные стороны:

            Блокеры:

            Обратная связь:

            Рост и развитие:

            Договорённости:

            Следующий шаг:
            """,
            folder: "1-on-1"
        ),
        NoteTemplate(
            id: "decision",
            title: "Decision log",
            body: """
            Решение:
            Дата:
            Владелец:

            Контекст:

            Рассмотренные варианты:
            - вариант 1 — плюсы — минусы — стоимость
            - вариант 2 — плюсы — минусы — стоимость

            Принятое решение:

            Последствия и риски:

            Когда пересматриваем:
            """,
            folder: "Решения"
        ),
        NoteTemplate(
            id: "meeting",
            title: "Итоги встречи",
            body: """
            Встреча:
            Дата:
            Участники:

            Цель:

            Что обсудили:

            Решения:

            Действия:
            - [ ] <действие> — <владелец> — <срок>

            Следующая встреча:
            """,
            folder: "Встречи"
        ),
        NoteTemplate(
            id: "follow-up",
            title: "Follow-up",
            body: """
            Тема:
            С кем:
            Дата:

            Что произошло:

            Что нужно сделать:
            - [ ] <шаг> — <срок>

            Кому сообщить:

            Как пойму, что готово:
            """,
            folder: "Follow-up"
        )
    ]
}

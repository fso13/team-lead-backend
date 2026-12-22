import Foundation

extension MetricDefinition {
    static let builtIns: [MetricDefinition] = [
        MetricDefinition(
            id: "deployment_frequency",
            name: "Deployment frequency",
            unit: "релизов/нед",
            category: .delivery,
            summary: "Как часто изменения попадают в продакшен.",
            howToMeasure: "Успешные деплои в продакшен за период по журналу CI/CD и релизным тегам. Показывайте частоту и абсолютное число релизов.",
            target: "Стабильный поток; без универсальной нормы",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "lead_time_changes",
            name: "Lead time for changes",
            unit: "дня",
            category: .delivery,
            summary: "Сколько времени проходит от коммита до продакшена.",
            howToMeasure: "Медиана времени от самого раннего коммита релиза до успешного деплоя. Это метрика «коммит → прод», а не потоковый lead time запроса.",
            target: "Тренд вниз; смотрите вместе с change failure rate",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "change_failure_rate",
            name: "Change failure rate",
            unit: "%",
            category: .delivery,
            summary: "Доля релизов, после которых понадобился хотфикс или откат.",
            howToMeasure: "Число провалившихся исходных релизов делим на общее число релизов за период. Хотфикс и откат — разные метки; один исходный релиз считается один раз.",
            target: "Тренд вниз; без универсального порога",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "time_to_restore",
            name: "Time to restore",
            unit: "мин",
            category: .quality,
            summary: "Сколько времени занимает восстановление сервиса после инцидента.",
            howToMeasure: "Время от начала деградации (или обнаружения, если начало неизвестно) до восстановления. Коммуникация в метрику не входит. MTTR — среднее по инцидентам.",
            target: "Тренд вниз; смотрите распределение",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "flow_lead_time",
            name: "Lead time (поток)",
            unit: "дня",
            category: .flow,
            summary: "Сколько пользователь ждёт от обращения до результата.",
            howToMeasure: "Время от создания запроса до результата у пользователя. Включает ожидание до старта и не заменяет lead time for changes.",
            target: "Тренд вниз; смотрите причины ожидания",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "cycle_time",
            name: "Cycle time",
            unit: "дня",
            category: .flow,
            summary: "Сколько задача находится в работе с момента старта.",
            howToMeasure: "Медиана времени от перехода в «В работе» до готовности. Границы статусов должны быть зафиксированы.",
            target: "Тренд вниз; смотрите хвост распределения",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "wip",
            name: "WIP",
            unit: "задач",
            category: .flow,
            summary: "Сколько задач находится в работе одновременно.",
            howToMeasure: "Снимок числа задач в активных статусах на конец периода или среднее по снимкам. Сравнивайте с ёмкостью и размером задач.",
            target: "Ограничение WIP; без универсального числа",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "throughput",
            name: "Throughput",
            unit: "задач/нед",
            category: .flow,
            summary: "Сколько задач команда завершает за период.",
            howToMeasure: "Число задач, перешедших в готовое состояние за период. Полезен вместе с размером задач; не используйте как производительность людей.",
            target: "Смотрите динамику вместе с качеством",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "predictability",
            name: "Predictability",
            unit: "%",
            category: .flow,
            summary: "Доля задач или целей, завершённых в обещанный период.",
            howToMeasure: "Число завершённых в срок задач или целей делим на число обещанных. Зависит от честности прогноза.",
            target: "Тренд вверх; смотрите несколько периодов",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "slo_availability",
            name: "SLO доступности API",
            unit: "%",
            category: .quality,
            summary: "Доля успешных запросов на критичном маршруте.",
            howToMeasure: "Доля запросов с ответом 2xx/3xx от всех запросов на маршрут. 4xx, 5xx и таймауты — плохие события; синтетические пробы учитывайте отдельным SLI или recording rule.",
            target: "Например, 99,9% за 30 дней",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "slo_latency",
            name: "SLO latency p95",
            unit: "мс",
            category: .quality,
            summary: "Задержка критичного маршрута на 95-м перцентиле.",
            howToMeasure: "95% запросов должны укладываться в порог, например 300 мс. Считайте по гистограмме на шлюзе или в приложении.",
            target: "Например, 95% запросов быстрее 300 мс",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "slo_error_budget",
            name: "Остаток error budget",
            unit: "%",
            category: .quality,
            summary: "Какая часть бюджета ошибок SLO ещё доступна за окно.",
            howToMeasure: "100% минус доля израсходованного бюджета. Бюджет — это 100% минус цель SLO: при 99,9% за 30 дней он равен 0,1% запросов. Держите политику на 70% и исчерпание бюджета.",
            target: "Не исчерпать без явного решения",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "team_health",
            name: "Team health",
            unit: "балл",
            category: .team,
            summary: "Накопленное состояние процессов, коммуникации, нагрузки и доверия.",
            howToMeasure: "Короткий анонимный опрос раз в квартал с одинаковыми вопросами и шкалой. Смотрите тренд и комментарии, не используйте для оценки отдельных людей.",
            target: "Тренд; без рейтинга между командами",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "enps",
            name: "eNPS",
            unit: "пункты",
            category: .team,
            summary: "Индекс лояльности по вопросу о рекомендации компании.",
            howToMeasure: "Доля промоутеров (9–10) минус доля критиков (0–6) по шкале 0–10. Вопрос — о компании как месте работы, а не о команде.",
            target: "Тренд; малые выборки шумные",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "oncall_nights",
            name: "Ночные вызовы",
            unit: "вызовов/мес",
            category: .team,
            summary: "Сколько ночных страниц пришлось на ротацию.",
            howToMeasure: "Число ночных страниц и часов on-call на ротацию. Сравнивайте ротации, а не людей; чистите шумные алерты.",
            target: "Снижать; без универсальной нормы",
            isBuiltIn: true
        ),
        MetricDefinition(
            id: "bus_factor",
            name: "Bus factor",
            unit: "чел.",
            category: .team,
            summary: "Сколько людей могут поддержать и восстановить критичный сервис.",
            howToMeasure: "Число людей, которые уверенно поддерживают каждый критичный сервис. Один владелец — планируйте ротацию и парное знакомство.",
            target: "Не меньше 2 на критичный сервис",
            isBuiltIn: true
        )
    ]
}

enum SampleData {
    static func make() -> AppData {
        let now = Date()
        let anna = TeamMember(
            name: "Анна Орлова",
            role: "Senior Backend",
            level: "Senior",
            email: "anna@example.com",
            joinedAt: date(days: -760, from: now),
            notes: "Сильная в миграциях и идемпотентности. Интересуется архитектурой и менторством."
        )
        let ivan = TeamMember(
            name: "Иван Петров",
            role: "Backend-разработчик",
            level: "Middle",
            email: "ivan@example.com",
            joinedAt: date(days: -410, from: now),
            notes: "Хорошо работает с очередями. Нужно разгрузить дежурства и дать больше контекста по инцидентам."
        )
        let maria = TeamMember(
            name: "Мария Соколова",
            role: "Backend-разработчик",
            level: "Middle",
            email: "maria@example.com",
            joinedAt: date(days: -310, from: now),
            notes: "Сильная в API-контрактах и тестировании. Хочет развиваться в сторону техлида."
        )
        let petya = TeamMember(
            name: "Пётр Волков",
            role: "Junior Backend",
            level: "Junior",
            email: "petya@example.com",
            joinedAt: date(days: -24, from: now),
            notes: "Новичок в команде. Идёт по плану 30/60/90, нужен buddy."
        )

        let planningID = UUID()
        let retroID = UUID()
        let archID = UUID()
        let stakeholderID = UUID()

        let meetings: [Meeting] = [
            Meeting(
                id: planningID,
                title: "Planning спринта 24",
                templateID: "planning",
                date: date(days: -2, hour: 10, from: now),
                durationMinutes: 90,
                attendeeIDs: [anna.id, ivan.id, maria.id],
                externalAttendees: "Продукт: Ольга Смирнова",
                notes: "Цель среза — возвраты и борьба с шумными алертами. Ёмкость 21 человеко-день с учётом отпуска Анны и дежурств. Миграцию платежей переносим на следующий срез: не готов контракт с банком.",
                decisions: "В срез входят возвраты, проверка контракта и чистка алертов. Миграция платежей — следующий срез.",
                status: .done,
                createdAt: date(days: -4, from: now),
                updatedAt: date(days: -2, from: now)
            ),
            Meeting(
                id: retroID,
                title: "Ретро #12",
                templateID: "retro",
                date: date(days: -6, hour: 15, from: now),
                durationMinutes: 60,
                attendeeIDs: [anna.id, ivan.id, maria.id, petya.id],
                externalAttendees: "",
                notes: "Что работало: быстрые ревью, ранние вопросы к контрактам. Что мешало: много шумных алертов, очередь PR в конце недели, неясный статус миграции.",
                decisions: "Один эксперимент на две недели: WIP не выше 6 и ежедневный обзор очереди ревью.",
                status: .done,
                createdAt: date(days: -8, from: now),
                updatedAt: date(days: -6, from: now)
            ),
            Meeting(
                id: archID,
                title: "Архитектурное ревью: возвраты",
                templateID: "architectureReview",
                date: date(days: 3, hour: 14, from: now),
                durationMinutes: 60,
                attendeeIDs: [anna.id, ivan.id],
                externalAttendees: "DBA: Сергей Кузнецов",
                notes: MeetingTemplate.template(id: "architectureReview")?.initialNotes ?? "",
                decisions: "",
                status: .planned,
                createdAt: date(days: -1, from: now),
                updatedAt: date(days: -1, from: now)
            ),
            Meeting(
                id: stakeholderID,
                title: "Синк со стейкхолдерами",
                templateID: "stakeholderSync",
                date: date(days: 5, hour: 12, from: now),
                durationMinutes: 30,
                attendeeIDs: [anna.id],
                externalAttendees: "Продукт, поддержка",
                notes: MeetingTemplate.template(id: "stakeholderSync")?.initialNotes ?? "",
                decisions: "",
                status: .planned,
                createdAt: date(days: -1, from: now),
                updatedAt: date(days: -1, from: now)
            )
        ]

        let oneOnOnes: [OneOnOne] = [
            OneOnOne(
                memberID: anna.id,
                date: date(days: -5, hour: 11, from: now),
                durationMinutes: 45,
                mood: 4,
                checkIn: "Вернулась из отпуска, включилась в возвраты. Настроение рабочее.",
                progress: "Закрыла задачу с идемпотентностью возвратов и помогла Ивану с очередью.",
                blockers: "Ждёт доступ к staging для проверки контракта с банком.",
                feedback: "Хорошо, что заранее подняла вопрос о контракте; стоит раньше звать DBA в обсуждение миграции.",
                growth: "Хочет попробовать роль tech lead на одном из сервисов и вести архитектурное ревью.",
                agreements: "Анна готовит план ревью возвратов; тимлид помогает с доступом к staging.",
                nextSteps: "Согласовать доступ и назначить Анну ведущей архитектурного ревью.",
                followUpDate: date(days: 9, hour: 11, from: now),
                updatedAt: date(days: -5, from: now)
            ),
            OneOnOne(
                memberID: ivan.id,
                date: date(days: -12, hour: 11, from: now),
                durationMinutes: 45,
                mood: 3,
                checkIn: "Много дежурств, накопилась усталость.",
                progress: "Разобрал два инцидента и починил ретраи в очереди.",
                blockers: "Ночные алерты мешают восстановлению; часть из них шумная.",
                feedback: "Ценно, что Иван доводит инциденты до постмортема; нужно бережнее относиться к нагрузке.",
                growth: "Интересует надёжность и observability.",
                agreements: "Сократить ночные дежурства и подготовить список шумных алертов.",
                nextSteps: "Иван приносит список алертов; тимлид пересматривает ротацию.",
                followUpDate: date(days: -2, hour: 11, from: now),
                updatedAt: date(days: -12, from: now)
            ),
            OneOnOne(
                memberID: maria.id,
                date: date(days: -20, hour: 11, from: now),
                durationMinutes: 45,
                mood: 4,
                checkIn: "Втянулась в проект, нравится работа с контрактами.",
                progress: "Добавила контрактные тесты и упростила приёмку API.",
                blockers: "Не хватает времени на глубокую работу из-за большого количества мелких задач.",
                feedback: "Сильная сторона — внимание к контрактам; стоит чаще показывать результат команде.",
                growth: "Хочет развиваться в сторону tech lead: больше дизайна и менторства.",
                agreements: "Мария берёт на себя менторство Пети по API-контрактам.",
                nextSteps: "Назначить Марию владельцем контракта возвратов и обсудить план роста.",
                followUpDate: date(days: 4, hour: 11, from: now),
                updatedAt: date(days: -20, from: now)
            ),
            OneOnOne(
                memberID: petya.id,
                date: date(days: -3, hour: 11, from: now),
                durationMinutes: 45,
                mood: 4,
                checkIn: "Первая неделя прошла спокойно, команда помогает.",
                progress: "Настроил окружение и закрыл первую небольшую задачу.",
                blockers: "Пока не хватает понимания, к кому идти с вопросами по инфраструктуре.",
                feedback: "Хорошо задаёт вопросы и быстро разбирается; стоит чаще фиксировать, что уже понял.",
                growth: "Хочет разобраться в тестировании и миграциях.",
                agreements: "Мария — buddy на первый месяц; тимлид проводит check-in раз в неделю.",
                nextSteps: "План 30/60/90 обновить к следующей встрече.",
                followUpDate: date(days: 11, hour: 11, from: now),
                updatedAt: date(days: -3, from: now)
            )
        ]

        let actions: [ActionItem] = [
            ActionItem(
                title: "Добавить проверку контракта в пайплайн",
                detail: "Проверка должна запускаться до включения флага возвратов и блокировать релиз при расхождении.",
                owner: "Анна Орлова",
                dueDate: date(days: 4, from: now),
                priority: .high,
                meetingID: planningID
            ),
            ActionItem(
                title: "Почистить шумные алерты",
                detail: "Собрать список алертов, которые не требуют действия, и отключить или переформулировать их.",
                owner: "Иван Петров",
                dueDate: date(days: -1, from: now),
                priority: .high,
                meetingID: retroID
            ),
            ActionItem(
                title: "Обновить план онбординга Пети",
                detail: "Добавить цели на 60 и 90 дней, выбрать задачи и критерии готовности.",
                owner: "Мария Соколова",
                dueDate: date(days: 7, from: now),
                priority: .medium
            ),
            ActionItem(
                title: "Подготовить вопросы к калибровке",
                detail: "Собрать факты и примеры по каждому разработчику, не подменяя оценку ощущениями.",
                owner: "Тимлид",
                dueDate: date(days: 10, from: now),
                priority: .high
            ),
            ActionItem(
                title: "Согласовать окно миграции с DBA",
                detail: "Уточнить окно, на которое можно остановить запись, и план отката.",
                owner: "Тимлид",
                dueDate: date(days: -3, from: now),
                priority: .medium,
                isDone: true,
                completedAt: date(days: -2, from: now)
            )
        ]

        let note1 = Note(
            title: "Принципы code review",
            body: """
            Ревью — часть потока, а не финальная проверка одним героем.

            Что важно:
            - Сборка, линтеры и тесты зелёные до запроса ревью.
            - Один PR — один логический срез, который можно проверить за 20–30 минут.
            - Первый содержательный ответ — в течение рабочего дня.
            - Блокирующие замечания отделяем от вопросов и nit.

            Что проверяем:
            - Корректность и тесты.
            - API и обратную совместимость.
            - Миграции и откат.
            - Наблюдаемость и безопасность.
            """,
            folder: "Регламенты",
            tags: ["ревью", "качество"],
            isPinned: true,
            createdAt: date(days: -18, from: now),
            updatedAt: date(days: -2, from: now)
        )
        let note2 = Note(
            title: "Вопросы для 1-on-1",
            body: """
            Что изменилось с прошлой встречи?
            Что сейчас даётся легче всего?
            Что мешает и где нужна поддержка?
            Какой результат ты считаешь своим главным за последние две недели?
            Что хотел бы попробовать в следующем месяце?
            Что в команде стоит изменить?
            """,
            folder: "1-on-1",
            tags: ["люди", "вопросы"],
            createdAt: date(days: -50, from: now),
            updatedAt: date(days: -10, from: now)
        )
        let note3 = Note(
            title: "План онбординга Пети",
            body: """
            30 дней: окружение, архитектура, первые безопасные задачи, buddy.
            60 дней: самостоятельные задачи, участие в ревью, понимание контрактов.
            90 дней: владение частью сервиса и дежурствами, обратная связь по плану.

            Проверки: 1-on-1 на 1, 2 и 4 неделе; встреча по плану 30/60/90.
            """,
            folder: "Онбординг",
            tags: ["новичок", "план"],
            createdAt: date(days: -22, from: now),
            updatedAt: date(days: -3, from: now)
        )
        let note4 = Note(
            title: "Идеи для ретро",
            body: """
            - Start / Stop / Continue
            - 4Ls: liked, learned, lacked, longed for
            - Один эксперимент на две недели

            Правило: не больше двух договорённостей за встречу, у каждой есть владелец и срок.
            """,
            folder: "Идеи",
            tags: ["ретро"],
            createdAt: date(days: -30, from: now),
            updatedAt: date(days: -12, from: now)
        )

        return AppData(
            schemaVersion: 1,
            teamName: "Платежи",
            members: [anna, ivan, maria, petya],
            oneOnOnes: oneOnOnes,
            meetings: meetings,
            actions: actions,
            metricDefinitions: MetricDefinition.builtIns,
            metricEntries: demoMetricEntries(now: now),
            notes: [note1, note2, note3, note4]
        )
    }

    static func empty(teamName: String = "Моя команда") -> AppData {
        AppData(
            schemaVersion: 1,
            teamName: teamName,
            members: [],
            oneOnOnes: [],
            meetings: [],
            actions: [],
            metricDefinitions: MetricDefinition.builtIns,
            metricEntries: [],
            notes: []
        )
    }

    private static func demoMetricEntries(now: Date) -> [MetricEntry] {
        let calendar = Calendar.current
        let weeks: [(String, [Double])] = [
            ("deployment_frequency", [2.8, 3.0, 3.2, 3.1, 3.4, 3.8, 4.0, 4.1]),
            ("lead_time_changes", [4.8, 4.6, 4.9, 4.3, 4.0, 3.8, 3.5, 3.4]),
            ("change_failure_rate", [18, 17, 16, 15, 14, 13, 12, 11]),
            ("time_to_restore", [52, 50, 48, 47, 45, 42, 40, 38]),
            ("flow_lead_time", [12.0, 11.5, 11.0, 10.8, 10.5, 10.0, 9.7, 9.4]),
            ("cycle_time", [4.2, 4.0, 3.9, 4.1, 3.8, 3.7, 3.6, 3.4]),
            ("wip", [11, 10, 12, 13, 12, 11, 9, 8]),
            ("throughput", [16, 17, 18, 17, 19, 20, 21, 22]),
            ("predictability", [70, 72, 74, 76, 78, 80, 82, 84]),
            ("slo_availability", [99.82, 99.84, 99.86, 99.88, 99.87, 99.90, 99.91, 99.92]),
            ("slo_latency", [330, 325, 320, 318, 310, 305, 300, 295]),
            ("slo_error_budget", [72, 70, 68, 66, 69, 65, 63, 62]),
            ("team_health", [7.1, 7.2, 7.4, 7.3, 7.5, 7.6, 7.8, 7.9]),
            ("enps", [20, 20, 25, 25, 30, 30, 35, 35]),
            ("oncall_nights", [8, 7, 8, 6, 5, 5, 4, 4]),
            ("bus_factor", [1, 1, 2, 2, 2, 3, 3, 3])
        ]

        var entries: [MetricEntry] = []
        for (metricID, values) in weeks {
            for (index, value) in values.enumerated() {
                let weeksAgo = values.count - 1 - index
                let entryDate = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: now) ?? now
                entries.append(MetricEntry(metricID: metricID, date: entryDate, value: value))
            }
        }
        return entries
    }

    private static func date(days: Int, hour: Int = 10, from now: Date) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: days, to: now) ?? now
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }
}

```mermaid
erDiagram
    MEMBERS {
        INT id PK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email
        VARCHAR phone
        DATE join_date
    }
    LOCKERS {
        INT id PK
        INT locker_number
        VARCHAR status
        INT member_id FK
    }
    TRAINERS {
        INT id PK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR specialization
    }
    CLASSES {
        INT id PK
        VARCHAR title
        INT trainer_id FK
        TIMESTAMP start_time
    }
    CLASS_REGISTRATIONS {
        INT id PK
        INT member_id FK
        INT class_id FK
        TIMESTAMP registration_time
        VARCHAR status
    }

    MEMBERS ||--o| LOCKERS : "has (1:1)"
    TRAINERS ||--o{ CLASSES : "teaches (1:M)"
    MEMBERS ||--o{ CLASS_REGISTRATIONS : "registers (M:M)"
    CLASSES ||--o{ CLASS_REGISTRATIONS : "includes (M:M)"
```

опис таблиць для Спортивного клуба: 
1) members - опис клієнтів((ім'я, прізвище, унікальний email та телефон)
2) lockers - опис шаф клієнта.
Зв'язок 1:1 з таблицею members. Один клієнт може займати лише одну шафку, і навпаки
3) trainers - таблиця тренерів з рзподілом на спеціалізації
4) classes - таблиця розкладу тренувань із часом
Зв'язок 1:Many з таблицею trainers. Один тренер може вести велику кількість занять у розкладі
5) class_registrations - таблиця де клієнт записується на заняття.
Зв'язок Many:Many між members та classes
Містить 500 000 рядків для демонстрації оптимізації бази за допомогою індексів

опис create_view.sql 
1) додаткове завдання створення view (view_club_schedule) для об'єднання розкладу з тренером.
Зручно щоб не робити join постійно просто дивится розклад для тренера 
2) Процедура update_specialization для зміни спеціалізації тренера (приймає ID тренера та його новий напрямок)
3) Тригер trg_default_status - для записів на заняття. Якщо статус не вказано або він є NULL, тригер проставляє дефолтне значення 'confirmed'

опис create_user.sql
1) fitness_admin — адміністратор
Має всі права (ALL PRIVILEGES)
2) fitness_manager — менеджер
Може переглядати, додавати та редагувати дані (SELECT, INSERT, UPDATE)
3) fitness_trainer — тренер
Має доступ лише для читання (SELECT) розкладу, записів та списків клієнтів


Результати оптимізації (Індекси та EXPLAIN ANALYZE)

*у таблицю class_registrations за допомогою бібліотеки Faker було штучно згенеровано 500 000 записів

Без індексів:
Seq Scan on class_registrations  (cost=0.00..10417.00 rows=500000 width=30) (actual time=2.147..850.799 rows=500001.00 loops=1)
  Filter: ((status)::text = 'confirmed'::text)
  Rows Removed by Filter: 1
  Buffers: shared hit=4167 dirtied=1
Planning:
  Buffers: shared hit=12
Planning Time: 3.468 ms
Execution Time: 884.642 ms

з індексом:
CREATE INDEX idx_registration_status ON class_registrations(status);

Seq Scan on class_registrations  (cost=0.00..10417.03 rows=500002 width=30) (actual time=0.017..21.070 rows=500001.00 loops=1)
  Filter: ((status)::text = 'confirmed'::text)
  Rows Removed by Filter: 1
  Buffers: shared hit=4167
Planning:
  Buffers: shared hit=7 read=1
Planning Time: 1.909 ms
Execution Time: 30.696 ms

Можна побачити що загальний час виконання запиту знизився з 884.642 мс до 30.696 мс

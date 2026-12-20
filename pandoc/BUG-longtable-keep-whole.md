# pandoc/eisvogel: таблица не режется по страницам

Status: open, не применено и не проверено (2026-12-20). Собрана теория и
материал для воспроизведения; решения ниже не тестировались.

## Задача

- Сейчас таблицы в PDF режутся по страницам, шапка повторяется через
  `\endhead`.
- Нужно: таблица целиком; если не влезает на текущую страницу —
  перенести на следующую; резать только если не влезает даже на пустую.

## Cause

- pandoc пишет pipe-таблицы как `longtable`; шаблон грузит
  `\usepackage{longtable,booktabs,array}` (`eisvogel.latex`, строка 345).
- `longtable` режется сам: набирает строки чанками (`LTchunksize`,
  по умолчанию 20 строк), меряет и вставляет разрыв страницы.
- TeX не режет боксы: `\vbox` либо влезает, либо уезжает целиком, либо
  даёт «Overfull \vbox». Семантика «разорвать только при необходимости»
  есть только у абзацев.
- Шаблон уже использует `\AtBeginEnvironment{longtable}` — для
  `table-use-row-colors` (строка 753). Значит, хук на `longtable` в этой
  сборке рабочий.
- Пакет `needspace` шаблоном не подключается.

## Reproduce

Фикстура: таблица с заданным числом строк и заполнитель сверху, чтобы
она начиналась у низа страницы.

```sh
mk() {  # mk <строк> <абзацев-заполнителя> > repro.md
  { printf -- '---\ntitle: "Repro"\ndate: 20.12.2026\n---\n\n'
    for i in $(seq 1 "$2"); do printf 'Абзац-заполнитель %s.\n\n' "$i"; done
    printf '## Таблица\n\n| Адрес | Аннотация | Потенциал |\n'
    printf '| :--- | :--- | :--- |\n'
    for i in $(seq 1 "$1"); do
      printf '| res%s.example.ru | Аннотация строки %s, достаточно длинная | Тренд %s |\n' \
        "$i" "$i" "$i"
    done
  } > repro.md
}

mk 12 6
topdf -F repro.md fontsize=10pt
pdftoppm -png -r 60 repro.pdf page   # смотреть, разрезана ли таблица
```

Что проверять:

- разрезана ли таблица между страницами;
- повторяется ли шапка (`\endhead`);
- нет ли «Overfull \vbox» в логе xelatex.

Лог: `topdf` кладёт его во временный файл; путь можно задать самому —
`_TOPDF_LOG=/tmp/repro.log topdf -F repro.md`.

## Fix options (не применены)

1. `needspace` с **измеренной** высотой — точное «перенести целиком»,
   без эвристики по числу строк:

   ```latex
   \usepackage{needspace}
   \newsavebox{\tblbox}
   \newenvironment{fitwhole}
     {\begin{lrbox}{\tblbox}\begin{minipage}{\textwidth}}
     {\end{minipage}\end{lrbox}\needspace{\ht\tblbox}\usebox\tblbox}
   ```

2. Обёртка в `minipage` — никогда не резать:

   ```yaml
   header-includes:
     - \usepackage{etoolbox}
     - \AtBeginEnvironment{longtable}{\begin{minipage}{\textwidth}}
     - \AtEndEnvironment{longtable}{\end{minipage}}
   ```

   Минус: таблица выше страницы не разрежется, а вылезет за край.

3. `\setcounter{LTchunksize}{1000}` — вся таблица одним чанком. Поведение
   то же, что у `minipage`, но без обёртки.

4. `\vsplit` — единственный примитив, который умеет резать бокс. Нужен
   для второй половины задачи: «разрезать, только если таблица выше
   страницы». Готового пакета нет, только самописное окружение.

5. Lua-фильтр по числу строк (`topdf -F f.md -- --lua-filter=keep.lua`) —
   эвристика, не рекомендуется: строки разной высоты.

6. Править сам шаблон `pandoc/.local/share/pandoc/templates/eisvogel.latex`
   в этом пакете — тогда поведение станет дефолтным для всех документов.

## Test plan

- Матрица: число строк (4 / 10 / 20 / 40) × позиция начала таблицы
  (верх страницы / середина / низ) × вариант решения (1–4).
- Критерий приёмки: таблица не разрезана, если её высота меньше
  `\textheight`; разрезана, если больше; в первом случае шапка не
  дублируется; в логе нет «Overfull \vbox».
- Проверять `pdftoppm` + лог xelatex, не на глаз по PDF-вьюеру.

## Environment

- pandoc 3.11, eisvogel (локальный форк в этом пакете), xelatex
  (TeX Live 2026), `topdf` из пакета `scripts`.

## Where it bit

`~/Documents/rgpu/e-resources-prospects`, задание 10 (2026-12-20): шесть
таблиц по 4–7 строк, каждая режется при неудачном начале страницы.

Смежное: `nvim/BUG-prettier-markdown-tables.md` — ширина колонок в тех
же таблицах.

# MmmDays

tracker project: MDAYS

## Проверки репы

- из корня репы: `npm run test`
- из корня репы: `npm run build`

## Деплой

- из корня репы: `git push origin main`

GitHub Actions (`.github/workflows/deploy.yml`) на push в main собирает
приложение и публикует сайт на GitHub Pages — живой инстанс обновляется
сам, локальных команд деплоя нет.

## Коммиты

Стиль `type: summary` (без scope); в пайплайне /did каждый коммит несёт
хвост ` (MDAYS-<номер>)`; в сообщениях — трейлер
`Co-Authored-By: Claude Code <noreply@anthropic.com>`.

## Конвенции change-имён

`add-...` (kebab-case по теме тикета).

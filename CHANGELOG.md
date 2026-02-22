## Changelog

### 2026-02-22

- Added feature **“Dataset schema + validation (часть: schema storage)”**, реализованную через агент:
  - Новый эндпоинт `POST /datasets/{dataset_name}/infer_schema`:
    - Поддержка подтягивания датасета через DVC.
    - Инференс схемы CSV (колонки и типы) с помощью `pandas`.
    - Сохранение схемы в `data/datasets/{dataset_name}.schema.json`.
  - Новый эндпоинт `GET /datasets/{dataset_name}/schema`:
    - Чтение и возврат сохранённой схемы.
  - Обновлена документация `API.md` и добавлен файл с правилами для агента `AGENTS.md`.


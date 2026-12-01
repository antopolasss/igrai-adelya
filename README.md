# Играй Аделя — «Холодная ночь»

Мобильная HTML5-игра на чистых HTML, CSS и JavaScript. Запускается в браузере и публикуется через GitHub Pages; сборка APK и Godot больше не используются.

## Запуск локально
Откройте `index.html` в браузере. Для публикации используйте GitHub Pages: Settings → Pages → Source: GitHub Actions.

## Графика уровней
Фоны сцен подключаются из:
- `images/levels/level1/`
- `images/levels/level2/`
- `images/levels/level3/`

Для каждого состояния ожидается JPG-файл: `state_0_start.jpg`, `state_1_window_fixed.jpg`, `state_2_stove_lit.jpg`, `state_3_tea_ready.jpg`. Пока изображения не добавлены, интерфейс показывает встроенный фон-запасной вариант.

## Технологии
Vanilla JavaScript, CSS, Web Audio API. Никаких внешних библиотек, рекламы или жизней.

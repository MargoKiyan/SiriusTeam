# PROSTHESIS · Кампанія

Цей зріз оновлює попередній реєстр двох еталонів. [Галерея](index.html) · [Godot Metal](campaign-trials_regression.log) · [маршрути](verify23-route_audit.log) · [перевірка бою](verify23-house_regression.log).

## Зони та об’єкти

|Локація|Конфігурація та механізми|
|---|---|
|[01-area_1_lab](01-area_1_lab.png)|Desk, Computer, Workbench, Blueprint, oak|
|[02-area_2](02-area_2.png)|Bench, Gate, Cells, LiftCoil, Sentinel|
|[03-calibration](03-calibration.png)|decks × 5, ledges × 1, overhangs × 1, return_shelves × 1, checkpoints × 3|
|[04-load_frame](04-load_frame.png)|decks × 6, overhangs × 1, return_shelves × 1, checkpoints × 3|
|[05-test_bay](05-test_bay.png)|decks × 4, ledges × 4, checkpoints × 2, drones × 2|
|[06-area_3](06-area_3.png)|RailLift, 2 anchors, 4 cells, LiftCoil, pulse plates, lamps|
|[07-lift_well](07-lift_well.png)|decks × 6, return_shelves × 2, lifts × 2, checkpoints × 2, pulses × 1|
|[08-counterweight](08-counterweight.png)|decks × 5, ledges × 2, lifts × 1, anchors × 2, checkpoints × 3, pulses × 2|
|[09-bus_bars](09-bus_bars.png)|decks × 5, ledges × 2, return_shelves × 2, anchors × 4, chargers × 1, checkpoints × 2, pulses × 1|
|[10-windbreak](10-windbreak.png)|decks × 3, return_shelves × 2, anchors × 2, checkpoints × 2|
|[11-west_truss](11-west_truss.png)|decks × 4, ledges × 2, anchors × 2, chargers × 1, checkpoints × 1|
|[12-skybridge](12-skybridge.png)|decks × 3, return_shelves × 2, lifts × 1, anchors × 3, checkpoints × 1|
|[13-gale_deck](13-gale_deck.png)|decks × 4, ledges × 3, anchors × 4, chargers × 1, checkpoints × 2|
|[14-sorting_floor](14-sorting_floor.png)|decks × 3, ledges × 2, return_shelves × 1, lifts × 1, checkpoints × 2, pulses × 2, switch_at, isolation_gate|
|[15-switchyard](15-switchyard.png)|decks × 3, ledges × 3, return_shelves × 1, lifts × 2, anchors × 2, checkpoints × 2, pulses × 1|
|[16-press_line](16-press_line.png)|decks × 4, ledges × 2, return_shelves × 1, anchors × 1, checkpoints × 2, presses × 2|
|[17-rolling_mill](17-rolling_mill.png)|decks × 4, return_shelves × 1, lifts × 1, checkpoints × 3, presses × 2|
|[18-signal_vault](18-signal_vault.png)|decks × 3, overhangs × 1, return_shelves × 2, anchors × 2, checkpoints × 1|
|[19-watch_room](19-watch_room.png)|decks × 2, ledges × 1, checkpoints × 1|
|[20-return_loop](20-return_loop.png)|decks × 5, return_shelves × 2, anchors × 2, checkpoints × 1|
|[21-crown_channel](21-crown_channel.png)|decks × 6, return_shelves × 2, anchors × 2, checkpoints × 3|
|[22-uplink](22-uplink.png)|decks × 5, return_shelves × 3, anchors × 3, chargers × 2, checkpoints × 3, pulses × 1, relay_at|
|[23-vestibule](23-vestibule.png)|Collector, Lookout|
|[24-archive](24-archive.png)|Piston runner, House guard|
|[25-study](25-study.png)|Director · 3 фази, обвал|

## Відображення

Environment16 використовує city_detail.gd та atelier.gd. Візуальні шари спираються на геометрію рівня. На вулицях використано паралакс і спрайти мостів. Вихідні набори декорацій залишено на диску. Положення інтерактивних зон, маршрутів і шкалу пошкоджень збережено.

Instruments показує портрет під час реплік асистентки, відтворює імпульси, керує оформленням HUD і графікою дронів. Залишено функціональні лінії троса, прицілювання та індикатори часу небезпеки. Для чотирьох бійців підготовлено по чотири базові пози, для Директора шість. Падіння звичайних ворогів додатково анімоване обертанням. Три вирази обличчя асистентки перемикаються під час реплік. Асистентка залишається дистанційною учасницею сюжету.

Перевірено основний маршрут у 25 кімнатах, усі хвилі охорони, фінал, Continue і відновлення. Автотест і знімки не доводять коректності кожного можливого поєднання дій. Віконна перевірка зупинилась на невідповідності розміру вікна, повноекранна виконана окремо. Ранні помилки парсингу виправлені. Під час захоплення використовувалась тестова копія з окремим профілем без MCP.
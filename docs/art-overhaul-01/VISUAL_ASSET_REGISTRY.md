# PROSTHESIS · Реєстр графіки

Початковий зріз — 140 файлів і 487 записів вузлів. [Індекс графічних викликів](live/visual-sites.tsv) · [вузли та посилання](live/scene-nodes.tsv) · [видимість під час запуску](live/runtime.tsv) · [кадри](live/index.html). Рядки виконання включають зміни тексту, повторні завантаження та об’єкти за камерою. is_visible_in_tree не доводить наявності пікселів на екрані.

## Функціональні об’єкти двох кімнат

Одиниця обліку — окремий предмет або механізм зі своїм станом. Контрольні точки та капсули обліковуються окремо. Екрани UI, статичні настили, зони підказок без власного зображення, персонаж і VFX обліковуються нижче. Файли PNG відносно assets/art/environment16.

|Сцена|Вузол|Було|Функція|Стани|Нове відображення|Свідчення|
|---|---|---|---|---|---|---|
|LabLevel|Props/Desk|laboratory/desk|нотатки|вільний, поруч, прочитано|desk + relay|[use-151](live/use-151.png)|
|LabLevel|Props/Computer|laboratory/terminal|медична карта|очікування, поруч, відповідь|devices/console + relay|[use-299](live/use-299.png)|
|LabLevel|Props/Workbench|laboratory/bench|складання|огляд, відповідь|bench + relay|[use-663](live/use-663.png)|
|LabLevel|Props/ProsthesisBlueprint|laboratory/plan|схема|огляд, відкрито|plan + relay|[use-719](live/use-719.png)|
|LabLevel|ExitDoor|architecture/oak|перехід|замкнено, відкрито, перехід|devices/oak_open|[oak-open](live/oak-open.png)|
|PrototypeWorkshop|Workbench|fitting_console + bench|монтаж протеза|поруч, монтаж, готово|bench + relay|[withdraw](live/withdraw.png)|
|PrototypeWorkshop|AccessBarrier|foozle_barrier|блокування проходу|напруга, підйом, відкрито|devices/gate|[workshop-entry](live/workshop-entry.png) [withdraw](live/withdraw.png) [open](live/open.png)|
|PrototypeWorkshop|Checkpoints/GapApproach|trials/mechanisms|повернення|очікування, активний|devices/relay|[respawn](live/respawn.png)|
|PrototypeWorkshop|Checkpoints/Relay|trials/mechanisms|повернення|очікування, активний, Continue|devices/relay|[energy-2](live/energy-2.png) [spring](live/spring.png)|
|PrototypeWorkshop|Checkpoints/TestBay|trials/mechanisms|повернення|очікування, активний|devices/relay|[workshop-drone](live/workshop-drone.png)|
|PrototypeWorkshop|Cells/Cell1|trials/mechanisms|заряд|доступний, зібраний|devices/cell|[workshop-entry](live/workshop-entry.png) [energy-1](live/energy-1.png)|
|PrototypeWorkshop|Cells/Cell2|trials/mechanisms|заряд|доступний, зібраний|devices/cell|[energy-2](live/energy-2.png)|
|PrototypeWorkshop|Cells/Cell3|trials/mechanisms|заряд|доступний, зібраний|devices/cell|[spring](live/spring.png) [energy-3](live/energy-3.png)|
|PrototypeWorkshop|LiftCoil|trials/mechanisms|підкидання|стиснута, запуск, повернення|devices/spring|[spring](live/spring.png) [workshop-gallery](live/workshop-gallery.png)|
|PrototypeWorkshop|TestDrone|trials/mechanisms|охорона, четвертий заряд|патруль, попередження, розгін, відновлення, знищення|devices/sentinel|[workshop-drone](live/workshop-drone.png) [charging](live/charging.png) [venting](live/venting.png) [strike](live/strike.png) [energy-4](live/energy-4.png)|
|PrototypeWorkshop|ExitDoor|architecture/freight|перехід|замкнено, доступно, перехід|devices/freight_open|[cargo](live/cargo.png) [freight-open](live/freight-open.png)|

За реєстром перевірено 16/16 (100%) функціональних об’єктів за шляхом у дереві, кадрами й проходженням. Це покриття об’єктів, а не всіх комбінацій станів. Тест із контактом дрона окремо ставить героя біля ворога. У звичайному проходженні перевірено удар, а також падіння в провал і повернення. Окремого екрана смерті тут немає.

## Спільні стани й оформлення

|Місце|Призначення|Початковий ресурс → поточний|Перевірка|
|---|---|---|---|
|LabLevel/TutorialUI|поточні завдання, репліки, взаємодія|StyleBoxFlat → devices/panel + Jersey|[use-719](live/use-719.png)|
|PrototypeWorkshop/RoomUI/Bottom, Flash|підказки, затемнення|HintPanel → devices/panel, службовий Flash збережено|[trip](live/trip.png)|
|UILayer/HUD/TopBar, BottomBar/Dash|енергія, локація, Dash|mechanisms → capsule, wake, panel|[dash](live/dash.png)|
|UILayer/Pause|пауза та параметри|menu_layout → локальна обшивка panel|[pause](live/pause.png) [settings](live/settings.png)|
|Player/PlayerAnimator|авторський дизайн, рух, атаки|ggmain, walk-sheet, fight-sheet, prosthesis_motion збережено|[strike](live/strike.png) [spring](live/spring.png)|
|Environment16/Instruments|ефекти|impact.gd → wake, pickup, burst|[contact](live/contact.png) [energy-4](live/energy-4.png)|
|LabLevel/BackgroundParallax|перспектива|vesper, три маски вікон|[orientation](live/orientation.png) [use-299](live/use-299.png)|
|Environment16/Masonry|стіни та підлога|masonry, 810 + 544 / 2176 клітинок|[detail-01-534](live/detail-01-534.png) [workshop-gallery](live/workshop-gallery.png)|

Камера майстерні — [zoom28](live/zoom28.png) та тест [zoom30](live/zoom30.png). За 3,0 доступна ширина й висота скорочуються на 6,67%. Залишено 2,8 та nearest. [pan-0](live/pan-0.png) [pan-1](live/pan-1.png) [pan-2](live/pan-2.png) [pan-3](live/pan-3.png) [pan-4](live/pan-4.png). Зсув дробовий, розподіл пікселів за руху може відрізнятися на піксель. Гарантії цілочисельної сітки на всіх дисплеях немає.

## Вкладені та службові вузли

Початкові ресурси прихованих шарів збережено. Шлях від кореня сцени. Службові колізії не мають власного зображення. Для інших кімнат і невикликаних станів статус відкладено, художню оцінку не присвоєно.

|Сцена|Шлях|Тип / роль|Початковий ресурс|Рішення|
|---|---|---|---|---|
|scenes/objects/moving_platform_large.tscn|/MovingPlatformLarge|Path2D| res://scenes/objects/moving_platform.gd|відкладено|
|scenes/objects/moving_platform_large.tscn|./PathFollow2D|PathFollow2D|—|відкладено|
|scenes/objects/moving_platform_large.tscn|PathFollow2D/RemoteTransform2D|RemoteTransform2D|—|відкладено|
|scenes/objects/moving_platform_large.tscn|./AnimatableBody2D|AnimatableBody2D|—|відкладено|
|scenes/objects/moving_platform_large.tscn|AnimatableBody2D/Sprite2D|Sprite2D| res://assets/sprites/platform1_large.png|відкладено|
|scenes/objects/moving_platform_large.tscn|AnimatableBody2D/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/area_exit.tscn|/AreaExit|Area2D| res://scenes/levels/area_exit.gd|відкладено|
|scenes/levels/area_exit.tscn|./Sprite2D|Sprite2D| res://assets/sprites/door.png|відкладено|
|scenes/levels/area_exit.tscn|./CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/area_template.tscn|/AreaTemplate|Node2D| res://scenes/levels/area_template.gd|відкладено|
|scenes/levels/area_template.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/area_template.tscn|./MovingPlatforms|Node2D|—|відкладено|
|scenes/levels/area_template.tscn|./AreaExit|instance|res://scenes/levels/area_exit.tscn|відкладено|
|scenes/levels/area_template.tscn|./Coins|Node2D|—|відкладено|
|scenes/levels/area_template.tscn|Coins/Coin1|instance|res://scenes/objects/collectibles/coin.tscn|відкладено|
|scenes/levels/area_template.tscn|Coins/Coin2|instance|res://scenes/objects/collectibles/coin.tscn|відкладено|
|scenes/levels/area_template.tscn|Coins/Coin3|instance|res://scenes/objects/collectibles/coin.tscn|відкладено|
|scenes/levels/area_template.tscn|Coins/Coin4|instance|res://scenes/objects/collectibles/coin.tscn|відкладено|
|scenes/levels/area_template.tscn|./Node2D|Node2D|—|відкладено|
|scenes/levels/area_template.tscn|Node2D/Ground|TileMapLayer| tile_set = SubResource("TileSet_pwacx")|відкладено|
|scenes/entities/enemies/enemy_default.tscn|/EnemyDefault|Area2D|—|відкладено|
|scenes/entities/enemies/enemy_default.tscn|./AnimationAgent|Node2D|—|відкладено|
|scenes/entities/enemies/enemy_default.tscn|AnimationAgent/AnimationPlayer|AnimationPlayer|—|відкладено|
|scenes/entities/enemies/enemy_default.tscn|AnimationAgent/Sprite2D|Sprite2D| res://assets/sprites/enemy_1.png|відкладено|
|scenes/entities/enemies/enemy_default.tscn|./Area2D|Area2D| res://scenes/entities/enemies/enemy_default.gd|відкладено|
|scenes/entities/enemies/enemy_default.tscn|Area2D/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/entities/enemies/enemy_default.tscn|./StaticBody2D|StaticBody2D|—|відкладено|
|scenes/entities/enemies/enemy_default.tscn|StaticBody2D/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/entities/player/player.tscn|/Player|CharacterBody2D| res://scenes/entities/player/player.gd|відкладено|
|scenes/entities/player/player.tscn|./Camera2D|Camera2D| res://scenes/entities/player/follow_camera.gd|відкладено|
|scenes/entities/player/player.tscn|./PlayerAnimator|Node2D| res://scenes/entities/player/player_animator.gd|відкладено|
|scenes/entities/player/player.tscn|PlayerAnimator/AnimationPlayer|AnimationPlayer|—|відкладено|
|scenes/entities/player/player.tscn|PlayerAnimator/Sprite2D|Sprite2D| texture = SubResource("Atlas_RESET_0")|відкладено|
|scenes/entities/player/player.tscn|PlayerAnimator/MotionPose|Sprite2D| res://assets/sprites/main_player/prosthesis_motion.png|відкладено|
|scenes/entities/player/player.tscn|./CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/entities/player/player.tscn|./Grapple|Node2D| res://scenes/entities/player/grapple.gd|відкладено|
|scenes/levels/campaign/lift_well.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/lift_well.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/lift_well.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|/WindbreakDressing|Node2D|—|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./Dusk|Sprite2D| res://assets/campaign/architecture/outer_sky.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./FarDistrict|Parallax2D|—|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|FarDistrict/CityAndBridges|Sprite2D| res://assets/campaign/architecture/outer_city.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./SwingBeam|Sprite2D| res://assets/campaign/architecture/wind_rig.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./LeftPier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./MooringPier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./ExitPier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./BeamMast|Line2D|—|відкладено|
|scenes/levels/campaign/windbreak_set.tscn|./BeamBrace|Line2D|—|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|/RollingMillDressing|Node2D|—|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/foundry_panels.png|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./RollingOven|Sprite2D| res://assets/campaign/architecture/foundry_oven.png|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./HotFeedHopper|Sprite2D| res://assets/campaign/architecture/sorting_chute.png|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./CoolerWinch|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./IntakeExhaust|Node2D| res://scenes/objects/trials/duct_exhaust.gd|відкладено|
|scenes/levels/campaign/rolling_mill_set.tscn|./LineExhaust|Node2D| res://scenes/objects/trials/duct_exhaust.gd|відкладено|
|scenes/levels/campaign/counterweight_set.tscn|/CounterweightDressing|Node2D|—|відкладено|
|scenes/levels/campaign/counterweight_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/shaft_recess.png|відкладено|
|scenes/levels/campaign/counterweight_set.tscn|./CarriageWheel|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/counterweight_set.tscn|./CableDrum|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/counterweight_set.tscn|./ConduitHead|Sprite2D| res://assets/campaign/architecture/bus_transformer.png|відкладено|
|scenes/levels/campaign/west_truss.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/west_truss.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/west_truss.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/sorting_floor.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/sorting_floor.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/sorting_floor.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/test_bay.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/test_bay.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/test_bay.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/switchyard_set.tscn|/SwitchyardDressing|Node2D|—|відкладено|
|scenes/levels/campaign/switchyard_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/foundry_panels.png|відкладено|
|scenes/levels/campaign/switchyard_set.tscn|./DriveWheel|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/switchyard_set.tscn|./ConveyorDrive|Sprite2D| res://assets/campaign/architecture/sorting_chute.png|відкладено|
|scenes/levels/campaign/switchyard_set.tscn|./ReceiverFloor|Sprite2D| res://assets/campaign/architecture/foundry_oven.png|відкладено|
|scenes/levels/campaign/crown_channel_set.tscn|/CrownChannelDressing|Node2D|—|відкладено|
|scenes/levels/campaign/crown_channel_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/relay_masonry.png|відкладено|
|scenes/levels/campaign/crown_channel_set.tscn|./CrownSeal|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/crown_channel_set.tscn|./CrownHoist|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/crown_channel_set.tscn|./ReceivingInsulator|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/test_bay_set.tscn|/TestBayDressing|Node2D|—|відкладено|
|scenes/levels/campaign/test_bay_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/load_frame_wall.png|відкладено|
|scenes/levels/campaign/test_bay_set.tscn|./LowerObservationWindow|Sprite2D| res://assets/campaign/architecture/observation_panel.png|відкладено|
|scenes/levels/campaign/test_bay_set.tscn|./RaisedObservationWindow|Sprite2D| res://assets/campaign/architecture/observation_panel.png|відкладено|
|scenes/levels/campaign/test_bay_set.tscn|./Intercom|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/calibration_set.tscn|/CalibrationDressing|Node2D|—|відкладено|
|scenes/levels/campaign/calibration_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/load_frame_wall.png|відкладено|
|scenes/levels/campaign/calibration_set.tscn|./ToolRack|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/calibration_set.tscn|./PressureGauge|Sprite2D| res://assets/campaign/architecture/load_jig.png|відкладено|
|scenes/levels/campaign/calibration_set.tscn|./ReceiverControls|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|/GaleDeckDressing|Node2D|—|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./Dusk|Sprite2D| res://assets/campaign/architecture/outer_sky.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./FarCity|Parallax2D|—|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|FarCity/FarBridges|Sprite2D| res://assets/campaign/architecture/outer_city.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./GaleTrussWest|Sprite2D| res://assets/campaign/architecture/wind_rig.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./CantileverWest|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./GaleTrussEast|Sprite2D| res://assets/campaign/architecture/wind_rig.png|відкладено|
|scenes/levels/campaign/gale_deck_set.tscn|./CantileverEast|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/gale_deck.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/gale_deck.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/gale_deck.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/counterweight.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/counterweight.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/counterweight.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/uplink.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/uplink.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/uplink.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/skybridge.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/skybridge.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/skybridge.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/return_loop.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/return_loop.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/return_loop.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/bus_bars.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/bus_bars.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/bus_bars.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/calibration.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/calibration.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/calibration.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/switchyard.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/switchyard.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/switchyard.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/bus_bars_set.tscn|/BusBarsDressing|Node2D|—|відкладено|
|scenes/levels/campaign/bus_bars_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/shaft_recess.png|відкладено|
|scenes/levels/campaign/bus_bars_set.tscn|./FeedTransformers|Sprite2D| res://assets/campaign/architecture/bus_transformer.png|відкладено|
|scenes/levels/campaign/bus_bars_set.tscn|./MainInsulators|Sprite2D| res://assets/campaign/architecture/bus_transformer.png|відкладено|
|scenes/levels/campaign/bus_bars_set.tscn|./ReceiverDrum|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/crown_channel.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/crown_channel.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/crown_channel.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/uplink_set.tscn|/UplinkDressing|Node2D|—|відкладено|
|scenes/levels/campaign/uplink_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/relay_masonry.png|відкладено|
|scenes/levels/campaign/uplink_set.tscn|./DistributionCabinet|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/uplink_set.tscn|./DistributionOne|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/uplink_set.tscn|./DistributionTwo|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/uplink_set.tscn|./BeaconPowerBank|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/load_frame.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/load_frame.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/load_frame.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/rolling_mill.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/rolling_mill.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/rolling_mill.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/signal_vault_set.tscn|/SignalVaultDressing|Node2D|—|відкладено|
|scenes/levels/campaign/signal_vault_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/relay_masonry.png|відкладено|
|scenes/levels/campaign/signal_vault_set.tscn|./WestFeedColumn|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/signal_vault_set.tscn|./HandoffInsulator|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/signal_vault_set.tscn|./ReceivingColumn|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/watch_room.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/watch_room.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/watch_room.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/press_line_set.tscn|/PressLineDressing|Node2D|—|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/foundry_panels.png|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./LeftPressHousing|Sprite2D| res://assets/campaign/architecture/foundry_oven.png|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./RightPressHousing|Sprite2D| res://assets/campaign/architecture/foundry_oven.png|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./TransferCounterweight|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./LeftDuct|Node2D| res://scenes/objects/trials/duct_exhaust.gd|відкладено|
|scenes/levels/campaign/press_line_set.tscn|./RightDuct|Node2D| res://scenes/objects/trials/duct_exhaust.gd|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|/WestTrussDressing|Node2D|—|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|./Dusk|Sprite2D| res://assets/campaign/architecture/outer_sky.png|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|./FarCity|Parallax2D|—|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|FarCity/FarBridges|Sprite2D| res://assets/campaign/architecture/outer_city.png|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|./WesternBeam|Sprite2D| res://assets/campaign/architecture/wind_rig.png|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|./AntennaFoundation|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/west_truss_set.tscn|./LowerServicePier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/sorting_floor_set.tscn|/SortingFloorDressing|Node2D|—|відкладено|
|scenes/levels/campaign/sorting_floor_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/foundry_panels.png|відкладено|
|scenes/levels/campaign/sorting_floor_set.tscn|./InspectionHopper|Sprite2D| res://assets/campaign/architecture/sorting_chute.png|відкладено|
|scenes/levels/campaign/sorting_floor_set.tscn|./IsolationShutterHousing|Sprite2D| res://assets/campaign/architecture/sorting_chute.png|відкладено|
|scenes/levels/campaign/sorting_floor_set.tscn|./ReceiverFoundry|Sprite2D| res://assets/campaign/architecture/foundry_oven.png|відкладено|
|scenes/levels/campaign/return_loop_set.tscn|/ReturnLoopDressing|Node2D|—|відкладено|
|scenes/levels/campaign/return_loop_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/relay_masonry.png|відкладено|
|scenes/levels/campaign/return_loop_set.tscn|./OldHoist|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/return_loop_set.tscn|./CableTerminal|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/return_loop_set.tscn|./UpperFeed|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/watch_room_set.tscn|/WatchRoomDressing|Node2D|—|відкладено|
|scenes/levels/campaign/watch_room_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/relay_masonry.png|відкладено|
|scenes/levels/campaign/watch_room_set.tscn|./ObservationOpening|Sprite2D| res://assets/campaign/architecture/observation_panel.png|відкладено|
|scenes/levels/campaign/watch_room_set.tscn|./SignalDisplay|Sprite2D| res://assets/campaign/architecture/relay_insulator.png|відкладено|
|scenes/levels/campaign/watch_room_set.tscn|./ControlBench|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/lift_well_set.tscn|/LiftWellDressing|Node2D|—|відкладено|
|scenes/levels/campaign/lift_well_set.tscn|./BackWall|Sprite2D| res://assets/campaign/architecture/shaft_recess.png|відкладено|
|scenes/levels/campaign/lift_well_set.tscn|./LowerSheave|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/lift_well_set.tscn|./UpperBrakeWheel|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/lift_well_set.tscn|./IncomingTransformer|Sprite2D| res://assets/campaign/architecture/bus_transformer.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|/LoadFrameDressing|Node2D|—|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./SheetMetalWall|Sprite2D| res://assets/campaign/architecture/load_frame_wall.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./ToolBoard|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./HydraulicJig|Sprite2D| res://assets/campaign/architecture/load_jig.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./ReceivingGauge|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./ExitToolRack|Sprite2D| res://assets/campaign/architecture/service_board.png|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./WorkLight|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./DockLight|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|відкладено|
|scenes/levels/campaign/load_frame_set.tscn|./RailUnderJig|Polygon2D|—|відкладено|
|scenes/levels/campaign/signal_vault.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/signal_vault.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/signal_vault.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|/SkybridgeDressing|Node2D|—|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./Dusk|Sprite2D| res://assets/campaign/architecture/outer_sky.png|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./FarCity|Parallax2D|—|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|FarCity/FarBridges|Sprite2D| res://assets/campaign/architecture/outer_city.png|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./BridgeCarrierGantry|Sprite2D| res://assets/campaign/architecture/wind_rig.png|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./IslandPier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./DriveWinch|Sprite2D| res://assets/campaign/architecture/winch.png|відкладено|
|scenes/levels/campaign/skybridge_set.tscn|./ReceiverPier|Sprite2D| res://assets/campaign/architecture/wind_pier.png|відкладено|
|scenes/levels/campaign/press_line.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/press_line.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/press_line.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/campaign/windbreak.tscn|/RouteRoom|Node2D| res://scenes/levels/campaign/route_room.gd|відкладено|
|scenes/levels/campaign/windbreak.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/campaign/windbreak.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/house/vestibule.tscn|/Vestibule|Node2D| res://scenes/levels/house/house.gd|відкладено|
|scenes/levels/house/vestibule.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/house/vestibule.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/house/study.tscn|/Study|Node2D| res://scenes/levels/house/house.gd|відкладено|
|scenes/levels/house/study.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/house/study.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/house/archive.tscn|/Archive|Node2D| res://scenes/levels/house/house.gd|відкладено|
|scenes/levels/house/archive.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/house/archive.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/world_1/area_1_lab.tscn|/LabLevel|Node2D| res://scenes/levels/world_1/trials/office_entry.gd|службовий|
|scenes/levels/world_1/area_1_lab.tscn|./BackgroundParallax|Parallax2D|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|BackgroundParallax/BackgroundSprite|Sprite2D| res://assets/campaign/city_dusk.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|./Environment|Node2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Environment/BackgroundTileMap|TileMapLayer| res://resources/tilesets/office_background.tres|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/GroundTileMap|TileMapLayer| res://resources/tilesets/office_ground.tres|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/DecorTileMap|TileMapLayer| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_decor_tileset.tres|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/ForegroundTileMap|TileMapLayer| res://resources/tilesets/office_background.tres|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/CeilingTrim|Sprite2D| res://assets/office/ceiling_trim.png|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/WallPanelling|Sprite2D| res://assets/office/office_panelling.png|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/FloorFascia|Sprite2D| res://assets/office/office_floor.png|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Environment/CaseEdge|Polygon2D|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|./Props|Node2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Props/Desk|Area2D| res://scenes/levels/world_1/office/office_interactable.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Desk/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Props/Desk/Visual|Sprite2D| res://assets/office/workstations.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Computer|Area2D| res://scenes/levels/world_1/office/office_interactable.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Computer/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Props/Computer/Visual|Sprite2D| res://assets/office/workstations.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Workbench|Area2D| res://scenes/levels/world_1/office/office_interactable.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Workbench/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Props/Workbench/Visual|Sprite2D| res://assets/office/workstations.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/ProsthesisBlueprint|Area2D| res://scenes/levels/world_1/office/office_interactable.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/ProsthesisBlueprint/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Props/ProsthesisBlueprint/Visual|Sprite2D| res://assets/office/blueprint.svg|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Chair|Sprite2D| res://assets/office/chair.svg|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Documents|Sprite2D| res://assets/office/documents.svg|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/PersonalSign|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/DeskSign|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/ResearchSign|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/BlueprintSign|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|Props/Wayfinding|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|./Lighting|Node2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|Lighting/Lamp144|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Lighting/Lamp736|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Lighting/Lamp1056|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|Lighting/Lamp1712|instance|res://scenes/levels/world_1/office/ceiling_fixture.tscn|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|./PlayerSpawn|Marker2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|./Player|instance|res://scenes/entities/player/player.tscn|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|./TutorialController|Node| res://scenes/levels/world_1/office/tutorial_controller.gd|службовий|
|scenes/levels/world_1/area_1_lab.tscn|./ExitDoor|Area2D|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|ExitDoor/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_1_lab.tscn|ExitDoor/Visual|Sprite2D| res://assets/office/door_panel.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1_lab.tscn|ExitDoor/Status|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_1_lab.tscn|./TutorialUI|CanvasLayer| res://scenes/levels/world_1/office/tutorial_ui.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_1.tscn|/Area1|instance|res://scenes/levels/area_template.tscn|відкладено|
|scenes/levels/world_1/area_1.tscn|./Player|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|./AreaExit|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Coins/Coin1|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Coins/Coin2|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Coins/Coin3|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Coins/Coin4|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|./Node2D|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Node2D/Ground|instance|—|відкладено|
|scenes/levels/world_1/area_1.tscn|Node2D/one_way_ground|TileMapLayer| tile_set = SubResource("TileSet_pwacx")|відкладено|
|scenes/levels/world_1/area_2.tscn|/PrototypeWorkshop|Node2D| res://scenes/levels/world_1/trials/trial_level.gd|службовий|
|scenes/levels/world_1/area_2.tscn|./Surroundings|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Surroundings/Interior|Sprite2D| res://assets/trials/workshop_wall.png|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Surroundings/HoodTieLeft|Polygon2D|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Surroundings/HoodTieRight|Polygon2D|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./Architecture|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/EntryDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/EntryDeck/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/CoilDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/CoilDeck/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/TestDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/TestDeck/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/TestPerch|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/TestPerch/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/ReceivingDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/ReceivingDeck/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/ServiceGallery|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/ServiceGallery/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/ServiceSteps|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/ServiceSteps/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/TestBaffle|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/TestBaffle/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/MaintenanceLedge|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/MaintenanceLedge/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/ClearanceHood|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/ClearanceHood/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/GaugeStep|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/GaugeStep/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/LeftBulkhead|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/LeftBulkhead/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Architecture/RightBulkhead|StaticBody2D| res://scenes/objects/trials/deck.gd|фізика збережена, masonry за розміром тіла|
|scenes/levels/world_1/area_2.tscn|Architecture/RightBulkhead/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./Scenery|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Scenery/Crates|Sprite2D| res://assets/game_assets/tilesets/FREE DEMO industrial.png|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Scenery/RoomSign|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Scenery/GapSign|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Scenery/GallerySign|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|Scenery/ArenaSign|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./Checkpoints|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/GapApproach|Area2D| res://scenes/objects/trials/checkpoint.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Checkpoints/GapApproach/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/GapApproach/ReturnPoint|Marker2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/Relay|Area2D| res://scenes/objects/trials/checkpoint.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Checkpoints/Relay/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/Relay/ReturnPoint|Marker2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/TestBay|Area2D| res://scenes/objects/trials/checkpoint.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Checkpoints/TestBay/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Checkpoints/TestBay/ReturnPoint|Marker2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./PulsePlates|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./Cells|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Cells/Cell1|instance|res://scenes/objects/trials/battery.tscn|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Cells/Cell2|instance|res://scenes/objects/trials/battery.tscn|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Cells/Cell3|instance|res://scenes/objects/trials/battery.tscn|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|./Hints|Node2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Hints/Clearance|Area2D|—|контекст → RoomUI/Bottom|
|scenes/levels/world_1/area_2.tscn|Hints/Clearance/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Hints/Gap|Area2D|—|контекст → RoomUI/Bottom|
|scenes/levels/world_1/area_2.tscn|Hints/Gap/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Hints/Coil|Area2D|—|контекст → RoomUI/Bottom|
|scenes/levels/world_1/area_2.tscn|Hints/Coil/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Hints/TestGap|Area2D|—|контекст → RoomUI/Bottom|
|scenes/levels/world_1/area_2.tscn|Hints/TestGap/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Hints/Drone|Area2D|—|контекст → RoomUI/Bottom|
|scenes/levels/world_1/area_2.tscn|Hints/Drone/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./Workbench|Area2D|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Workbench/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|Workbench/Panel|Sprite2D| res://assets/trials/fitting_console.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|Workbench/Status|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./AccessBarrier|AnimatableBody2D|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|AccessBarrier/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|AccessBarrier/Visual|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_barrier.tres|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./LiftCoil|Area2D| res://scenes/objects/trials/spring_pad.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|LiftCoil/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./LiftLabel|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./TestDrone|Area2D| res://scenes/objects/trials/patrol_drone.gd|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|TestDrone/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./ExitDoor|Area2D|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|ExitDoor/CollisionShape2D|CollisionShape2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|ExitDoor/Visual|Sprite2D| res://assets/office/door_panel.png|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|ExitDoor/Status|Label|—|приховано, графіку перенесено в Environment16|
|scenes/levels/world_1/area_2.tscn|./PlayerSpawn|Marker2D|—|службовий|
|scenes/levels/world_1/area_2.tscn|./Player|instance|res://scenes/entities/player/player.tscn|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|./RoomUI|CanvasLayer|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|RoomUI/Flash|ColorRect|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|RoomUI/Bottom|PanelContainer|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|RoomUI/Bottom/Hint|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_2.tscn|RoomUI/FallbackHUD|Label|—|див. журнал runtime та функціональні стани|
|scenes/levels/world_1/area_3.tscn|/PowerShaft|Node2D| res://scenes/levels/world_1/trials/trial_level.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|./Surroundings|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/Interior|Sprite2D| res://assets/trials/shaft_wall.png|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/LiftRail|Polygon2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/LiftRailShine|Polygon2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/GuardRail0|Polygon2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/GuardRail1|Polygon2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Surroundings/GuardRail2|Polygon2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./Architecture|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/EntryDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/EntryDeck/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/BreakerDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/BreakerDeck/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/UpperCatwalk|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/UpperCatwalk/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/ReturnStep|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/ReturnStep/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/CableShelf|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/CableShelf/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/OutputDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/OutputDeck/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/FinalDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/FinalDeck/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/UpperExit|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/UpperExit/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/PitFloor|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/PitFloor/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/RelayDeck|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/RelayDeck/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/LeftBulkhead|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/LeftBulkhead/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/RightBulkhead|StaticBody2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Architecture/RightBulkhead/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./Scenery|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/SpareCrate|Sprite2D| res://assets/game_assets/tilesets/FREE DEMO industrial.png|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/RoomSign|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/PulseSign|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/UpperSign|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/FinalPulseSign|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Scenery/RailSign|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./Checkpoints|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/BreakerApproach|Area2D| res://scenes/objects/trials/checkpoint.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/BreakerApproach/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/BreakerApproach/ReturnPoint|Marker2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Relay|Area2D| res://scenes/objects/trials/checkpoint.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Relay/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Relay/ReturnPoint|Marker2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Transfer|Area2D| res://scenes/objects/trials/checkpoint.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Transfer/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Checkpoints/Transfer/ReturnPoint|Marker2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./PulsePlates|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|PulsePlates/BreakerPulse|Area2D| res://scenes/objects/trials/pulse_plate.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|PulsePlates/BreakerPulse/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|PulsePlates/OutputPulse|Area2D| res://scenes/objects/trials/pulse_plate.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|PulsePlates/OutputPulse/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./Cells|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Cells/Cell1|instance|res://scenes/objects/trials/battery.tscn|відкладено|
|scenes/levels/world_1/area_3.tscn|Cells/Cell2|instance|res://scenes/objects/trials/battery.tscn|відкладено|
|scenes/levels/world_1/area_3.tscn|Cells/Cell3|instance|res://scenes/objects/trials/battery.tscn|відкладено|
|scenes/levels/world_1/area_3.tscn|Cells/Cell4|instance|res://scenes/objects/trials/battery.tscn|відкладено|
|scenes/levels/world_1/area_3.tscn|./Hints|Node2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/Breaker|Area2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/Breaker/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/OutputApproach|Area2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/OutputApproach/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/Transfer|Area2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|Hints/Transfer/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./LiftCoil|Area2D| res://scenes/objects/trials/spring_pad.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|LiftCoil/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./LiftLabel|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./PitHazard|Area2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|PitHazard/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./RailLift|AnimatableBody2D| res://scenes/objects/trials/rail_lift.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|RailLift/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|RailLift/Deck|Node2D| res://scenes/objects/trials/deck.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|./ExitDoor|Area2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|ExitDoor/CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|ExitDoor/Visual|Sprite2D| res://assets/office/door_panel.png|відкладено|
|scenes/levels/world_1/area_3.tscn|ExitDoor/Status|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./PracticeAnchor|Node2D| res://scenes/objects/trials/grapple_anchor.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|./GantryAnchor|Node2D| res://scenes/objects/trials/grapple_anchor.gd|відкладено|
|scenes/levels/world_1/area_3.tscn|./PlayerSpawn|Marker2D|—|відкладено|
|scenes/levels/world_1/area_3.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|scenes/levels/world_1/area_3.tscn|./RoomUI|CanvasLayer|—|відкладено|
|scenes/levels/world_1/area_3.tscn|RoomUI/Flash|ColorRect|—|відкладено|
|scenes/levels/world_1/area_3.tscn|RoomUI/Bottom|PanelContainer|—|відкладено|
|scenes/levels/world_1/area_3.tscn|RoomUI/Bottom/Hint|Label|—|відкладено|
|scenes/levels/world_1/area_3.tscn|RoomUI/FallbackHUD|Label|—|відкладено|
|scenes/levels/world_1/office/ceiling_fixture.tscn|/CeilingFixture|Sprite2D| res://assets/office/ceiling_fixture.png|відкладено|
|scenes/levels/world_1/office/ceiling_fixture.tscn|./Pool|PointLight2D| texture = SubResource("GradientTexture_glass")|відкладено|
|scenes/objects/trials/battery.tscn|/Battery|Area2D| res://scenes/objects/collectibles/coin.gd|відкладено|
|scenes/objects/trials/battery.tscn|./Cell|Sprite2D| res://assets/trials/mechanisms.png|відкладено|
|scenes/objects/trials/battery.tscn|./CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/objects/collectibles/coin.tscn|/Coin|Area2D| res://scenes/objects/collectibles/coin.gd|відкладено|
|scenes/objects/collectibles/coin.tscn|./Sprite2D|Sprite2D| res://assets/sprites/coin.png|відкладено|
|scenes/objects/collectibles/coin.tscn|./CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/objects/hazards/charge_point.tscn|/charge_point|Area2D| res://scenes/objects/hazards/charge_point.gd|відкладено|
|scenes/objects/hazards/charge_point.tscn|./Sprite2D|Sprite2D| res://assets/sprites/charge_point.png|відкладено|
|scenes/objects/hazards/charge_point.tscn|./CollisionShape2D|CollisionShape2D|—|відкладено|
|scenes/ui/settings/settings.tscn|/Settings|Control| res://scenes/ui/settings/settings.gd|відкладено|
|scenes/ui/menus/end_screen.tscn|/EndScreen|Control| res://scenes/ui/menus/end_screen.gd|відкладено|
|scenes/ui/menus/main_screen.tscn|/MainMenu|Control| res://scenes/ui/menus/main_screen.gd|відкладено|
|scenes/ui/menus/pause.tscn|/Pause|Control| res://scenes/ui/menus/pause.gd|відкладено|
|scenes/ui/hud/hud.tscn|/HUD|Control| res://scenes/ui/hud/hud.gd|відкладено|
|test_scene.tscn|/TestScene|Node2D|—|відкладено|
|test_scene.tscn|./GroundTileMap|TileMapLayer| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_laboratory_tileset.tres|відкладено|
|test_scene.tscn|./DecorTileMap|TileMapLayer| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_decor_tileset.tres|відкладено|
|test_scene.tscn|./TestObjects|Node2D|—|відкладено|
|test_scene.tscn|TestObjects/PlatformMoving|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_platform_moving.tres|відкладено|
|test_scene.tscn|TestObjects/Barrier|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_barrier.tres|відкладено|
|test_scene.tscn|TestObjects/ControlPanel|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_control_panel.tres|відкладено|
|test_scene.tscn|TestObjects/Laser|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_laser.tres|відкладено|
|test_scene.tscn|TestObjects/LaserSpikes|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_laser_spikes.tres|відкладено|
|test_scene.tscn|TestObjects/LaserTurret|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_laser_turret.tres|відкладено|
|test_scene.tscn|TestObjects/Saw|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_saw.tres|відкладено|
|test_scene.tscn|TestObjects/ElectricTurret|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_electric_turret.tres|відкладено|
|test_scene.tscn|TestObjects/WallBlades|AnimatedSprite2D| res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_wall_blades.tres|відкладено|
|test_scene.tscn|./Player|instance|res://scenes/entities/player/player.tscn|відкладено|
|node_2d.tscn|/Node2D|Node2D| script = SubResource("GDScript_y32ns")|відкладено|
|main_game.tscn|/MainGame|Node| res://scenes/game/main_game.gd|відкладено|
|main_game.tscn|./LevelHolder|Node2D|—|відкладено|
|main_game.tscn|./UILayer|CanvasLayer|—|відкладено|
|main_game.tscn|UILayer/HUD|instance|res://scenes/ui/hud/hud.tscn|відкладено|
|main_game.tscn|UILayer/MainMenu|instance|res://scenes/ui/menus/main_screen.tscn|відкладено|
|main_game.tscn|UILayer/Pause|instance|res://scenes/ui/menus/pause.tscn|відкладено|
|main_game.tscn|UILayer/RoomFade|ColorRect|—|відкладено|

## Динамічні елементи

Виявлено 1149 унікальних комбінацій шляху, типу та ресурсу/тексту. Для кожної в runtime.tsv зафіксовано перший стан. У процедурних смуг матеріал вибирає atelier.gd. Поза двома еталонами не змінено трос, інші бойові здібності, асистентку, рухомі платформи, ворогів, боса та їхній UI. Не всі кадри героя і не кожен піксель окремо перевірено. Тому загального відсотка художньої готовності немає.
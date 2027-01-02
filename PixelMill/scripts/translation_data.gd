extends RefCounted
const DATA = [
  ["ЭФФЕКТЫ", "EFFECTS QUALITY", "特效质量"],
  ["АТМОСФЕРА", "ATMOSPHERE", "环境效果"],
  ["ОБЩАЯ ГРОМКОСТЬ", "MASTER VOLUME", "总音量"],
  ["МУЗЫКА", "MUSIC", "音乐"],
  ["ЗВУКИ", "SOUND", "音效"],
  ["ЭКРАН", "DISPLAY", "显示模式"],
  ["ПОЛНЫЙ", "FULLSCREEN", "全屏"],
  ["ОКНО", "WINDOW", "窗口"],
  ["РАЗРЕШЕНИЕ", "RESOLUTION", "分辨率"],
  ["НИЗКО", "LOW", "低"],
  ["СРЕДНЕ", "MEDIUM", "中"],
  ["ВЫСОКО", "HIGH", "高"],
  ["НАСТРОИТЬ УПРАВЛЕНИЕ", "EDIT CONTROLS", "调整控制"],
  ["ПРОДОЛЖИТЬ", "RESUME", "继续"],
  ["ГЛАВНОЕ МЕНЮ", "MAIN MENU", "主菜单"],
  ["ВЫХОД ИЗ ИГРЫ", "QUIT GAME", "退出游戏"],
  ["A / D: ХОД   SPACE: ПРЫЖОК   J: УДАР   L: БЛОК", "A / D: MOVE   SPACE: JUMP   J: ATTACK   L: BLOCK", "A / D：移动  SPACE：跳跃  J：攻击  L：格挡"],
  ["ПОВТОР ВСТУПЛЕНИЯ", "REPLAY INTRO", "重播序章"],
  ["ПАУЗА", "PAUSE", "暂停"],
  ["ИГРАТЬ", "RESUME", "继续"],
  ["ПРОПУСТИТЬ", "SKIP", "跳过"],
  ["Слухи о заводе привели меня сюда.", "Rumors about the factory brought me here.", "关于工厂的传闻把我带到了这里。"],
  ["Что это было?..", "What was that?..", "那是什么声音？"],
  ["Надо увидеть, что внутри.", "I need to see what is inside.", "我得看看里面有什么。"],
  ["Дверь закрылась за мной.", "The door closed behind me.", "门在我身后关上了。"],
  ["ОБЫСКАТЬ  •  E", "SEARCH  •  E", "搜索  •  E"],
  ["СТАНОК  •  E", "WORKBENCH  •  E", "工作台  •  E"],
  ["БОСС ПОВЕРЖЕН. ОБЫЩИ ЕГО", "BOSS DEFEATED. SEARCH IT", "首领已击败，搜索残骸"],
  ["ДЕТАЛИ НАЙДЕНЫ. ПОДОЙДИ К СТАНКУ", "PARTS FOUND. GO TO THE WORKBENCH", "已找到零件，前往工作台"],
  ["Я люблю заброшки. Однажды я услышал о заводе роботов.", "I loved abandoned places. Then I heard about a robot factory.", "我喜欢探索废墟。一天，我听说了一座机器人工厂。"],
  ["Ворота были заперты, но я нашёл путь внутрь.", "The gates were locked, but I found a way inside.", "大门紧锁，但我找到了进去的路。"],
  ["Машины напали. Я испугался и хотел уйти.", "The machines attacked. I was scared and wanted to leave.", "机器突然袭击，我害怕极了，只想逃走。"],
  ["Но странная сила манила меня дальше, в глубину цеха.", "But a strange force drew me deeper into the factory.", "可一股奇怪的力量，诱使我走向工厂深处。"],
  ["Волк повержен. Обе руки потеряны в бою.", "The wolf is down. I lost both arms in the fight.", "狼倒下了，而我在战斗中失去了双臂。"],
  ["Его механизмы ещё целы. Станок сможет помочь.", "Its mechanisms survived. The workbench could help.", "它的机械零件还完好，工作台也许能帮我。"],
  ["Пальцы из стали соединяются с моими нервами.", "Steel fingers connect to my nerves.", "钢铁手指连接到了我的神经。"],
  ["Я снова могу держать ключ. Но сила внутри ослабла.", "I can hold a wrench again, but the pull has weakened.", "我又能握住扳手了，但那股力量变弱了。"],
  ["Клешни скорпиона повредили мне спину.", "The scorpion’s claws damaged my back.", "蝎子的钳子伤了我的背。"],
  ["Среди обломков нашёлся уцелевший каркас.", "I found an intact frame among the wreckage.", "我在残骸中找到了完好的支架。"],
  ["Станок крепит его вдоль позвоночника.", "The workbench attaches it along my spine.", "工作台将它固定在我的脊柱上。"],
  ["Я могу двигаться. Почему же мне всё тяжелее думать?", "I can move. Why is it getting harder to think?", "我能动了，可为什么思考越来越困难？"],
  ["Медведь оставил меня без ног ниже колен.", "The bear took my legs below the knees.", "熊夺走了我膝盖以下的双腿。"],
  ["Я дополз до станка, но тот заклинил.", "I crawled to the workbench, but it jammed.", "我爬到工作台前，可机器卡住了。"],
  ["Он впрыснул жидкость. Часы боли и тысячи разрядов.", "It injected fluid. Hours of pain and electric shocks.", "它注入了液体。几个小时的疼痛与电击。"],
  ["Второй станок сделал ноги. Тело дрожит, руки немеют.", "Another machine made my legs. My body shakes and my arms are numb.", "另一台机器造出了双腿。身体颤抖，双手麻木。"],
  ["После дракона импланты едва меня слушаются.", "After the dragon, my implants barely obey me.", "与龙一战后，植入体几乎不再听我使唤。"],
  ["В его корпусе осталась оптическая система.", "An optical system survived inside its body.", "它的机体里还有一套完好的光学系统。"],
  ["Станок соединяет линзы с моими глазами.", "The workbench connects the lenses to my eyes.", "工作台将镜片连接到我的双眼。"],
  ["Я слышу голос. Он похож на мой, но я молчу.", "I hear a voice like mine, but I am silent.", "我听见了自己的声音，但我并没有说话。"],
  ["Олень замер. Путь наружу наконец открыт.", "The stag falls still. The way out is finally open.", "钢鹿不再动弹。通往外面的路终于打开了。"],
  ["В его теле остался нервный усилитель.", "A neural amplifier remains inside its body.", "它的体内还留着一枚神经增幅器。"],
  ["Станок подключает его. Мысли становятся чужими.", "The workbench connects it. My thoughts feel strange.", "工作台连接了它。我的思想渐渐变得陌生。"],
  ["Кто-то другой уже ведёт меня к выходу.", "Someone else is already leading me to the exit.", "另一个人正带着我走向出口。"],
  ["Тело дрожит. Внутри звучит мой голос: ты создал монстра.", "My body shakes. My voice says: you made a monster.", "身体颤抖。我的声音说道：你创造了一个怪物。"],
  ["Кто-то другой ведёт меня наружу. Я могу только смотреть.", "Someone else leads me outside. I can only watch.", "另一个人带我出去。我只能看着。"],
  ["Дождь. Отражение в луже. Чужая рука касается лица.", "Rain. A reflection in a puddle. A stranger’s hand touches my face.", "雨。水洼中的倒影。一只陌生的手碰了碰脸。"],
  ["Время веселиться. Из тени выходит незнакомец...", "Time to have fun. A stranger steps out of the shadows...", "该找点乐子了。一个陌生人从阴影中走出……"],
  ["НОВАЯ ИГРА", "NEW GAME", "新游戏"],
  ["ПРОДОЛЖИТЬ ИГРУ", "CONTINUE", "继续游戏"],
  ["НЕТ СОХРАНЕНИЯ", "NO SAVE", "没有存档"],
  [
    "МЁРТВЫЙ ЦЕХ",
    "DEAD WORKSHOP",
    "死亡车间"
  ],
  [
    "МЁРТВЫЙ",
    "DEAD",
    "死亡"
  ],
  [
    "ЦЕХ",
    "WORKSHOP",
    "车间"
  ],
  [
    "ТАМ, ГДЕ МАШИНЫ ПОМНЯТ",
    "WHERE MACHINES REMEMBER",
    "机器铭记之地"
  ],
  [
    "СЮЖЕТ",
    "STORY",
    "剧情模式"
  ],
  [
    "БЕСКОНЕЧНЫЙ",
    "ENDLESS",
    "无尽模式"
  ],
  [
    "МАГАЗИН",
    "SHOP",
    "商店"
  ],
  [
    "НАСТРОЙКИ",
    "SETTINGS",
    "设置"
  ],
  [
    "ВЫХОД",
    "EXIT",
    "退出"
  ],
  [
    "ВЕРСИЯ",
    "VERSION",
    "版本"
  ],
  [
    "ПРОБУЖДЕНИЕ МАШИН",
    "AWAKENING OF THE MACHINES",
    "机器的觉醒"
  ],
  [
    "Подготовка к путешествию",
    "Preparing your journey",
    "正在准备旅程"
  ],
  [
    "Слушай завод. Найди свой путь.",
    "Listen to the factory. Find your way.",
    "倾听工厂的声音，寻找你的道路。"
  ],
  [
    "ЖИЗНЬ",
    "HEALTH",
    "生命"
  ],
  [
    "ЭНЕРГИЯ",
    "ENERGY",
    "能量"
  ],
  [
    "Двор завода",
    "Factory yard",
    "工厂庭院"
  ],
  [
    "Заводской цех",
    "Factory floor",
    "工厂车间"
  ],
  ["Канализация", "Sewers", "下水道"],
  [
    "Лаборатория",
    "Laboratory",
    "实验室"
  ],
  [
    "Пещера",
    "Cave",
    "洞穴"
  ],
  [
    "Задний двор завода",
    "Factory back yard",
    "工厂后院"
  ],
  [
    "ИМПУЛЬС",
    "PULSE",
    "脉冲"
  ],
  [
    "РЫВОК",
    "DASH",
    "冲刺"
  ],
  [
    "ЗРЕНИЕ",
    "VISION",
    "视觉"
  ],
  [
    "ПРЫЖОК",
    "JUMP",
    "跳跃"
  ],
  [
    "УДАР",
    "ATTACK",
    "攻击"
  ],
  [
    "КЛЮЧ",
    "WRENCH",
    "扳手"
  ],
  [
    "БЛОК",
    "BLOCK",
    "格挡"
  ],
  [
    "РЕМОНТ",
    "REPAIR",
    "修理"
  ],
  [
    "ЗЕЛЬЕ",
    "POTION",
    "药水"
  ],
  [
    "ПАУЗА",
    "PAUSED",
    "暂停"
  ],
  [
    "КНОПКА II — ПРОДОЛЖИТЬ",
    "II — RESUME",
    "II — 继续"
  ],
  [
    "СОХРАНИТЬ И В МЕНЮ",
    "SAVE AND RETURN TO MENU",
    "保存并返回菜单"
  ],
  [
    "КАРТА 10×10",
    "MAP 10×10",
    "地图 10×10"
  ],
  [
    "КАРТА КОМПЛЕКСА",
    "FACILITY MAP",
    "设施地图"
  ],
  [
    "КОМНАТА",
    "ROOM",
    "房间"
  ],
  [
    "УРОВЕНЬ",
    "LEVEL",
    "关卡"
  ],
  [
    "ПРОХОД ОТКРЫТ",
    "PASSAGE OPEN",
    "通道已开启"
  ],
  [
    "ПРОХОД",
    "PASSAGE",
    "通道"
  ],
  [
    "БОСС ПОВЕРЖЕН",
    "BOSS DEFEATED",
    "首领已击败"
  ],
  [
    "БОССЫ",
    "BOSSES",
    "首领"
  ],
  [
    "БОССОВ",
    "BOSSES",
    "首领"
  ],
  [
    "БОСС",
    "BOSS",
    "首领"
  ],
  [
    "БОЛТЫ",
    "BOLTS",
    "螺栓"
  ],
  [
    "БОЛТОВ",
    "BOLTS",
    "螺栓"
  ],
  [
    "ВРАГОВ",
    "ENEMIES",
    "敌人"
  ],
  [
    "ОСТАЛОСЬ РОБОТОВ",
    "ROBOTS REMAINING",
    "剩余机器人"
  ],
  [
    "УЧАСТОК ЗАЧИЩЕН",
    "AREA CLEARED",
    "区域已清理"
  ],
  [
    "ПАРИРОВАНИЕ",
    "PARRY",
    "招架"
  ],
  [
    "ПАРИРОВАТЬ",
    "PARRY",
    "招架"
  ],
  [
    "КОНТРОЛЬНАЯ ТОЧКА АКТИВИРОВАНА",
    "CHECKPOINT ACTIVATED",
    "检查点已激活"
  ],
  [
    "ВОССТАНОВЛЕНИЕ НА КОНТРОЛЬНОЙ ТОЧКЕ",
    "RESPAWNED AT CHECKPOINT",
    "已在检查点复活"
  ],
  [
    "НЕДОСТАТОЧНО ЭНЕРГИИ",
    "NOT ENOUGH ENERGY",
    "能量不足"
  ],
  [
    "НАЙДЕНА ДЕТАЛЬ",
    "PART FOUND",
    "找到零件"
  ],
  [
    "ИНВЕНТАРЬ",
    "INVENTORY",
    "物品栏"
  ],
  [
    "ОРУЖИЕ",
    "WEAPON",
    "武器"
  ],
  [
    "ГАЕЧНЫЙ КЛЮЧ",
    "WRENCH",
    "扳手"
  ],
  [
    "КЛИНОК",
    "BLADE",
    "刀刃"
  ],
  [
    "МОЛОТ",
    "HAMMER",
    "锤子"
  ],
  [
    "КИБЕР-КУЛАКИ",
    "CYBER FISTS",
    "机械拳套"
  ],
  [
    "МАГНИТНЫЙ ДИСК",
    "MAGNETIC DISC",
    "磁力飞盘"
  ],
  [
    "УРОН",
    "DAMAGE",
    "伤害"
  ],
  [
    "СМЕНИТЬ ОРУЖИЕ",
    "CHANGE WEAPON",
    "切换武器"
  ],
  [
    "УДЕРЖИВАЙ УДАР 0,55 С, ЗАТЕМ ОТПУСТИ",
    "HOLD ATTACK FOR 0.55 S, THEN RELEASE",
    "按住攻击0.55秒后松开"
  ],
  [
    "КЛАВИША X ИЛИ КНОПКА НИЖЕ МЕНЯЕТ ОРУЖИЕ",
    "PRESS X OR THE BUTTON BELOW TO CHANGE WEAPON",
    "按X或下方按钮切换武器"
  ],
  [
    "КОСНИСЬ ВНЕ КНОПКИ, ЧТОБЫ ЗАКРЫТЬ",
    "TAP OUTSIDE THE BUTTON TO CLOSE",
    "点击按钮外关闭"
  ],
  [
    "КОСНИСЬ ВНЕ КНОПОК ДЛЯ ВОЗВРАТА",
    "TAP OUTSIDE THE BUTTONS TO RETURN",
    "点击按钮外返回"
  ],
  [
    "КАСАНИЕ / TAB — ЗАКРЫТЬ",
    "TAP / TAB — CLOSE",
    "点击 / TAB — 关闭"
  ],
  [
    "КАСАНИЕ / ENTER — ДАЛЬШЕ",
    "TAP / ENTER — NEXT",
    "点击 / ENTER — 继续"
  ],
  [
    "СЛОЖНОСТЬ",
    "DIFFICULTY",
    "难度"
  ],
  [
    "ЛЕГКО",
    "EASY",
    "简单"
  ],
  [
    "НОРМА",
    "NORMAL",
    "普通"
  ],
  [
    "СЛОЖНО",
    "HARD",
    "困难"
  ],
  [
    "ПОДСКАЗКИ",
    "TUTORIAL",
    "提示"
  ],
  [
    "ВЫКЛ",
    "OFF",
    "关闭"
  ],
  [
    "ВКЛ",
    "ON",
    "开启"
  ],
  [
    "A / D — ДВИЖЕНИЕ   SPACE — ПРЫЖОК",
    "A / D — MOVE   SPACE — JUMP",
    "A / D — 移动   SPACE — 跳跃"
  ],
  [
    "J — УДАР   L — БЛОК   E — ЗРЕНИЕ",
    "J — ATTACK   L — BLOCK   E — VISION",
    "J — 攻击   L — 格挡   E — 视觉"
  ],
  [
    "Q — ИМПУЛЬС   K — РЫВОК   TAB — КАРТА",
    "Q — PULSE   K — DASH   TAB — MAP",
    "Q — 脉冲   K — 冲刺   TAB — 地图"
  ],
  [
    "МАСТЕРСКАЯ БОЛТОВ",
    "BOLT WORKSHOP",
    "螺栓工坊"
  ],
  [
    "УЛУЧШЕНИЯ ДЕЙСТВУЮТ ТОЛЬКО В БЕСКОНЕЧНОМ РЕЖИМЕ",
    "UPGRADES APPLY ONLY IN ENDLESS MODE",
    "升级仅在无尽模式中生效"
  ],
  [
    "УСИЛЕННЫЙ КАРКАС",
    "REINFORCED FRAME",
    "强化骨架"
  ],
  [
    "СИЛА УДАРА",
    "ATTACK POWER",
    "攻击力"
  ],
  [
    "ЗАПАС ЛЕЧЕНИЯ",
    "HEALING SUPPLY",
    "治疗储备"
  ],
  [
    "+20 к максимуму здоровья за уровень",
    "+20 maximum health per level",
    "每级生命上限 +20"
  ],
  [
    "+1 к урону по роботам за уровень",
    "+1 damage to robots per level",
    "每级对机器人伤害 +1"
  ],
  [
    "+1 зелье в начале забега за уровень",
    "+1 starting potion per level",
    "每级开局药水 +1"
  ],
  [
    "Болты выдаются после победы над боссами.",
    "Earn bolts by defeating bosses.",
    "击败首领可获得螺栓。"
  ],
  [
    "Максимальный уровень или недостаточно болтов.",
    "Maximum level reached or not enough bolts.",
    "已达最高等级或螺栓不足。"
  ],
  [
    "Не удалось сохранить покупку. Попробуйте ещё раз.",
    "Could not save purchase. Try again.",
    "无法保存购买，请重试。"
  ],
  [
    "Куплено:",
    "Purchased:",
    "已购买："
  ],
  [
    "Действует в бесконечном режиме.",
    "Applies in endless mode.",
    "在无尽模式中生效。"
  ],
  [
    "КУПИТЬ",
    "BUY",
    "购买"
  ],
  [
    "МАКС.",
    "MAX.",
    "最高"
  ],
  [
    "В МЕНЮ",
    "MENU",
    "返回菜单"
  ],
  [
    "НАЗАД",
    "BACK",
    "返回"
  ],
  [
    "ЕЩЁ РАЗ",
    "RETRY",
    "重试"
  ],
  [
    "ЗАБЕГ ЗАВЕРШЁН",
    "RUN OVER",
    "挑战结束"
  ],
  [
    "РЕКОРД",
    "BEST",
    "纪录"
  ],
  [
    "УЧАСТОК",
    "AREA",
    "区域"
  ],
  [
    "СЛЕДУЮЩИЙ БОСС",
    "NEXT BOSS",
    "下一个首领"
  ],
  [
    "БЕСКОНЕЧНЫЙ МАРШРУТ",
    "ENDLESS ROUTE",
    "无尽路线"
  ],
  [
    "МАРШРУТ СОЗДАЁТСЯ СЛУЧАЙНО. КОСНИСЬ, ЧТОБЫ ЗАКРЫТЬ.",
    "ROUTE IS RANDOM. TAP TO CLOSE.",
    "路线随机生成。点击关闭。"
  ],
  [
    "КИБЕР-СПИНА",
    "CYBER BACK",
    "机械背部"
  ],
  [
    "КИБЕР-ГЛАЗА",
    "CYBER EYES",
    "机械眼"
  ],
  [
    "КИБЕР-НОГИ",
    "CYBER LEGS",
    "机械腿"
  ],
  [
    "КИБЕР-РУКА",
    "CYBER ARM",
    "机械手臂"
  ],
  [
    "КИБЕР-ШЕЯ",
    "CYBER NECK",
    "机械颈部"
  ],
  [
    "КИБЕР-ЗРЕНИЕ: 30 СЕКУНД",
    "CYBER VISION: 30 SECONDS",
    "机械视觉：30秒"
  ],
  [
    "СЕКУНД",
    "SECONDS",
    "秒"
  ],
  [
    "ДЕТАЛИ",
    "PARTS",
    "零件"
  ],
  [
    "МОДУЛИ",
    "MODULES",
    "模块"
  ],
  [
    "ЗЕЛЬЯ",
    "POTIONS",
    "药水"
  ],
  [
    "РЕМКОМПЛЕКТЫ",
    "REPAIR KITS",
    "修理包"
  ],
  [
    "ГЛАВА ЗАВЕРШЕНА",
    "CHAPTER COMPLETE",
    "章节完成"
  ],
  [
    "ПРЕОБРАЖЕНИЕ",
    "TRANSFORMATION",
    "改造"
  ],
  [
    "СВЯЗЬ С МОДУЛЕМ",
    "MODULE CONNECTION",
    "模块连接"
  ],
  [
    "ЭПИЛОГ",
    "EPILOGUE",
    "尾声"
  ],
  [
    "ЦЕНА ВЫЖИВАНИЯ",
    "THE PRICE OF SURVIVAL",
    "生存的代价"
  ],
  [
    "ДРУГОЕ ЗРЕНИЕ",
    "A DIFFERENT SIGHT",
    "全新的视野"
  ],
  [
    "СТАЛЬНОЙ ШАГ",
    "STEEL STEP",
    "钢铁脚步"
  ],
  [
    "ПОД КОЖЕЙ",
    "BENEATH THE SKIN",
    "皮肤之下"
  ],
  [
    "ПОСЛЕДНИЙ УДАР",
    "THE FINAL STRIKE",
    "最后一击"
  ],
  [
    "Паук повержен, но его реактор ещё пульсирует.",
    "The spider is down, but its reactor still pulses.",
    "蜘蛛倒下了，但它的反应堆仍在跳动。"
  ],
  [
    "Защитный каркас уцелел. Я могу его использовать.",
    "The protective frame survived. I can use it.",
    "防护框架完好无损，我可以利用它。"
  ],
  [
    "Провода стягиваются на спине; по позвоночнику проходит разряд.",
    "Wires tighten on my back; a charge runs down my spine.",
    "电线收紧背部，一股电流沿脊柱流过。"
  ],
  [
    "Теперь я могу выпустить этот заряд импульсом.",
    "Now I can release that charge as a pulse.",
    "现在我可以用脉冲释放电荷。"
  ],
  [
    "За дверью темно. Даже аварийные лампы погасли.",
    "It is dark beyond the door. Even the emergency lights are out.",
    "门后漆黑一片，连应急灯都熄灭了。"
  ],
  [
    "В голове стража сохранился оптический модуль.",
    "An optical module survived inside the guard's head.",
    "守卫头部的光学模块还完好。"
  ],
  [
    "На миг глаза обжигает холодная вспышка.",
    "A cold flash burns my eyes for a moment.",
    "冰冷的闪光瞬间灼烧了我的双眼。"
  ],
  [
    "В темноте проступают стены. И то, что прячется за ними.",
    "Walls emerge from the darkness. And what hides behind them.",
    "墙壁从黑暗中浮现，还有藏在后面的东西。"
  ],
  [
    "Дорога оборвалась над глубокой шахтой.",
    "The path ends above a deep shaft.",
    "道路在深井上方中断了。"
  ],
  [
    "Приводы стража ещё выдержат один прыжок. Мой.",
    "The guard's drives can take one more jump. Mine.",
    "守卫的驱动器还能再跳一次。由我来跳。"
  ],
  [
    "Металл срастается с костями под гул старых машин.",
    "Metal joins bone to the hum of old machines.",
    "在旧机器的轰鸣声中，金属与骨骼融为一体。"
  ],
  [
    "Я отталкиваюсь — и земля остаётся далеко внизу.",
    "I push off, leaving the ground far below.",
    "我纵身一跃，大地远远落在下方。"
  ],
  [
    "Свод обрушился. Моя рука зажата под камнем.",
    "The ceiling collapsed. My arm is trapped under stone.",
    "穹顶坍塌了，我的手臂被压在石头下。"
  ],
  [
    "Силовой привод стража ещё работает. Времени почти нет.",
    "The guard's power drive still works. Time is running out.",
    "守卫的动力装置还能运转，但时间不多了。"
  ],
  [
    "Боль пронзает плечо, когда провода находят нервы.",
    "Pain shoots through my shoulder as wires find nerves.",
    "电线接入神经时，疼痛贯穿肩膀。"
  ],
  [
    "Металл тяжёлый. Но пальцы снова слушаются меня.",
    "The metal is heavy. But my fingers move again.",
    "金属很沉，但我的手指又能动了。"
  ],
  [
    "Ворота рядом, но последний страж снова поднимается.",
    "The gate is close, but the last guard rises again.",
    "出口近在眼前，但最后的守卫再次站起。"
  ],
  [
    "Его нервный усилитель может опередить удар.",
    "Its neural amplifier can anticipate a strike.",
    "它的神经增强器可以预判攻击。"
  ],
  [
    "Провода касаются шеи. Мир замирает на миг.",
    "Wires touch my neck. The world freezes for a moment.",
    "电线触及颈部，世界仿佛瞬间静止。"
  ],
  [
    "Ещё один бой. А потом я выйду отсюда сам.",
    "One more fight. Then I will walk out myself.",
    "再战一场，然后我会亲自走出去。"
  ],
  [
    "Дождь холодит лицо, когда я выхожу наружу.",
    "Rain cools my face as I step outside.",
    "走出工厂时，雨水冰凉地落在脸上。"
  ],
  [
    "В луже я вижу сталь, шрамы... и себя.",
    "In the puddle I see steel, scars... and myself.",
    "水洼里映出钢铁、伤痕……还有我自己。"
  ],
  [
    "Я выжил. Теперь нужно узнать, что осталось снаружи.",
    "I survived. Now I must see what remains outside.",
    "我活下来了，现在要看看外面还剩下什么。"
  ],
  [
    "ЯЗЫК / LANGUAGE",
    "LANGUAGE",
    "语言"
  ],
  [
    "ВЫЖИВШИЙ",
    "SURVIVOR",
    "幸存者"
  ],
  [
    "после первого стража",
    "after the first guardian",
    "第一位守卫之后"
  ],
  [
    "печи остановлены",
    "the furnaces have stopped",
    "熔炉已停止"
  ],
  [
    "аварийный свет погас",
    "emergency lights have failed",
    "应急灯熄灭"
  ],
  [
    "за линией обрушения",
    "beyond the collapse",
    "坍塌线之后"
  ],
  [
    "тишина после боя",
    "silence after battle",
    "战斗后的寂静"
  ],
  [
    "Модуль",
    "Module",
    "模块"
  ],
  [
    "импульсный каркас",
    "pulse frame",
    "脉冲骨架"
  ],
  [
    "оптический имплант",
    "optical implant",
    "光学植入体"
  ],
  [
    "усиленные ноги",
    "reinforced legs",
    "强化双腿"
  ],
  [
    "силовой манипулятор",
    "power arm",
    "动力机械臂"
  ],
  [
    "кибер-шея",
    "cyber neck",
    "机械颈部"
  ],
  [
    "Синхронизация реактора",
    "Reactor synchronization",
    "反应堆同步"
  ],
  [
    "Кибер-спина подключена",
    "Cyber back connected",
    "机械背部已连接"
  ],
  [
    "Сопряжение оптического нерва",
    "Optic nerve connection",
    "视神经连接"
  ],
  [
    "Оптика активна",
    "Optics active",
    "光学系统已激活"
  ],
  [
    "Калибровка суставов и равновесия",
    "Calibrating joints and balance",
    "正在校准关节和平衡"
  ],
  [
    "Приводы ног готовы",
    "Leg drives ready",
    "腿部驱动器就绪"
  ],
  [
    "Синхронизация нервного интерфейса",
    "Neural interface synchronization",
    "神经接口同步"
  ],
  [
    "Кибер-рука подключена",
    "Cyber arm connected",
    "机械手臂已连接"
  ],
  [
    "Синхронизация нервной системы",
    "Nervous system synchronization",
    "神经系统同步"
  ],
  [
    "Реакция ускорена",
    "Reaction accelerated",
    "反应已加速"
  ],
  [
    "Бронежук",
    "Armored beetle",
    "装甲甲虫"
  ],
  [
    "Механический паук",
    "Mechanical spider",
    "机械蜘蛛"
  ],
  [
    "Электродрон",
    "Electric drone",
    "电击无人机"
  ],
  [
    "Робот-охранник",
    "Guard robot",
    "守卫机器人"
  ],
  [
    "Бронетаран",
    "Armored ram",
    "装甲冲撞机"
  ],
  [
    "Протокол защиты",
    "Defense protocol",
    "防御协议"
  ],
  [
    "Дозорный",
    "Sentinel",
    "哨兵"
  ],
  [
    "Страж с электропосохом",
    "Electric-staff guardian",
    "电杖守卫"
  ],
  [
    "Паук",
    "Spider",
    "蜘蛛"
  ],
  [
    "Бронетаран",
    "Armored ram",
    "装甲冲撞机"
  ],
  [
    "Гуманоид",
    "Humanoid",
    "人形机器人"
  ],
  [
    "Дрон",
    "Drone",
    "无人机"
  ],
  [
    "Жук",
    "Beetle",
    "甲虫"
  ],
  [
    "Змея",
    "Serpent",
    "蛇"
  ],
  [
    "Мина",
    "Mine",
    "地雷"
  ],
  [
    "МИНА",
    "MINE",
    "地雷"
  ],
  [
    "Тесла-шар",
    "Tesla orb",
    "特斯拉球"
  ],
  [
    "Снайпер",
    "Sniper",
    "狙击手"
  ],
  [
    "Патрульный",
    "Patroller",
    "巡逻机器人"
  ],
  [
    "Ракетчик",
    "Rocketeer",
    "火箭兵"
  ],
  [
    "Огнемётчик",
    "Flamethrower",
    "火焰兵"
  ],
  [
    "Крио-дрон",
    "Cryo drone",
    "冷冻无人机"
  ],
  [
    "Кислотник",
    "Acid robot",
    "酸液机器人"
  ],
  [
    "Бурильщик",
    "Driller",
    "钻探机"
  ],
  [
    "Механическая гончая",
    "Mechanical hound",
    "机械猎犬"
  ],
  [
    "Механическая оса",
    "Mechanical wasp",
    "机械黄蜂"
  ],
  [
    "Паук-охотник",
    "Hunter spider",
    "猎手蜘蛛"
  ],
  [
    "Паук-резак",
    "Cutter spider",
    "切割蜘蛛"
  ],
  [
    "Плазменный жук",
    "Plasma beetle",
    "等离子甲虫"
  ],
  [
    "Стальной богомол",
    "Steel mantis",
    "钢铁螳螂"
  ],
  [
    "Стальной волк",
    "Steel wolf",
    "钢铁狼"
  ],
  [
    "Штормовой дрон",
    "Storm drone",
    "风暴无人机"
  ],
  [
    "Штурмовой дрон",
    "Assault drone",
    "突击无人机"
  ],
  [
    "Щитоносец",
    "Shield bearer",
    "持盾机器人"
  ],
  [
    "Быстрый клинок, выходящий из кибер-руки.",
    "A fast blade emerging from the cyber arm.",
    "从机械手臂伸出的快速刀刃。"
  ],
  [
    "Медленный тяжёлый удар с широким замахом.",
    "A slow, heavy blow with a wide swing.",
    "范围广、速度慢的重击。"
  ],
  [
    "Близкая дистанция и быстрая серия ударов.",
    "Close range and a rapid series of punches.",
    "近距离快速连续出拳。"
  ],
  [
    "Диск притягивает врагов и усиливает попадание за каждого.",
    "The disc pulls enemies in and increases damage for each one.",
    "飞盘吸引敌人，每吸引一名敌人增加伤害。"
  ],
  [
    "Мощный завершающий удар вблизи.",
    "A powerful close-range finishing blow.",
    "强力近距离终结一击。"
  ],
  [
    "Удар по противникам вокруг героя.",
    "Strike enemies around the hero.",
    "攻击英雄周围的敌人。"
  ],
  [
    "Сфокусированный удар перед героем.",
    "A focused strike in front of the hero.",
    "集中攻击英雄前方。"
  ],
  [
    "Заряженный бросок летит дальше и сильнее.",
    "A charged throw travels farther and hits harder.",
    "蓄力投掷飞得更远，伤害更高。"
  ],
  [
    "РЕЖУЩИЕ ЛУЧИ",
    "CUTTING BEAMS",
    "切割光束"
  ],
  [
    "ПРОРЫВ ТРУБ",
    "PIPE RUPTURE",
    "管道破裂"
  ],
  [
    "СЕТЬ ПАУКА",
    "SPIDER WEB",
    "蜘蛛网"
  ],
  [
    "ОПАСНАЯ ЗОНА",
    "DANGER ZONE",
    "危险区域"
  ],
  [
    "УДАРНАЯ ВОЛНА",
    "SHOCKWAVE",
    "冲击波"
  ],
  [
    "ПРОХОД ОТКРЫТ",
    "PASSAGE OPEN",
    "通道已开启"
  ],
  [
    "ОТКРЫТО",
    "UNLOCKED",
    "已解锁"
  ],
  [
    "ЗЕЛЁНЫЙ — ЗАЧИЩЕНО",
    "GREEN — CLEARED",
    "绿色 — 已清理"
  ],
  [
    "ОРАНЖЕВЫЙ — БОСС",
    "ORANGE — BOSS",
    "橙色 — 首领"
  ],
  [
    "ВЫ ЗДЕСЬ",
    "YOU ARE HERE",
    "你在这里"
  ],
  [
    "СОЗДАТЕЛИ",
    "CREDITS",
    "制作人员"
  ],
  [
    "ИГРОВОЙ ПРОТОТИП",
    "GAME PROTOTYPE",
    "游戏原型"
  ],
  [
    "НАХОДКА",
    "DISCOVERY",
    "发现"
  ],
  [
    "УСТАНОВКА",
    "INSTALLING",
    "安装中"
  ],
  [
    "УСТАНОВЛЕНО",
    "INSTALLED",
    "已安装"
  ],
  [
    "СПЕЦПРИЁМ ПЕРЕЗАРЯЖАЕТСЯ",
    "SPECIAL RECHARGING",
    "特殊技能冷却中"
  ],
  [
    "5 ДЕТАЛЕЙ: +1 РЕМОНТ",
    "5 PARTS: +1 REPAIR",
    "5个零件：修理 +1"
  ],
  [
    "СЕРИЯ ДЕТАЛЕЙ: +10 HP",
    "PARTS COMBO: +10 HP",
    "零件连击：生命 +10"
  ],
  [
    "НОВАЯ ЖИЗНЬ",
    "A NEW LIFE",
    "新生"
  ],
  [
    "ПОСЛЕ БОЯ",
    "AFTER THE FIGHT",
    "战斗之后"
  ],
  [
    "ПО ТУ СТОРОНУ ВОРОТ",
    "BEYOND THE GATE",
    "大门之外"
  ],
  [
    "ПУТЬ НАРУЖУ",
    "THE WAY OUT",
    "通往外面的路"
  ],
  [
    "ЧЕЛОВЕК ВНУТРИ",
    "THE HUMAN WITHIN",
    "内心的人"
  ],
  [
    "ТИШИНА",
    "SILENCE",
    "寂静"
  ],
  [
    "АКТИВНА — ФИНАЛЬНАЯ ФАЗА",
    "ACTIVE — FINAL PHASE",
    "已激活 — 最终阶段"
  ],
  [
    "рассвет",
    "dawn",
    "黎明"
  ],
  [
    "Задний двор",
    "Back yard",
    "后院"
  ],
  [
    "БОКОВОЙ ПРОХОД: ИССЛЕДУЙТЕ КОМПЛЕКС",
    "SIDE PASSAGE: EXPLORE THE FACILITY",
    "侧通道：探索设施"
  ],
  [
    "Богомол",
    "Mantis",
    "螳螂"
  ],
  [
    "Бронированный жук",
    "Armored beetle",
    "装甲甲虫"
  ],
  [
    "Кибер-кулаки",
    "Cyber fists",
    "机械拳套"
  ],
  [
    "Клинок руки",
    "Arm blade",
    "手臂刀刃"
  ],
  [
    "Лазерный дозор",
    "Laser sentinel",
    "激光哨兵"
  ],
  [
    "Магнитный диск",
    "Magnetic disc",
    "磁力飞盘"
  ],
  [
    "Магнитный клещ",
    "Magnetic clamp",
    "磁力钳"
  ],
  [
    "Машины смолкли. За воротами слышен ветер.",
    "The machines have fallen silent. Wind blows beyond the gate.",
    "机器安静下来，门外传来风声。"
  ],
  [
    "Осадный жук",
    "Siege beetle",
    "攻城甲虫"
  ],
  [
    "Пронзающий выпад",
    "Piercing thrust",
    "穿刺突击"
  ],
  [
    "Робот-собака",
    "Robot dog",
    "机器狗"
  ],
  [
    "СТРАЖ: УКЛОНЯЙСЯ ОТ ПРЕДУПРЕЖДЕНИЙ",
    "GUARDIAN: DODGE THE WARNINGS",
    "守卫：躲避警示区域"
  ],
  [
    "Сапёр",
    "Sapper",
    "工兵"
  ],
  [
    "Серия приводов",
    "Drive combo",
    "驱动连击"
  ],
  [
    "Скат",
    "Ray",
    "鳐鱼"
  ],
  [
    "Сотрясение",
    "Concussion",
    "震击"
  ],
  [
    "Теневой робот",
    "Shadow robot",
    "暗影机器人"
  ],
  [
    "Ударный молот",
    "Impact hammer",
    "冲击锤"
  ],
  [
    "Усиленный бросок",
    "Charged throw",
    "强化投掷"
  ],
  [
    "ЩИТ",
    "SHIELD",
    "护盾"
  ],
  [
    " С",
    " S",
    " 秒"
  ],
  [
    "ИМПЛАНТЫ",
    "IMPLANTS",
    "植入体"
  ],
  [
    "УСИЛЕНИЯ",
    "UPGRADES",
    "强化"
  ],
  [
    "СПЕЦНАБОР",
    "SPECIAL PACK",
    "特殊礼包"
  ],
  [
    "БОЛТЫ ВЫДАЮТСЯ ПОСЛЕ ПОБЕДЫ НАД БОССАМИ",
    "EARN BOLTS BY DEFEATING BOSSES",
    "击败首领可获得螺栓"
  ],
  [
    "ПОКУПКА СОХРАНЕНА",
    "PURCHASE SAVED",
    "购买已保存"
  ],
  [
    "НЕ УДАЛОСЬ СОХРАНИТЬ ПОКУПКУ",
    "COULD NOT SAVE PURCHASE",
    "无法保存购买"
  ],
  [
    "УЖЕ КУПЛЕНО ИЛИ НЕДОСТАТОЧНО БОЛТОВ",
    "ALREADY OWNED OR NOT ENOUGH BOLTS",
    "已购买或螺栓不足"
  ],
  [
    "МАКСИМАЛЬНЫЙ УРОВЕНЬ ИЛИ НЕДОСТАТОЧНО БОЛТОВ",
    "MAX LEVEL OR NOT ENOUGH BOLTS",
    "已达最高等级或螺栓不足"
  ],
  [
    "КУПЛЕНО",
    "OWNED",
    "已购买"
  ],
  [
    "УЛУЧШИТЬ",
    "UPGRADE",
    "升级"
  ],
  [
    "ГАЕЧНЫЙ КЛЮЧ ДОСТУПЕН БЕСПЛАТНО",
    "THE WRENCH IS FREE",
    "扳手免费使用"
  ],
  [
    "БЫСТРЫЙ УДАР",
    "QUICK STRIKE",
    "快速攻击"
  ],
  [
    "МОЩНЫЙ УДАР",
    "POWERFUL STRIKE",
    "强力攻击"
  ],
  [
    "СЕРИЯ УДАРОВ",
    "PUNCH COMBO",
    "连续攻击"
  ],
  [
    "ПРИТЯГИВАЕТ ВРАГОВ",
    "PULLS ENEMIES",
    "吸引敌人"
  ],
  [
    "ИМПУЛЬС: -0,5 С ПЕРЕЗАРЯДКИ",
    "PULSE: -0.5 S COOLDOWN",
    "脉冲冷却减少0.5秒"
  ],
  [
    "ЗРЕНИЕ: +5 СЕКУНД",
    "VISION: +5 SECONDS",
    "视觉延长5秒"
  ],
  [
    "РЫВОК: -0,15 С ПЕРЕЗАРЯДКИ",
    "DASH: -0.15 S COOLDOWN",
    "冲刺冷却减少0.15秒"
  ],
  [
    "ЗАРЯЖЕННЫЙ УДАР: +1 УРОН",
    "CHARGED ATTACK: +1 DAMAGE",
    "蓄力攻击伤害加1"
  ],
  [
    "КРИТ ЗАРЯДА КЛЮЧА: +5%",
    "CHARGED WRENCH CRIT: +5%",
    "扳手蓄力暴击加5%"
  ],
  [
    "+20 К МАКСИМУМУ ЗДОРОВЬЯ",
    "+20 MAX HEALTH",
    "生命上限加20"
  ],
  [
    "+1 К УРОНУ ПО РОБОТАМ",
    "+1 DAMAGE TO ROBOTS",
    "对机器人伤害加1"
  ],
  [
    "+1 ЗЕЛЬЕ В НАЧАЛЕ ЗАБЕГА",
    "+1 POTION AT START",
    "开局药水加1"
  ],
  [
    "ИМПУЛЬС: +10% РАДИУС, +25% УРОН",
    "PULSE: +10% RANGE, +25% DAMAGE",
    "脉冲：范围加10%，伤害加25%"
  ],
  [
    "ЗДОРОВЬЕ +25 И ЭНЕРГИЯ +50",
    "HEALTH +25 AND ENERGY +50",
    "生命加25，能量加50"
  ],
  [
    "РЫВОК БЫСТРЕЕ; УР. 3: 20 УРОН",
    "FASTER DASH; LV. 3: 20 DAMAGE",
    "冲刺更快；三级造成20伤害"
  ],
  [
    "УРОН ОРУЖИЯ +25%",
    "WEAPON DAMAGE +25%",
    "武器伤害加25%"
  ],
  [
    "КРИТ: +20% ШАНС И +20% УРОН",
    "CRIT: +20% CHANCE AND +20% DAMAGE",
    "暴击率加20%，暴击伤害加20%"
  ],
  [
    "ИМПЛАНТЫ РАБОТАЮТ В ОБОИХ РЕЖИМАХ",
    "IMPLANTS WORK IN BOTH MODES",
    "植入体在两种模式均生效"
  ],
  [
    "УСИЛЕНИЯ — В БЕСКОНЕЧНОМ РЕЖИМЕ",
    "UPGRADES — ENDLESS MODE",
    "强化仅在无尽模式生效"
  ],
  [
    "КРИТИЧЕСКИЙ УДАР",
    "CRITICAL HIT",
    "暴击"
  ],
  [
    "ВОЛК: УКЛОНЯЙСЯ ОТ ТАРАНА",
    "WOLF: DODGE THE CHARGE",
    "狼：躲避冲撞"
  ],
  [
    "НАЖМИ ПРЫЖОК, ЧТОБЫ ОСВОБОДИТЬСЯ",
    "PRESS JUMP TO BREAK FREE",
    "按跳跃挣脱"
  ],
  [
    "СКОРПИОН: БЕРЕГИСЬ КОРОБОК",
    "SCORPION: WATCH FOR BOXES",
    "蝎子：小心箱子"
  ],
  [
    "ДЕРЖИ БЛОК ИЛИ ИСПОЛЬЗУЙ РЫВОК",
    "HOLD BLOCK OR DASH",
    "按住格挡或冲刺"
  ],
  [
    "МЕДВЕДЬ: ТРИ УДАРА ЛАПОЙ",
    "BEAR: THREE PAW STRIKES",
    "熊：三次爪击"
  ],
  [
    "ПРЫГАЙ ЧЕРЕЗ ВОЛНУ",
    "JUMP OVER THE WAVE",
    "跳过冲击波"
  ],
  [
    "ДРАКОН: СЛЕДИ ЗА СНАРЯДАМИ",
    "DRAGON: WATCH THE PROJECTILES",
    "龙：小心投射物"
  ],
  [
    "ОЛЕНЬ ОГЛУШЁН: АТАКУЙ!",
    "STAG STUNNED: ATTACK!",
    "雄鹿眩晕：进攻！"
  ],
  [
    "УДАРЫ О СТЕНУ",
    "WALL IMPACTS",
    "撞墙次数"
  ],
  [
    "КОМНАТА ОТДЫХА: +35 ЗДОРОВЬЯ",
    "REST ROOM: +35 HEALTH",
    "休息室：生命加35"
  ],
  [
    "ТАЙНИК: +5 БОЛТОВ",
    "SECRET CACHE: +5 BOLTS",
    "秘密储物处：螺栓加5"
  ],
  [
    "КОСНИСЬ КОМНАТЫ — МЕТКА  •  TAB — ЗАКРЫТЬ",
    "TAP ROOM TO MARK  •  TAB TO CLOSE",
    "点击房间添加标记 • TAB关闭"
  ],
  [
    "УПРАВЛЕНИЕ  •  РАЗМЕР И РАСПОЛОЖЕНИЕ",
    "CONTROLS: SIZE AND POSITION",
    "控制：大小和位置"
  ],
  [
    "ПЕРЕТАЩИ КНОПКИ ПАЛЬЦЕМ",
    "DRAG BUTTONS WITH YOUR FINGER",
    "用手指拖动按钮"
  ],
  [
    "МЕНЬШЕ",
    "SMALLER",
    "缩小"
  ],
  [
    "РАЗМЕР",
    "SIZE",
    "大小"
  ],
  [
    "ГОТОВО",
    "DONE",
    "完成"
  ],
  [
    "ХОД",
    "MOVE",
    "移动"
  ],
  [
    "ТЯЖЁЛЫЙ ЛЮК: НУЖНА КИБЕР-РУКА",
    "HEAVY HATCH: CYBER ARM REQUIRED",
    "重型舱门：需要机械手臂"
  ]
]

--!strict
local LocaleExtra = if script then require(script.Parent.LocaleExtra) else require("./LocaleExtra")
local LocalePack = {}
local languages = string.split("en es pt fr de it ru ja ko zh id tr", " ")
local labels: { [string]: { string } } = {}
-- Each line follows the language order above.
local data = [[
title|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!|Grow a Brainrot Egg!
coins|COINS|MONEDAS|MOEDAS|PIÈCES|MÜNZEN|MONETE|МОНЕТЫ|コイン|코인|金币|KOIN|ALTIN
cps|/s|/s|/s|/s|/s|/s|/с|/秒|/초|/秒|/dtk|/sn
rebirth|REBIRTH|REBIRTH|RENASCER|RENAISSANCE|NEUSTART|RINASCITA|ПЕРЕРОЖДЕНИЕ|転生|환생|重生|LAHIR LAGI|YENİDEN DOĞ
tools|TOOLS|PICOS|PICARETAS|OUTILS|WERKZEUG|ATTREZZI|КИРКИ|道具|도구|工具|ALAT|ALETLER
eggs|EGGS|HUEVOS|OVOS|ŒUFS|EIER|UOVA|ЯЙЦА|タマゴ|알|蛋|TELUR|YUMURTA
collection|BOOK|LIBRO|LIVRO|LIVRE|BUCH|LIBRO|КНИГА|図鑑|도감|图鉴|BUKU|KİTAP
avatars|AVATARS|AVATARES|AVATARES|AVATARS|AVATARE|AVATAR|АВАТАРЫ|アバター|아바타|虚拟形象|AVATAR|AVATAR
store|STORE|TIENDA|LOJA|BOUTIQUE|SHOP|NEGOZIO|МАГАЗИН|ショップ|상점|商店|TOKO|MAĞAZA
rewards|REWARDS|PREMIOS|PRÊMIOS|CADEAUX|PREISE|PREMI|ПРИЗЫ|報酬|보상|奖励|HADIAH|ÖDÜLLER
buy|BUY|COMPRAR|COMPRAR|ACHETER|KAUFEN|COMPRA|КУПИТЬ|購入|구매|购买|BELI|SATIN AL
owned|EQUIPPED|EQUIPADO|EQUIPADO|ÉQUIPÉ|ANGELEGT|IN USO|НАДЕТО|装備中|장착 중|已装备|DIPAKAI|KUŞANILDI
equip|EQUIP|EQUIPAR|EQUIPAR|ÉQUIPER|ANLEGEN|EQUIPAGGIA|НАДЕТЬ|装備|장착|装备|PAKAI|KUŞAN
hatch|HATCH|ABRIR|ABRIR|ÉCLORE|ÖFFNEN|SCHIUDI|ОТКРЫТЬ|ふ化|부화|孵化|TETASKAN|ÇATLAT
claim|CLAIM|RECLAMAR|RESGATAR|RÉCUPÉRER|ABHOLEN|RISCATTA|ЗАБРАТЬ|受け取る|받기|领取|KLAIM|AL
spin_now|SPIN WHEEL|GIRAR RULETA|GIRAR ROLETA|TOURNER LA ROUE|RAD DREHEN|GIRA LA RUOTA|КРУТИТЬ КОЛЕСО|ルーレットを回す|룰렛 돌리기|转动转盘|PUTAR RODA|ÇARKI ÇEVİR
boss_title|MEGA METEOR BOSS|MEGAMETEORITO JEFE|CHEFE MEGAMETEORO|BOSS MÉGAMÉTÉORE|MEGAMETEOR-BOSS|BOSS MEGAMETEORA|БОСС-МЕГАМЕТЕОР|巨大隕石ボス|거대 운석 보스|巨型陨石首领|BOS MEGA METEOR|DEV METEOR BOSS
boss_soon|Boss in|Jefe en|Chefe em|Boss dans|Boss in|Boss tra|Босс через|ボス出現まで|보스 출현까지|首领倒计时|Bos dalam|Boss geliyor
need_coins|NEED MORE COINS?|TE FALTAN MONEDAS?|FALTAM MOEDAS?|BESOIN DE PIÈCES ?|MÜNZEN NÖTIG?|SERVONO MONETE?|МАЛО МОНЕТ?|コインが足りない？|코인이 부족한가요?|金币不够？|KURANG KOIN?|ALTIN MI LAZIM?
robux_fast|BUY NOW WITH ROBUX|COMPRAR CON ROBUX|COMPRAR COM ROBUX|ACHETER EN ROBUX|MIT ROBUX KAUFEN|COMPRA CON ROBUX|КУПИТЬ ЗА ROBUX|Robuxで購入|Robux로 구매|用 Robux 购买|BELI DENGAN ROBUX|ROBUX İLE AL
tutorial_1|1. Hit a glowing meteor!|1. Golpea un meteorito brillante!|1. Acerte um meteoro brilhante!|1. Frappe un météore brillant !|1. Triff einen leuchtenden Meteor!|1. Colpisci una meteora luminosa!|1. Ударь по сияющему метеору!|1. 光る隕石をたたこう！|1. 빛나는 운석을 치세요!|1. 敲击发光的陨石！|1. Pukul meteor bercahaya!|1. Parlayan bir meteora vur!
tutorial_2|2. Buy & hatch a Brainrot Egg!|2. Compra y abre un Huevo Brainrot!|2. Compre e abra um Ovo Brainrot!|2. Achète et ouvre un œuf Brainrot !|2. Kaufe und öffne ein Brainrot-Ei!|2. Compra e schiudi un uovo Brainrot!|2. Купи и открой яйцо Brainrot!|2. Brainrotのタマゴを買ってふ化させよう！|2. Brainrot 알을 사서 부화시키세요!|2. 购买并孵化 Brainrot 蛋！|2. Beli dan tetaskan telur Brainrot!|2. Bir Brainrot yumurtası al ve çatlat!
tutorial_3|3. Watch coins grow every second!|3. Mira crecer tus monedas/s!|3. Ganhe moedas por segundo!|3. Gagne des pièces chaque seconde !|3. Verdiene jede Sekunde Münzen!|3. Guadagna monete ogni secondo!|3. Получай монеты каждую секунду!|3. 毎秒コインが増えるよ！|3. 매초 코인이 늘어나요!|3. 每秒都能获得金币！|3. Dapatkan koin setiap detik!|3. Her saniye altın kazan!
egg_meteor|Meteor Egg|Huevo Meteorito|Ovo de Meteoro|Œuf météore|Meteorei|Uovo meteora|Метеорное яйцо|隕石のタマゴ|운석 알|陨石蛋|Telur Meteor|Meteor Yumurtası
egg_crystal|Crystal Egg|Huevo Cristal|Ovo de Cristal|Œuf cristal|Kristallei|Uovo di cristallo|Кристальное яйцо|水晶のタマゴ|수정 알|水晶蛋|Telur Kristal|Kristal Yumurta
egg_neon|Neon Egg|Huevo Neon|Ovo Neon|Œuf néon|Neonei|Uovo neon|Неоновое яйцо|ネオンのタマゴ|네온 알|霓虹蛋|Telur Neon|Neon Yumurta
egg_galaxy|Galaxy Egg|Huevo Galaxia|Ovo Galáctico|Œuf galaxie|Galaxieei|Uovo galattico|Галактическое яйцо|銀河のタマゴ|은하 알|银河蛋|Telur Galaksi|Galaksi Yumurtası
egg_glitch|Secret Glitch Egg|Huevo Glitch Secreto|Ovo Glitch Secreto|Œuf Glitch secret|Geheimes Glitch-Ei|Uovo Glitch segreto|Тайное глитч-яйцо|秘密のグリッチタマゴ|비밀 글리치 알|秘密故障蛋|Telur Glitch Rahasia|Gizli Glitch Yumurtası
tool_wood|Wooden Bat|Bate de Madera|Taco de Madeira|Batte en bois|Holzschläger|Mazza di legno|Деревянная бита|木のバット|나무 방망이|木棒|Pemukul Kayu|Ahşap Sopa
tool_stone|Stone Mallet|Mazo de Piedra|Marreta de Pedra|Maillet en pierre|Steinhammer|Maglio di pietra|Каменный молот|石のハンマー|돌망치|石锤|Palu Batu|Taş Tokmak
tool_crystal|Crystal Pick|Pico de Cristal|Picareta de Cristal|Pioche de cristal|Kristallhacke|Piccone di cristallo|Кристальная кирка|水晶のつるはし|수정 곡괭이|水晶镐|Beliung Kristal|Kristal Kazma
tool_gold|Gold Breaker|Rompe Oro|Quebra-Ouro|Brise-or|Goldbrecher|Spaccaoro|Крушитель золота|黄金ブレイカー|황금 분쇄기|黄金破碎锤|Penghancur Emas|Altın Kırıcı
tool_neon|Neon Hammer|Martillo Neon|Martelo Neon|Marteau néon|Neonhammer|Martello neon|Неоновый молот|ネオンハンマー|네온 망치|霓虹锤|Palu Neon|Neon Çekiç
tool_rainbow|Rainbow Smasher|Aplastador Arcoiris|Esmagador Arco-Íris|Broyeur arc-en-ciel|Regenbogenstampfer|Schiaccia-arcobaleno|Радужный крушитель|虹のスマッシャー|무지개 파괴자|彩虹粉碎锤|Penghancur Pelangi|Gökkuşağı Ezici
tool_galaxy|Galaxy Blade|Hoja Galaxia|Lâmina Galáctica|Lame galactique|Galaxieklinge|Lama galattica|Клинок галактики|銀河の剣|은하의 검|银河之刃|Pedang Galaksi|Galaksi Kılıcı
tool_glitch|Glitch Crusher|Triturador Glitch|Triturador Glitch|Concasseur Glitch|Glitch-Brecher|Frantumatore Glitch|Глитч-дробилка|グリッチクラッシャー|글리치 분쇄기|故障粉碎机|Penghancur Glitch|Glitch Ezici
climate_clear|Clear Sky|Cielo Despejado|Céu limpo|Ciel dégagé|Klarer Himmel|Cielo sereno|Ясное небо|快晴|맑은 하늘|晴空|Langit Cerah|Açık Hava
climate_gold|Gold Rain|Lluvia de Oro|Chuva de ouro|Pluie d’or|Goldregen|Pioggia d’oro|Золотой дождь|黄金の雨|황금비|黄金雨|Hujan Emas|Altın Yağmuru
climate_neon|Neon Storm|Tormenta Neon|Tempestade neon|Orage néon|Neonsturm|Tempesta neon|Неоновая буря|ネオンの嵐|네온 폭풍|霓虹风暴|Badai Neon|Neon Fırtınası
climate_galaxy|Galaxy Eclipse|Eclipse Galaxia|Eclipse galáctico|Éclipse galactique|Galaktische Finsternis|Eclissi galattica|Затмение галактики|銀河の蝕|은하 일식|银河日食|Gerhana Galaksi|Galaksi Tutulması
climate_glitch|Glitch Surge|Falla Glitch|Surto Glitch|Vague Glitch|Glitch-Welle|Ondata Glitch|Всплеск сбоев|グリッチの波|글리치 폭주|故障狂潮|Lonjakan Glitch|Glitch Dalgası
mut_normal|Normal|Normal|Normal|Normal|Normal|Normale|Обычный|通常|일반|普通|Normal|Normal
mut_gold|Gold|Oro|Ouro|Or|Gold|Oro|Золото|黄金|황금|黄金|Emas|Altın
mut_ice|Ice|Hielo|Gelo|Glace|Eis|Ghiaccio|Лёд|氷|얼음|冰霜|Es|Buz
mut_neon|Neon|Neón|Neon|Néon|Neon|Neon|Неон|ネオン|네온|霓虹|Neon|Neon
mut_rainbow|Rainbow|Arcoíris|Arco-íris|Arc-en-ciel|Regenbogen|Arcobaleno|Радуга|虹|무지개|彩虹|Pelangi|Gökkuşağı
mut_galaxy|Galaxy|Galaxia|Galáxia|Galaxie|Galaxie|Galassia|Галактика|銀河|은하|银河|Galaksi|Galaksi
mut_glitch|Glitch|Glitch|Glitch|Glitch|Glitch|Glitch|Глитч|グリッチ|글리치|故障|Glitch|Glitch
day|Day|Día|Dia|Jour|Tag|Giorno|День|日数|일차|天数|Hari|Gün
spins|spins|giros|giros|tours|Drehungen|giri|вращ.|回転|회전|次旋转|putaran|çevirme
code|Code|Código|Código|Code|Code|Codice|Код|コード|코드|兑换码|Kode|Kod
redeem|Redeem|Canjear|Resgatar|Valider|Einlösen|Riscatta|Активировать|引き換える|교환|兑换|Tukar|Kullan
essence|Essence|Esencia|Essência|Essence|Essenz|Essenza|Эссенция|エッセンス|정수|精华|Esensi|Öz
stop|Stop|Detener|Parar|Arrêter|Stopp|Ferma|Стоп|停止|중지|停止|Berhenti|Durdur
best|Display best 12|Mostrar mejores 12|Exibir os 12 melhores|Afficher les 12 meilleurs|Beste 12 anzeigen|Mostra i migliori 12|Показать 12 лучших|上位12体を表示|상위 12개 표시|展示最强的12只|Tampilkan 12 terbaik|En iyi 12 tanesini göster
sell|Sell duplicate commons|Vender comunes repetidos|Vender comuns repetidos|Vendre les doublons communs|Gewöhnliche Duplikate verkaufen|Vendi i doppioni comuni|Продать обычные повторы|重複したコモンを売る|중복 일반 등급 판매|出售重复的普通宠物|Jual duplikat biasa|Sıradan kopyaları sat
pass|PASS|PASE|PASSE|PASS|PASS|PASS|ПРОПУСК|パス|패스|通行证|PAS|BİLET
skip|Skip tier|Saltar nivel|Pular nível|Passer un niveau|Stufe überspringen|Salta livello|Пропустить уровень|レベルをスキップ|단계 건너뛰기|跳级|Lewati tingkat|Seviye atla
tier|Tier|Nivel|Nível|Niveau|Stufe|Livello|Уровень|レベル|단계|等级|Tingkat|Seviye
free|Free|Gratis|Grátis|Gratuit|Gratis|Gratis|Бесплатно|無料|무료|免费|Gratis|Ücretsiz
claimed|Claimed|Reclamado|Resgatado|Récupéré|Abgeholt|Riscattato|Получено|受取済み|수령 완료|已领取|Diklaim|Alındı
purchased|Owned|En propiedad|Adquirido|Acquis|Im Besitz|Acquistato|Куплено|購入済み|보유 중|已拥有|Dimiliki|Satın alındı
redeemed|Code redeemed|Código canjeado|Código resgatado|Code validé|Code eingelöst|Codice riscattato|Код активирован|交換完了|코드 사용 완료|兑换成功|Kode ditukar|Kod kullanıldı
invalid_code|Invalid or used code|Código inválido o usado|Código inválido ou usado|Code invalide ou utilisé|Code ungültig oder verbraucht|Codice non valido o usato|Код неверный или уже использован|無効または使用済みのコード|잘못되었거나 사용한 코드|兑换码无效或已使用|Kode salah atau sudah dipakai|Kod geçersiz veya kullanılmış
plot|PLOT|PARCELA|TERRENO|PARCELLE|GRUND|LOTTO|УЧАСТОК|拠点|내 땅|基地|LAHAN|ARSA
plaza|PLAZA|PLAZA|PRAÇA|PLACE|PLATZ|PIAZZA|ПЛОЩАДЬ|広場|광장|广场|PLAZA|MEYDAN
trade|TRADE|INTERCAMBIO|TROCA|ÉCHANGE|HANDEL|SCAMBIO|ОБМЕН|トレード|거래|交易|TUKAR|TAKAS
auto_smash|Auto-Smash|Auto-Golpe|Auto-Quebrar|Auto-Frappe|Auto-Schlag|Auto-Colpo|Авто-удар|オート連打|자동 타격|自动敲击|Auto-Pukul|Oto-Vuruş
buy_qty|Buy Qty|Cantidad|Quantidade|Quantité|Menge|Quantità|Кол-во|購入数|구매 수량|购买数量|Jumlah|Adet
have|Owned|Tienes|Possui|Possédé|Besitz|Posseduti|Есть|所持|보유|拥有|Punya|Mevcut
accept|Accept|Aceptar|Aceitar|Accepter|Annehmen|Accetta|Принять|承諾|수락|接受|Terima|Kabul
decline|Decline|Rechazar|Recusar|Refuser|Ablehnen|Rifiuta|Отклонить|拒否|거절|拒绝|Tolak|Reddet
cancel|Cancel|Cancelar|Cancelar|Annuler|Abbrechen|Annulla|Отмена|キャンセル|취소|取消|Batal|İptal
solo_trade|Invite friends to trade!|Invita amigos para intercambiar!|Convide amigos para trocar!|Invite des amis pour échanger !|Lade Freunde zum Handeln ein!|Invita amici per scambiare!|Пригласи друзей для обмена!|友達を誘ってトレードしよう！|친구를 초대해 거래하세요!|邀请好友一起交易！|Ajak teman untuk bertukar!|Takas için arkadaş davet et!]]
local experience = if script then require(script.Parent.LocaleExperience) else require("./LocaleExperience")
local ui = if script then require(script.Parent.LocaleUi) else require("./LocaleUi")
local emotes = if script then require(script.Parent.LocaleEmotes) else require("./LocaleEmotes")
local toasts = if script then require(script.Parent.LocaleToasts) else require("./LocaleToasts")
local all = table.concat({ data, LocaleExtra, experience, ui, emotes, toasts }, "\n")
for _, line in string.split(all, "\n") do
    local translations = string.split(line, "|")
    local key = table.remove(translations, 1)
    assert(key and #translations == #languages, line)
    labels[key] = translations
end

LocalePack.LANGUAGES = {
    { code = "en", badge = "EN", native = "English" },
    { code = "es", badge = "ES", native = "Espa\u{00F1}ol" },
    { code = "pt", badge = "PT", native = "Portugu\u{00EA}s" },
    { code = "fr", badge = "FR", native = "Fran\u{00E7}ais" },
    { code = "de", badge = "DE", native = "Deutsch" },
    { code = "it", badge = "IT", native = "Italiano" },
    { code = "ru", badge = "RU", native = "\u{0420}\u{0443}\u{0441}\u{0441}\u{043A}\u{0438}\u{0439}" },
    { code = "ja", badge = "JA", native = "\u{65E5}\u{672C}\u{8A9E}" },
    { code = "ko", badge = "KO", native = "\u{D55C}\u{AD6D}\u{C5B4}" },
    { code = "zh", badge = "ZH", native = "\u{4E2D}\u{6587}" },
    { code = "id", badge = "ID", native = "Indonesia" },
    { code = "tr", badge = "TR", native = "T\u{00FC}rk\u{00E7}e" },
}

function LocalePack.isSupported(code: string?): boolean
    return code ~= nil and table.find(languages, string.lower(code):sub(1, 2)) ~= nil
end

function LocalePack.t(locale: string?, key: string): string
    local values = labels[key]
    local lang = string.lower(locale or "en"):sub(1, 2)
    return if values then values[table.find(languages, lang) or 1] else key
end

return LocalePack

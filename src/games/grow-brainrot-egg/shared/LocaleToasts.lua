--!strict
-- 12-language 3D leaderboards, server toasts and announcements (en|es|pt|fr|de|it|ru|ja|ko|zh|id|tr).
return [[
board_coins|COINS|MONEDAS|MOEDAS|PIÈCES|MÜNZEN|MONETE|МОНЕТЫ|コイン|코인|金币|KOIN|ALTIN
board_rebirths|REBIRTHS|RENACIMIENTOS|RENASCIMENTOS|RENAISSANCES|NEUSTARTS|RINASCITE|ПЕРЕРОЖДЕНИЯ|転生|환생|重生|LAHIR LAGI|YENİDEN DOĞUŞ
board_damage|BOSS DAMAGE|DAÑO AL JEFE|DANO AO CHEFE|DÉGÂTS BOSS|BOSS-SCHADEN|DANNI BOSS|УРОН БОССУ|ボスダメージ|보스 피해|首领伤害|DAMAGE BOS|BOSS HASARI
board_playtime|PLAYTIME|TIEMPO JUGADO|TEMPO JOGADO|TEMPS DE JEU|SPIELZEIT|TEMPO GIOCATO|ВРЕМЯ В ИГРЕ|プレイ時間|플레이 시간|游戏时长|WAKTU MAIN|OYUN SÜRESİ
toast_top12|★ Top 12|★ Top 12|★ Top 12|★ Top 12|★ Top 12|★ Top 12|★ Топ 12|★ 上位12|★ 상위 12|★ 前12|★ Top 12|★ İlk 12
toast_paid_random|Paid random items are unavailable.|Los artículos aleatorios de pago no están disponibles.|Itens aleatórios pagos indisponíveis.|Objets aléatoires payants indisponibles.|Bezahlte Zufallsitems nicht verfügbar.|Oggetti casuali a pagamento non disponibili.|Платные случайные предметы недоступны.|有料のランダムアイテムは利用できません。|유료 랜덤 아이템을 이용할 수 없습니다.|付费随机物品不可用。|Item acak berbayar tidak tersedia.|Ücretli rastgele öğeler kullanılamıyor.
toast_not_enough_coins|Not enough coins!|¡No tienes suficientes monedas!|Moedas insuficientes!|Pas assez de pièces !|Nicht genug Münzen!|Monete insufficienti!|Недостаточно монет!|コインが足りません！|코인이 부족합니다!|金币不足！|Koin tidak cukup!|Yeterli altın yok!
toast_new_pickaxe|New pickaxe equipped!|¡Nuevo pico equipado!|Nova picareta equipada!|Nouvelle pioche équipée !|Neue Spitzhacke angelegt!|Nuovo piccone equipaggiato!|Новая кирка экипирована!|新しいつるはしを装備！|새 곡괭이 장착!|已装备新镐！|Beliung baru dipakai!|Yeni kazma kuşanıldı!
toast_max_pickaxe|MAX pickaxe owned!|¡Ya tienes el pico MÁXIMO!|Picareta MÁXIMA já obtida!|Pioche MAX déjà obtenue !|MAX-Spitzhacke im Besitz!|Piccone MAX già tuo!|МАКС. кирка уже есть!|最大つるはし所持中！|최고 곡괭이 보유 중!|已拥有最高级镐！|Beliung MAKS sudah dimiliki!|MAKS kazma sende!
toast_need_fuse|Need 3 matching pets to fuse!|¡Necesitas 3 mascotas iguales para fusionar!|Precisa de 3 pets iguais para fundir!|Il faut 3 pets identiques !|Du brauchst 3 gleiche Pets!|Servono 3 pet uguali per fondere!|Нужно 3 одинаковых питомца!|融合には同じペットが3体必要！|합성에는 같은 펫 3마리가 필요!|融合需要3只相同宠物！|Butuh 3 pet sama untuk fusi!|Birleştirmek için 3 aynı pet gerek!
toast_quest_claimed|★ Quest Claimed!|★ ¡Misión reclamada!|★ Missão resgatada!|★ Quête récupérée !|★ Quest abgeholt!|★ Missione riscattata!|★ Задание получено!|★ クエスト受取！|★ 퀘스트 수령!|★ 任务已领取！|★ Misi diklaim!|★ Görev alındı!
toast_purchase_unavail|This purchase is currently unavailable.|Esta compra no está disponible ahora.|Esta compra está indisponível.|Cet achat est indisponible.|Dieser Kauf ist nicht verfügbar.|Questo acquisto non è disponibile.|Покупка временно недоступна.|この購入は現在利用できません。|현재 구매할 수 없습니다.|此购买暂不可用。|Pembelian tidak tersedia.|Bu satın alma kullanılamıyor.
toast_refresh_offer|Please refresh the purchase offer.|Actualiza la oferta de compra.|Atualize a oferta de compra.|Actualise l'offre d'achat.|Bitte Angebot aktualisieren.|Aggiorna l'offerta di acquisto.|Обновите предложение.|購入オファーを更新してください。|구매 제안을 새로고침하세요.|请刷新购买优惠。|Segarkan penawaran pembelian.|Teklifi yenileyin.
toast_not_configured|Product is not configured.|El producto no está configurado.|Produto não configurado.|Produit non configuré.|Produkt nicht konfiguriert.|Prodotto non configurato.|Продукт не настроен.|商品は未設定です。|상품이 설정되지 않았습니다.|商品未配置。|Produk belum diatur.|Ürün yapılandırılmadı.
toast_gift_unavail|This gift is unavailable.|Este regalo no está disponible.|Este presente está indisponível.|Ce cadeau est indisponible.|Dieses Geschenk ist nicht verfügbar.|Questo regalo non è disponibile.|Подарок недоступен.|このギフトは利用できません。|선물을 이용할 수 없습니다.|此礼物不可用。|Hadiah tidak tersedia.|Bu hediye kullanılamıyor.
toast_auto_on|⚡ AUTO: ON|⚡ AUTO: ON|⚡ AUTO: ON|⚡ AUTO: ON|⚡ AUTO: AN|⚡ AUTO: ON|⚡ АВТО: ВКЛ|⚡ オート: ON|⚡ 자동: ON|⚡ 自动: 开|⚡ AUTO: ON|⚡ OTO: AÇIK
toast_auto_off|⚡ AUTO: OFF|⚡ AUTO: OFF|⚡ AUTO: OFF|⚡ AUTO: OFF|⚡ AUTO: AUS|⚡ AUTO: OFF|⚡ АВТО: ВЫКЛ|⚡ オート: OFF|⚡ 자동: OFF|⚡ 自动: 关|⚡ AUTO: OFF|⚡ OTO: KAPALI
ann_meteor_shower|METEOR SHOWER!|¡LLUVIA DE METEOROS!|CHUVA DE METEOROS!|PLUIE DE MÉTÉORES !|METEORSCHAUER!|PIOGGIA DI METEORE!|МЕТЕОРНЫЙ ДОЖДЬ!|流星群！|유성우!|流星雨！|HUJAN METEOR!|METEOR YAĞMURU!
ann_glitch_boss|GLITCH BOSS!|¡JEFE GLITCH!|CHEFE GLITCH!|BOSS GLITCH !|GLITCH-BOSS!|BOSS GLITCH!|ГЛИТЧ-БОСС!|グリッチボス！|글리치 보스!|故障首领！|BOS GLITCH!|GLITCH BOSS!
ann_boss_top1|BOSS TOP #1!|¡TOP #1 DEL JEFE!|TOP #1 DO CHEFE!|TOP #1 BOSS !|BOSS TOP #1!|TOP #1 BOSS!|ТОП #1 ПО БОССУ!|ボス1位！|보스 1위!|首领第1名！|TOP #1 BOS!|BOSS #1!
ann_cosmic_enchant|COSMIC ENCHANT!|¡ENCANTAMIENTO CÓSMICO!|ENCANTAMENTO CÓSMICO!|ENCHANTEMENT COSMIQUE !|KOSMISCHE VERZAUBERUNG!|INCANTO COSMICO!|КОСМИЧЕСКИЕ ЧАРЫ!|宇宙エンチャント！|우주 인챈트!|宇宙附魔！|SIHIR KOSMIK!|KOZMİK BÜYÜ!
ann_mastery|MASTERY!|¡MAESTRÍA!|MAESTRIA!|MAÎTRISE !|MEISTERSCHAFT!|MAESTRIA!|МАСТЕРСТВО!|マスター！|마스터리!|精通！|MASTERY!|USTALIK!]]

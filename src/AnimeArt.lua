local Util = require(script.Parent.Util)

local create, corner, gradient = Util.create, Util.corner, Util.gradient

local AnimeArt = {}

AnimeArt.AssetBase = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/assets/"
AnimeArt.LogoUrl = AnimeArt.AssetBase .. "vanadora_logo.png?v=16"
AnimeArt.WordmarkUrl = AnimeArt.AssetBase .. "vanadora_wordmark.png?v=16"
AnimeArt.StatRingUrl = AnimeArt.AssetBase .. "stat_ring.png"

-- 50 strictly verified transparent-alpha (truecolour-alpha) PNG character cutouts.
-- Zero opaque scenes, zero white-background surveys, zero RGB-only PNGs.
AnimeArt.HeroPresets = {
	-- ── Crimson / Red-Black ─────────────────────────────────────────────────
	camellya = {
		name = "Camellya",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d4/Camellya_Full_Sprite.png/revision/latest?cb=20241210024027",
		aura = "#FB7185",
		w = 278,
		h = 412,
		ox = 4,
		oy = -2,
		brandW = 232,
		brandH = 344,
		brandOx = 0,
		brandOy = -2,
	},
	sukuna = {
		name = "Ryomen Sukuna",
		url = "https://static.wikia.nocookie.net/jujutsu-kaisen/images/3/3c/Sukuna_%28Anime_2%29.png/revision/latest?cb=20201025014026",
		aura = "#F43F5E",
		w = 278,
		h = 376,
		ox = 4,
		oy = 0,
		brandW = 234,
		brandH = 316,
		brandOx = 0,
		brandOy = 0,
	},
	kurumi = {
		name = "Kurumi Tokisaki",
		url = "https://static.wikia.nocookie.net/date-a-live/images/7/7c/Charakurumi4_0.png/revision/latest?cb=20141024042045",
		aura = "#FB7185",
		w = 286,
		h = 340,
		ox = 2,
		oy = 6,
		brandW = 236,
		brandH = 290,
		brandOx = 0,
		brandOy = 6,
	},
	-- ── Bloodmoon / Onyx ────────────────────────────────────────────────────
	ellen = {
		name = "Ellen Joe",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/e3/Agent_Ellen_Joe_Portrait.png/revision/latest?cb=20241007222138",
		aura = "#F43F5E",
		w = 296,
		h = 348,
		ox = 2,
		oy = 2,
		brandW = 248,
		brandH = 292,
		brandOx = 0,
		brandOy = 2,
	},
	phrolova = {
		name = "Phrolova",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/3/32/Phrolova_Full_Sprite.png/revision/latest?cb=20250724030941",
		aura = "#E11D48",
		w = 282,
		h = 396,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 330,
		brandOx = 0,
		brandOy = -2,
	},
	makima = {
		name = "Makima",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/5/54/Makima_Reze_Arc_anime_design.png/revision/latest?cb=20250323073730",
		aura = "#F87171",
		w = 266,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	jane = {
		name = "Jane Doe",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/1/11/Agent_Jane_Doe_Portrait.png/revision/latest?cb=20240904165715",
		aura = "#E11D48",
		w = 264,
		h = 428,
		ox = 4,
		oy = -2,
		brandW = 222,
		brandH = 356,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Burgundy Velvet ─────────────────────────────────────────────────────
	blade = {
		name = "Blade",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/3/30/Character_Blade_Portrait.png/revision/latest?cb=20230831112800",
		aura = "#FB7185",
		w = 286,
		h = 374,
		ox = 2,
		oy = 0,
		brandW = 240,
		brandH = 314,
		brandOx = 0,
		brandOy = 0,
	},
	carlotta = {
		name = "Carlotta",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/da/Carlotta_Full_Sprite.png/revision/latest?cb=20250103065623",
		aura = "#F43F5E",
		w = 286,
		h = 382,
		ox = 4,
		oy = -2,
		brandW = 240,
		brandH = 320,
		brandOx = 0,
		brandOy = -2,
	},
	yinlin = {
		name = "Yinlin",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/4/45/Yinlin_Full_Sprite.png/revision/latest?cb=20251017041415",
		aura = "#EF4444",
		w = 272,
		h = 420,
		ox = 4,
		oy = -2,
		brandW = 228,
		brandH = 350,
		brandOx = 0,
		brandOy = -2,
	},
	yor = {
		name = "Yor Forger",
		url = "https://static.wikia.nocookie.net/spy-x-family9171/images/5/53/Yor_Forger_Anime_3.png/revision/latest?cb=20211031154658",
		aura = "#FDA4AF",
		w = 278,
		h = 352,
		ox = 2,
		oy = 2,
		brandW = 232,
		brandH = 296,
		brandOx = 0,
		brandOy = 2,
	},
	-- ── Scarlet Rose ────────────────────────────────────────────────────────
	changli = {
		name = "Changli",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d2/Changli_Full_Sprite.png/revision/latest?cb=20240723101836",
		aura = "#FB923C",
		w = 282,
		h = 408,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 340,
		brandOx = 0,
		brandOy = -2,
	},
	lupa = {
		name = "Lupa",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/1/12/Lupa_Full_Sprite.png/revision/latest?cb=20250705033445",
		aura = "#EF4444",
		w = 298,
		h = 348,
		ox = 4,
		oy = 0,
		brandW = 248,
		brandH = 292,
		brandOx = 0,
		brandOy = 0,
	},
	archer = {
		name = "Archer (EMIYA)",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/c/ca/Character_Archer_Portrait.png/revision/latest?cb=20250711042702",
		aura = "#DC2626",
		w = 308,
		h = 330,
		ox = 2,
		oy = 4,
		brandW = 256,
		brandH = 276,
		brandOx = 0,
		brandOy = 4,
	},
	brant = {
		name = "Brant",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/1/1c/Brant_Full_Sprite.png/revision/latest?cb=20250310043217",
		aura = "#F87171",
		w = 284,
		h = 398,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 332,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Sakura Bloom ────────────────────────────────────────────────────────
	aihoshino = {
		name = "Ai Hoshino",
		url = "https://static.wikia.nocookie.net/oshi_no_ko/images/5/57/Ai_Hoshino_Anime.png/revision/latest?cb=20221211122701",
		aura = "#F472B6",
		w = 256,
		h = 430,
		ox = 2,
		oy = 2,
		brandW = 214,
		brandH = 356,
		brandOx = 0,
		brandOy = 2,
	},
	mitsuri = {
		name = "Mitsuri Kanroji",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/7/74/Mitsuri_anime.png/revision/latest?cb=20230614072150",
		aura = "#F9A8D4",
		w = 268,
		h = 410,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	evernight = {
		name = "Evernight",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/f/f4/Character_Evernight_Portrait.png/revision/latest?cb=20250924034316",
		aura = "#F472B6",
		w = 276,
		h = 400,
		ox = 2,
		oy = -2,
		brandW = 230,
		brandH = 334,
		brandOx = 0,
		brandOy = -2,
	},
	sparkle = {
		name = "Sparkle",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/2/21/Character_Sparkle_Portrait.png/revision/latest?cb=20240302223027",
		aura = "#FDA4AF",
		w = 304,
		h = 316,
		ox = 2,
		oy = 4,
		brandW = 252,
		brandH = 266,
		brandOx = 0,
		brandOy = 4,
	},
	astra = {
		name = "Astra Yao",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/4/44/Agent_Astra_Yao_Portrait.png/revision/latest?cb=20250122022513",
		aura = "#F9A8D4",
		w = 268,
		h = 422,
		ox = 4,
		oy = -2,
		brandW = 224,
		brandH = 352,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Amethyst / Violet Eclipse ───────────────────────────────────────────
	acheron = {
		name = "Acheron",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/7/79/Character_Acheron_Portrait.png/revision/latest?cb=20240327022038",
		aura = "#C084FC",
		w = 282,
		h = 398,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 332,
		brandOx = 0,
		brandOy = -2,
	},
	cantarella = {
		name = "Cantarella",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/b/b3/Cantarella_Full_Sprite.png/revision/latest?cb=20250328205054",
		aura = "#A855F7",
		w = 286,
		h = 384,
		ox = 4,
		oy = -2,
		brandW = 240,
		brandH = 322,
		brandOx = 0,
		brandOy = -2,
	},
	shinobu = {
		name = "Shinobu Kocho",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/e/e5/Shinobu_anime.png/revision/latest?cb=20241010231126",
		aura = "#C4B5FD",
		w = 268,
		h = 410,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	vivian = {
		name = "Vivian Banshee",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/f/f5/Agent_Vivian_Banshee_Portrait.png/revision/latest?cb=20250423003356",
		aura = "#A855F7",
		w = 264,
		h = 428,
		ox = 4,
		oy = -2,
		brandW = 220,
		brandH = 356,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Lavender / Butterfly Lilac ──────────────────────────────────────────
	castorice = {
		name = "Castorice",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/4/47/Character_Castorice_Portrait.png/revision/latest?cb=20250409035321",
		aura = "#C4B5FD",
		w = 286,
		h = 388,
		ox = 4,
		oy = -2,
		brandW = 240,
		brandH = 324,
		brandOx = 0,
		brandOy = -2,
	},
	kafka = {
		name = "Kafka",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/3/3f/Character_Kafka_Portrait.png/revision/latest?cb=20240418074410",
		aura = "#C084FC",
		w = 270,
		h = 412,
		ox = 4,
		oy = -2,
		brandW = 226,
		brandH = 344,
		brandOx = 0,
		brandOy = -2,
	},
	frieren = {
		name = "Frieren",
		url = "https://static.wikia.nocookie.net/frieren/images/3/35/Frieren_anime_profile.png/revision/latest?cb=20230521074853",
		aura = "#DDD6FE",
		w = 266,
		h = 410,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	fern = {
		name = "Fern",
		url = "https://static.wikia.nocookie.net/frieren/images/3/3a/Fern_anime_profile.png/revision/latest?cb=20230807091524",
		aura = "#A78BFA",
		w = 266,
		h = 410,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	theherta = {
		name = "The Herta",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/4/48/Character_The_Herta_Portrait.png/revision/latest?cb=20250128021057",
		aura = "#A78BFA",
		w = 280,
		h = 392,
		ox = 2,
		oy = -2,
		brandW = 234,
		brandH = 328,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Midnight / Sapphire Night ───────────────────────────────────────────
	jinwoo = {
		name = "Sung Jin-Woo",
		url = "https://static.wikia.nocookie.net/solo-leveling/images/c/cc/Sung_Jinwoo_Anime.png/revision/latest?cb=20250316023405",
		aura = "#60A5FA",
		w = 268,
		h = 422,
		ox = 4,
		oy = 0,
		brandW = 224,
		brandH = 352,
		brandOx = 0,
		brandOy = 0,
	},
	yuta = {
		name = "Yuta Okkotsu",
		url = "https://static.wikia.nocookie.net/jujutsu-kaisen/images/5/5e/Yuta_Okkotsu_%28Anime%29.png/revision/latest?cb=20250726004353",
		aura = "#818CF8",
		w = 262,
		h = 424,
		ox = 4,
		oy = 0,
		brandW = 220,
		brandH = 352,
		brandOx = 0,
		brandOy = 0,
	},
	giyu = {
		name = "Giyu Tomioka",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/4/43/Giyu_anime_design.png/revision/latest?cb=20190831073602",
		aura = "#3B82F6",
		w = 276,
		h = 396,
		ox = 2,
		oy = 2,
		brandW = 230,
		brandH = 330,
		brandOx = 0,
		brandOy = 2,
	},
	ruanmei = {
		name = "Ruan Mei",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/e/e0/Character_Ruan_Mei_Portrait.png/revision/latest?cb=20240223031802",
		aura = "#38BDF8",
		w = 274,
		h = 412,
		ox = 4,
		oy = -2,
		brandW = 228,
		brandH = 342,
		brandOx = 0,
		brandOy = -2,
	},
	vegeta = {
		name = "Vegeta",
		url = "https://static.wikia.nocookie.net/dragonball/images/9/94/Vegeta_anime_profile.png/revision/latest?cb=20250723190507",
		aura = "#3B82F6",
		w = 268,
		h = 418,
		ox = 4,
		oy = 0,
		brandW = 224,
		brandH = 348,
		brandOx = 0,
		brandOy = 0,
	},
	-- ── Cyber Cyan ──────────────────────────────────────────────────────────
	gojo = {
		name = "Satoru Gojo",
		url = "https://static.wikia.nocookie.net/jujutsu-kaisen/images/0/04/Satoru_Gojo_%28Anime%29.png/revision/latest?cb=20200601014644",
		aura = "#38BDF8",
		w = 252,
		h = 434,
		ox = 4,
		oy = 2,
		brandW = 212,
		brandH = 360,
		brandOx = 0,
		brandOy = 2,
	},
	shorekeeper = {
		name = "Shorekeeper",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/8/8c/Shorekeeper_Full_Sprite.png/revision/latest?cb=20241001031343",
		aura = "#22D3EE",
		w = 276,
		h = 418,
		ox = 4,
		oy = -2,
		brandW = 230,
		brandH = 348,
		brandOx = 0,
		brandOy = -2,
	},
	miyabi = {
		name = "Hoshimi Miyabi",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/da/Agent_Hoshimi_Miyabi_Portrait.png/revision/latest?cb=20250329051641",
		aura = "#7DD3FC",
		w = 276,
		h = 418,
		ox = 4,
		oy = -2,
		brandW = 230,
		brandH = 348,
		brandOx = 0,
		brandOy = -2,
	},
	kaiju8 = {
		name = "Kaiju No. 8",
		url = "https://static.wikia.nocookie.net/kaijuu-8-gou/images/c/c5/Kaiju_No._8_anime_render.png/revision/latest?cb=20230325183151",
		aura = "#22D3EE",
		w = 268,
		h = 418,
		ox = 4,
		oy = 0,
		brandW = 224,
		brandH = 348,
		brandOx = 0,
		brandOy = 0,
	},
	-- ── Silver Frost ────────────────────────────────────────────────────────
	jingliu = {
		name = "Jingliu",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/e/ea/Character_Jingliu_Portrait.png/revision/latest?cb=20231012130908",
		aura = "#93C5FD",
		w = 282,
		h = 392,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 328,
		brandOx = 0,
		brandOy = -2,
	},
	cartethyia = {
		name = "Cartethyia",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/e/ee/Cartethyia_Full_Sprite.png/revision/latest?cb=20250620084445",
		aura = "#BAE6FD",
		w = 280,
		h = 408,
		ox = 4,
		oy = -2,
		brandW = 234,
		brandH = 340,
		brandOx = 0,
		brandOy = -2,
	},
	rem = {
		name = "Rem",
		url = "https://static.wikia.nocookie.net/rezero/images/c/c5/Rem_Anime_Season_3_Design.png/revision/latest?cb=20240607005514",
		aura = "#60A5FA",
		w = 268,
		h = 412,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 342,
		brandOx = 0,
		brandOy = 2,
	},
	robin = {
		name = "Robin",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/c/c2/Character_Robin_Portrait.png/revision/latest?cb=20240525041256",
		aura = "#BAE6FD",
		w = 296,
		h = 350,
		ox = 2,
		oy = 2,
		brandW = 248,
		brandH = 294,
		brandOx = 0,
		brandOy = 2,
	},
	-- ── Emerald Jade ────────────────────────────────────────────────────────
	jiyan = {
		name = "Jiyan",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/5/56/Jiyan_Full_Sprite.png/revision/latest?cb=20251017041637",
		aura = "#10B981",
		w = 304,
		h = 336,
		ox = 4,
		oy = 2,
		brandW = 252,
		brandH = 284,
		brandOx = 0,
		brandOy = 2,
	},
	feixiao = {
		name = "Feixiao",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/7/70/Character_Feixiao_Portrait.png/revision/latest?cb=20240917001851",
		aura = "#34D399",
		w = 302,
		h = 342,
		ox = 4,
		oy = 2,
		brandW = 252,
		brandH = 286,
		brandOx = 0,
		brandOy = 2,
	},
	muichiro = {
		name = "Muichiro Tokito",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/4/4c/Muichiro_Tokito_Full_Body_%28Anime%29.png/revision/latest?cb=20241010231022",
		aura = "#2DD4BF",
		w = 272,
		h = 408,
		ox = 2,
		oy = 2,
		brandW = 228,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	firefly = {
		name = "Firefly",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/9/9d/Character_Firefly_Portrait.png/revision/latest?cb=20240619155908",
		aura = "#34D399",
		w = 290,
		h = 368,
		ox = 2,
		oy = 0,
		brandW = 242,
		brandH = 308,
		brandOx = 0,
		brandOy = 0,
	},
	rin = {
		name = "Rin Itoshi",
		url = "https://static.wikia.nocookie.net/bluelock/images/c/c4/Rin_Itoshi_suit_anime_design.png/revision/latest?cb=20220909093827",
		aura = "#2DD4BF",
		w = 274,
		h = 404,
		ox = 2,
		oy = 2,
		brandW = 228,
		brandH = 336,
		brandOx = 0,
		brandOy = 2,
	},
	-- ── Sunset Flame ────────────────────────────────────────────────────────
	rengoku = {
		name = "Kyojuro Rengoku",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/f/fd/Kyojuro_anime.png/revision/latest?cb=20191117152140",
		aura = "#FBBF24",
		w = 278,
		h = 400,
		ox = 4,
		oy = 0,
		brandW = 232,
		brandH = 334,
		brandOx = 0,
		brandOy = 0,
	},
	burnice = {
		name = "Burnice White",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d1/Agent_Burnice_White_Portrait.png/revision/latest?cb=20241016140944",
		aura = "#FB923C",
		w = 274,
		h = 414,
		ox = 4,
		oy = -2,
		brandW = 228,
		brandH = 344,
		brandOx = 0,
		brandOy = -2,
	},
	gilgamesh = {
		name = "Gilgamesh",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/6/66/Character_Gilgamesh_Portrait.png/revision/latest?cb=20260724040927",
		aura = "#F59E0B",
		w = 310,
		h = 318,
		ox = 2,
		oy = 4,
		brandW = 258,
		brandH = 266,
		brandOx = 0,
		brandOy = 4,
	},
	saber = {
		name = "Saber (Artoria)",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/a/a2/Character_Saber_Portrait.png/revision/latest?cb=20250711042713",
		aura = "#FBBF24",
		w = 294,
		h = 356,
		ox = 2,
		oy = 2,
		brandW = 246,
		brandH = 298,
		brandOx = 0,
		brandOy = 2,
	},
	chahaein = {
		name = "Cha Hae-In",
		url = "https://static.wikia.nocookie.net/solo-leveling/images/2/2a/Cha_Hae-In_Anime.png/revision/latest?cb=20240211120027",
		aura = "#FDE68A",
		w = 262,
		h = 424,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 352,
		brandOx = 0,
		brandOy = 2,
	},
	augusta = {
		name = "Augusta",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/b/b5/Augusta_Full_Sprite.png/revision/latest?cb=20250827031647",
		aura = "#F59E0B",
		w = 282,
		h = 392,
		ox = 4,
		oy = -2,
		brandW = 236,
		brandH = 328,
		brandOx = 0,
		brandOy = -2,
	},
	-- ── Obsidian Gold ───────────────────────────────────────────────────────
	toji = {
		name = "Toji Fushiguro",
		url = "https://static.wikia.nocookie.net/jujutsu-kaisen/images/d/db/Toji_Fushiguro_%28Anime%29.png/revision/latest?cb=20250726005401",
		aura = "#E2E8F0",
		w = 274,
		h = 398,
		ox = 4,
		oy = 0,
		brandW = 230,
		brandH = 332,
		brandOx = 0,
		brandOy = 0,
	},
	zani = {
		name = "Zani",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/e/ea/Zani_Full_Sprite.png/revision/latest?cb=20250427051211",
		aura = "#FDE68A",
		w = 276,
		h = 416,
		ox = 4,
		oy = -2,
		brandW = 230,
		brandH = 346,
		brandOx = 0,
		brandOy = -2,
	},
	evelyn = {
		name = "Evelyn Chevalier",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d2/Agent_Evelyn_Chevalier_Portrait.png/revision/latest?cb=20250212182125",
		aura = "#FBBF24",
		w = 276,
		h = 406,
		ox = 4,
		oy = -2,
		brandW = 230,
		brandH = 338,
		brandOx = 0,
		brandOy = -2,
	},
	tengen = {
		name = "Tengen Uzui",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/0/07/Tengen_anime.png/revision/latest?cb=20191024210335",
		aura = "#CBD5E1",
		w = 278,
		h = 400,
		ox = 4,
		oy = 0,
		brandW = 232,
		brandH = 334,
		brandOx = 0,
		brandOy = 0,
	},
	chihiro = {
		name = "Chihiro Rokuhira",
		url = "https://static.wikia.nocookie.net/kagurabachi/images/3/39/Chihiro_Rokuhira_%28Anime%29.png/revision/latest?cb=20260612043038",
		aura = "#F87171",
		w = 264,
		h = 426,
		ox = 4,
		oy = 0,
		brandW = 220,
		brandH = 354,
		brandOx = 0,
		brandOy = 0,
	},
	-- ── Phantom Noir / Monochrome & Bonus Cutouts ───────────────────────────
	twob = {
		name = "2B (YoRHa)",
		url = "https://static.wikia.nocookie.net/nier/images/3/38/YoRHa_No.2_Type_B.png/revision/latest?cb=20170322051325",
		aura = "#E5E7EB",
		w = 260,
		h = 430,
		ox = 4,
		oy = 2,
		brandW = 218,
		brandH = 356,
		brandOx = 0,
		brandOy = 2,
	},
	jinhsi = {
		name = "Jinhsi",
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/b/b2/Jinhsi_Full_Sprite.png/revision/latest?cb=20251017041901",
		aura = "#F8FAFC",
		w = 278,
		h = 412,
		ox = 4,
		oy = -2,
		brandW = 232,
		brandH = 344,
		brandOx = 0,
		brandOy = -2,
	},
	phainon = {
		name = "Phainon",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/b/be/Character_Phainon_Portrait.png/revision/latest?cb=20250702033149",
		aura = "#E2E8F0",
		w = 278,
		h = 412,
		ox = 4,
		oy = -2,
		brandW = 232,
		brandH = 344,
		brandOx = 0,
		brandOy = -2,
	},
	nagi = {
		name = "Seishiro Nagi",
		url = "https://static.wikia.nocookie.net/bluelock/images/1/15/Seishiro_Nagi_suit_anime_design.png/revision/latest?cb=20220722111859",
		aura = "#CBD5E1",
		w = 274,
		h = 404,
		ox = 2,
		oy = 2,
		brandW = 228,
		brandH = 336,
		brandOx = 0,
		brandOy = 2,
	},
	emilia = {
		name = "Emilia",
		url = "https://static.wikia.nocookie.net/rezero/images/f/fd/Emilia_Anime_Season_3_Design.png/revision/latest?cb=20240606161933",
		aura = "#DDD6FE",
		w = 268,
		h = 412,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 342,
		brandOx = 0,
		brandOy = 2,
	},
	power = {
		name = "Power",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/a/ac/Power_anime_design_2.png/revision/latest?cb=20231006042039",
		aura = "#FDA4AF",
		w = 266,
		h = 412,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 342,
		brandOx = 0,
		brandOy = 2,
	},
	reze = {
		name = "Reze",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/8/8a/Reze_Reze_Arc_anime_design.png/revision/latest?cb=20250323073718",
		aura = "#C4B5FD",
		w = 266,
		h = 412,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 342,
		brandOx = 0,
		brandOy = 2,
	},
	marin = {
		name = "Marin Kitagawa",
		url = "https://static.wikia.nocookie.net/sono-bisque-doll-wa-koi-wo-suru/images/9/96/Marin_Kitagawa_Anime_Infobox.png/revision/latest?cb=20230828040806",
		aura = "#FBCFE8",
		w = 262,
		h = 426,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 354,
		brandOx = 0,
		brandOy = 2,
	},
}

-- Backwards-compatible aliases (maps removed white-bg/opaque images & legacy keys to transparent cutouts)
AnimeArt.LegacyAliases = {
	-- Replaced white-background / opaque entries with matching transparent-alpha PNGs
	arlecchino = "ellen",
	raiden = "acheron",
	yaemiko = "sparkle",
	ganyu = "jingliu",
	esdeath = "jingliu",
	furina = "ruanmei",
	xiao = "jiyan",
	hutao = "burnice",
	zoro = "jiyan",
	luffy = "gilgamesh",
	shanks = "archer",
	zerotwo = "mitsuri",
	-- Older config keys
	nicole = "aihoshino",
	zhuyuan = "shorekeeper",
	chisato = "mitsuri",
	takina = "twob",
	anya = "marin",
	bocchi = "evernight",
	nobara = "power",
	anby = "toji",
	rina = "jinhsi",
	yanagi = "acheron",
	caesar = "archer",
	trigger = "tengen",
	qingyi = "muichiro",
}

AnimeArt.PortraitKeys = {
	"camellya",
	"sukuna",
	"kurumi",
	"ellen",
	"phrolova",
	"makima",
	"jane",
	"blade",
	"carlotta",
	"yinlin",
	"yor",
	"changli",
	"lupa",
	"archer",
	"brant",
	"aihoshino",
	"mitsuri",
	"evernight",
	"sparkle",
	"astra",
	"acheron",
	"cantarella",
	"shinobu",
	"vivian",
	"castorice",
	"kafka",
	"frieren",
	"fern",
	"theherta",
	"jinwoo",
	"yuta",
	"giyu",
	"ruanmei",
	"vegeta",
	"gojo",
	"shorekeeper",
	"miyabi",
	"kaiju8",
	"jingliu",
	"cartethyia",
	"rem",
	"robin",
	"jiyan",
	"feixiao",
	"muichiro",
	"firefly",
	"rin",
	"rengoku",
	"burnice",
	"gilgamesh",
	"saber",
	"chahaein",
	"augusta",
	"toji",
	"zani",
	"evelyn",
	"tengen",
	"chihiro",
	"twob",
	"jinhsi",
	"phainon",
	"nagi",
	"emilia",
	"power",
	"reze",
	"marin",
}

AnimeArt.CardPresets = {
	changli = {
		url = AnimeArt.HeroPresets.changli.url,
		top = "#3A1315",
		bot = "#7F1D1D",
		glow = "#FB7185",
		scaleH = 1.24,
		offsetY = 0,
	},
	camellya = {
		url = AnimeArt.HeroPresets.camellya.url,
		top = "#26101B",
		bot = "#6B122C",
		glow = "#F43F5E",
		scaleH = 1.24,
		offsetY = 0,
	},
	acheron = {
		url = AnimeArt.HeroPresets.acheron.url,
		top = "#1D1030",
		bot = "#5B21B6",
		glow = "#C084FC",
		scaleH = 1.18,
		offsetY = 0,
	},
	ellen = {
		url = AnimeArt.HeroPresets.ellen.url,
		top = "#32101A",
		bot = "#881337",
		glow = "#FB7185",
		scaleH = 1.16,
		offsetY = 0,
	},
	kurumi = {
		url = AnimeArt.HeroPresets.kurumi.url,
		top = "#1D0E14",
		bot = "#5B1424",
		glow = "#FB7185",
		scaleH = 1.16,
		offsetY = 0,
	},
	jingliu = {
		url = AnimeArt.HeroPresets.jingliu.url,
		top = "#111A2E",
		bot = "#1E3A5F",
		glow = "#93C5FD",
		scaleH = 1.16,
		offsetY = 0,
	},
}
AnimeArt.CardPresets.samurai = AnimeArt.CardPresets.changli
AnimeArt.CardPresets.solar = AnimeArt.CardPresets.ellen
AnimeArt.CardPresets.void = AnimeArt.CardPresets.acheron
AnimeArt.CardPresets.chainsaw = AnimeArt.CardPresets.camellya
AnimeArt.CardPresets.esdeath = AnimeArt.CardPresets.jingliu
AnimeArt.CardPresets.zerotwo = AnimeArt.CardPresets.ellen
AnimeArt.CardPresets.marin = {
	url = AnimeArt.HeroPresets.marin.url,
	top = "#32161E",
	bot = "#881337",
	glow = "#FBCFE8",
	scaleH = 1.18,
	offsetY = 0,
}

AnimeArt.ThumbPresets = {
	changli = { url = AnimeArt.HeroPresets.changli.url, top = "#5C1B1E", bot = "#B91C1C", centered = false },
	camellya = { url = AnimeArt.HeroPresets.camellya.url, top = "#3B1122", bot = "#9F1239", centered = false },
	ellen = { url = AnimeArt.HeroPresets.ellen.url, top = "#45131A", bot = "#881337", centered = true },
	miyabi = { url = AnimeArt.HeroPresets.miyabi.url, top = "#14243B", bot = "#1E3A5F", centered = true },
	jiyan = { url = AnimeArt.HeroPresets.jiyan.url, top = "#06281E", bot = "#059669", centered = true },
	feixiao = { url = AnimeArt.HeroPresets.feixiao.url, top = "#064E3B", bot = "#10B981", centered = true },
	astra = { url = AnimeArt.HeroPresets.astra.url, top = "#4A181A", bot = "#991B1B", centered = true },
	vivian = { url = AnimeArt.HeroPresets.vivian.url, top = "#271746", bot = "#5B21B6", centered = true },
	burnice = { url = AnimeArt.HeroPresets.burnice.url, top = "#5C2113", bot = "#C2410C", centered = true },
	evelyn = { url = AnimeArt.HeroPresets.evelyn.url, top = "#422014", bot = "#92400E", centered = true },
	jane = { url = AnimeArt.HeroPresets.jane.url, top = "#36121A", bot = "#7F1D1D", centered = true },
	acheron = { url = AnimeArt.HeroPresets.acheron.url, top = "#1E1538", bot = "#4C1D95", centered = true },
	jingliu = { url = AnimeArt.HeroPresets.jingliu.url, top = "#172554", bot = "#1D4ED8", centered = true },
	mitsuri = { url = AnimeArt.HeroPresets.mitsuri.url, top = "#4C1120", bot = "#BE123C", centered = true },
	kurumi = { url = AnimeArt.HeroPresets.kurumi.url, top = "#261016", bot = "#7F1D1D", centered = true },
	gojo = { url = AnimeArt.HeroPresets.gojo.url, top = "#0F172A", bot = "#0284C7", centered = true },
	jinwoo = { url = AnimeArt.HeroPresets.jinwoo.url, top = "#0B1120", bot = "#1D4ED8", centered = true },
	sukuna = { url = AnimeArt.HeroPresets.sukuna.url, top = "#2A080D", bot = "#BE123C", centered = true },
	rengoku = { url = AnimeArt.HeroPresets.rengoku.url, top = "#451A03", bot = "#D97706", centered = true },
	gilgamesh = { url = AnimeArt.HeroPresets.gilgamesh.url, top = "#451A03", bot = "#B45309", centered = true },
	toji = { url = AnimeArt.HeroPresets.toji.url, top = "#111827", bot = "#374151", centered = true },
	twob = { url = AnimeArt.HeroPresets.twob.url, top = "#18181B", bot = "#52525B", centered = true },
}
AnimeArt.ThumbPresets.zoro = AnimeArt.ThumbPresets.jiyan
AnimeArt.ThumbPresets.raiden = AnimeArt.ThumbPresets.acheron
AnimeArt.ThumbPresets.esdeath = AnimeArt.ThumbPresets.jingliu
AnimeArt.ThumbPresets.zerotwo = AnimeArt.ThumbPresets.mitsuri
AnimeArt.ThumbPresets.nicole = AnimeArt.ThumbPresets.mitsuri
AnimeArt.ThumbPresets.marin = { url = AnimeArt.HeroPresets.marin.url, top = "#4A192C", bot = "#9D174D", centered = true }
AnimeArt.ThumbPresets.kitsune = AnimeArt.ThumbPresets.changli
AnimeArt.ThumbPresets.slayer = AnimeArt.ThumbPresets.miyabi
AnimeArt.ThumbPresets.pirate = AnimeArt.ThumbPresets.jiyan
AnimeArt.ThumbPresets.shadow = AnimeArt.ThumbPresets.jinwoo
AnimeArt.ThumbPresets.jujutsu = AnimeArt.ThumbPresets.gojo
AnimeArt.ThumbPresets.mugen = AnimeArt.ThumbPresets.rengoku
AnimeArt.ThumbPresets.chainsaw = AnimeArt.ThumbPresets.camellya

AnimeArt.ThumbKeys = {
	"changli",
	"camellya",
	"ellen",
	"miyabi",
	"jiyan",
	"feixiao",
	"astra",
	"vivian",
	"burnice",
	"evelyn",
	"jane",
	"acheron",
	"jingliu",
	"mitsuri",
	"gojo",
	"jinwoo",
}

AnimeArt.AvatarPresets = {
	{ url = AnimeArt.HeroPresets.camellya.url, bg = "#3B151B", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.miyabi.url, bg = "#1A2B42", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.changli.url, bg = "#4A1B1D", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.mitsuri.url, bg = "#3F172A", zoom = 1.08, centered = true },
	{ url = AnimeArt.HeroPresets.acheron.url, bg = "#2C1D4F", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.burnice.url, bg = "#4A2116", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.evelyn.url, bg = "#3D2218", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.ellen.url, bg = "#36141C", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.aihoshino.url, bg = "#4A1832", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.kafka.url, bg = "#241940", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.shorekeeper.url, bg = "#0E2A3A", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.jingliu.url, bg = "#172554", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.frieren.url, bg = "#1E1B4B", zoom = 1.18, fitH = 1.5, offsetY = -0.02 },
	{ url = AnimeArt.HeroPresets.gojo.url, bg = "#0F172A", zoom = 1.14, fitH = 1.45, offsetY = -0.02 },
	{ url = AnimeArt.HeroPresets.jiyan.url, bg = "#063729", zoom = 1.06, centered = true },
	{ url = AnimeArt.HeroPresets.toji.url, bg = "#1F2937", zoom = 1.08, centered = true },
}

local rng = Random and Random.new() or nil
local function randInt(n)
	if n <= 1 then
		return 1
	end
	if rng then
		return rng:NextInteger(1, n)
	end
	return math.random(1, n)
end

local function normalizeOverride(src)
	if type(src) == "number" then
		return "rbxassetid://" .. tostring(src)
	end
	if type(src) == "string" and src ~= "" then
		return src
	end
	return nil
end

function AnimeArt.ListHeroes()
	local out = {}
	for _, k in ipairs(AnimeArt.PortraitKeys) do
		table.insert(out, k)
	end
	return out
end

function AnimeArt.RandomHero(excludeKey)
	local pool = AnimeArt.PortraitKeys
	local ex = excludeKey and string.lower(tostring(excludeKey)) or nil
	if #pool <= 1 then
		return pool[1] or "gojo"
	end
	for _ = 1, 10 do
		local pick = pool[randInt(#pool)]
		if pick ~= ex then
			return pick
		end
	end
	for _, k in ipairs(pool) do
		if k ~= ex then
			return k
		end
	end
	return pool[1]
end

function AnimeArt.RandomThumb(excludeKey)
	local pool = AnimeArt.ThumbKeys
	local ex = excludeKey and string.lower(tostring(excludeKey)) or nil
	for _ = 1, 8 do
		local pick = pool[randInt(#pool)]
		if pick ~= ex then
			return pick
		end
	end
	return pool[1]
end

function AnimeArt.RandomAvatar()
	return randInt(#AnimeArt.AvatarPresets)
end

function AnimeArt.ResolveHero(preset)
	local k = string.lower(tostring(preset or ""))
	if k == "random" then
		k = AnimeArt.RandomHero()
	end
	if AnimeArt.LegacyAliases and AnimeArt.LegacyAliases[k] then
		k = AnimeArt.LegacyAliases[k]
	end
	if k ~= "" and AnimeArt.HeroPresets[k] then
		return k, AnimeArt.HeroPresets[k]
	end
	local fallback = AnimeArt.HeroPresets.camellya and "camellya" or "gojo"
	return fallback, AnimeArt.HeroPresets[fallback]
end

function AnimeArt.SetHero(name, url, opts)
	local k = string.lower(tostring(name))
	local o = type(opts) == "table" and opts or {}
	AnimeArt.HeroPresets[k] = {
		name = o.name or name,
		url = url,
		aura = o.aura or "#FF9B8A",
		w = o.w or 276,
		h = o.h or 390,
		ox = o.ox or 2,
		oy = o.oy or 0,
		brandW = o.brandW or 232,
		brandH = o.brandH or 320,
		brandOx = o.brandOx or 0,
		brandOy = o.brandOy or 0,
	}
end

function AnimeArt.SetCard(name, url, opts)
	local k = string.lower(tostring(name))
	local o = type(opts) == "table" and opts or {}
	AnimeArt.CardPresets[k] = {
		url = url,
		top = o.top or "#261014",
		bot = o.bot or "#5C1B24",
		glow = o.glow or "#E25A53",
		scaleH = o.scaleH or 1.16,
		offsetY = o.offsetY or 0,
	}
end

function AnimeArt.SetThumb(name, url, opts)
	local k = string.lower(tostring(name))
	local o = type(opts) == "table" and opts or {}
	AnimeArt.ThumbPresets[k] = {
		url = url,
		top = o.top or "#2D1516",
		bot = o.bot or "#1F0D0E",
		centered = o.centered ~= false,
	}
end

function AnimeArt.SetAvatar(index, url, opts)
	local i = math.max(1, math.floor(tonumber(index) or 1))
	local o = type(opts) == "table" and opts or {}
	AnimeArt.AvatarPresets[i] = {
		url = url,
		bg = o.bg or "#2D1516",
		zoom = o.zoom or 1.06,
		fitH = o.fitH,
		offsetY = o.offsetY or 0,
		centered = o.fitH == nil and o.centered ~= false,
	}
end

function AnimeArt.PreloadAll(priorityTheme, opts)
	local urls = {}
	local seen = {}
	local function add(u)
		if type(u) == "string" and u ~= "" and not seen[u] and string.match(u, "^https?://") then
			seen[u] = true
			table.insert(urls, u)
		end
	end

	-- 1. Core brand vectors / logos first
	add(AnimeArt.LogoUrl)
	add(AnimeArt.WordmarkUrl)
	add(AnimeArt.StatRingUrl)

	-- 2. Active theme characters immediately
	if type(priorityTheme) == "string" then
		local tc = AnimeArt.ForTheme and AnimeArt.ForTheme(priorityTheme) or AnimeArt.ThemeCharacters[string.lower(priorityTheme)]
		if type(tc) == "table" then
			if tc.brand and AnimeArt.HeroPresets[tc.brand] then
				add(AnimeArt.HeroPresets[tc.brand].url)
			end
			if type(tc.heroes) == "table" then
				for _, hk in ipairs(tc.heroes) do
					if AnimeArt.HeroPresets[hk] then
						add(AnimeArt.HeroPresets[hk].url)
					end
				end
			end
		end
	end

	-- 3. All 14 ThemeCharacters so theme switching is instant with 0 network stalls
	if type(AnimeArt.ThemeCharacters) == "table" then
		for _, tc in pairs(AnimeArt.ThemeCharacters) do
			if type(tc) == "table" then
				if tc.brand and AnimeArt.HeroPresets[tc.brand] then
					add(AnimeArt.HeroPresets[tc.brand].url)
				end
				if type(tc.heroes) == "table" then
					for _, hk in ipairs(tc.heroes) do
						if AnimeArt.HeroPresets[hk] then
							add(AnimeArt.HeroPresets[hk].url)
						end
					end
				end
			end
		end
	end

	-- 4. All thumbnails & avatars (reuse HeroPresets transparent URLs, instant dedup)
	for _, tp in pairs(AnimeArt.ThumbPresets or {}) do
		if type(tp) == "table" then add(tp.url) end
	end
	for _, ap in ipairs(AnimeArt.AvatarPresets or {}) do
		if type(ap) == "table" then add(ap.url) end
	end

	-- 5. Remaining hero & card cutouts for instant ShuffleAnime()
	for _, hp in pairs(AnimeArt.HeroPresets or {}) do
		if type(hp) == "table" then add(hp.url) end
	end
	for _, cp in pairs(AnimeArt.CardPresets or {}) do
		if type(cp) == "table" then add(cp.url) end
	end

	local o = type(opts) == "table" and opts or {}
	local fullPreload = o.fullPreload == true
	-- Memory & network safe defaults: load brand logos + active theme characters immediately
	-- (~6-10 PNGs) and stream the remaining 60+ cutouts on-demand when switching themes/tabs.
	-- Prevents mobile VRAM/OOM spikes and Roblox Error 277 / anti-cheat timeout kicks!
	if o.concurrency == nil then o.concurrency = 2 end
	if o.preloadGPU == nil then o.preloadGPU = false end
	if not fullPreload then
		local cap = tonumber(o.maxUrls) or 10
		if cap < 1 then cap = 1 end
		if #urls > cap then
			local trimmed = {}
			for i = 1, cap do trimmed[i] = urls[i] end
			urls = trimmed
		end
	elseif o.maxUrls and tonumber(o.maxUrls) and #urls > tonumber(o.maxUrls) then
		local trimmed = {}
		for i = 1, tonumber(o.maxUrls) do trimmed[i] = urls[i] end
		urls = trimmed
	end
	Util.preloadImages(urls, o)
	return #urls
end

function AnimeArt.PreloadDefaults(priorityTheme, opts)
	return AnimeArt.PreloadAll(priorityTheme, opts)
end

function AnimeArt.Hero(parent, preset, zBase, imageOverride)
	local z = zBase or 15
	local stage = create("Frame", {
		Name = "AnimeHeroStage",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 4, 1, 0),
		Size = UDim2.fromOffset(268, 238),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)

	local custom = normalizeOverride(imageOverride)
	if custom then
		Util.addFeatheredGlow(stage, "Aura", UDim2.fromOffset(136, 134), 220, 190, Color3.fromHex("#FF9B8A"), 5, 0.98, 0.84, z)
		local img = create("ImageLabel", {
			Name = "HeroRender",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z + 1,
		}, stage)
		Util.applyImage(img, custom, true, 0)
		return stage, "custom"
	end

	local key, data = AnimeArt.ResolveHero(preset)
	Util.addFeatheredGlow(stage, "Aura", UDim2.fromOffset(136, 138), 228, 196, Color3.fromHex(data.aura or "#FF9B8A"), 5, 0.98, 0.83, z)

	local img = create("ImageLabel", {
		Name = "HeroRender",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, data.ox or 0, 0, data.oy or 0),
		Size = UDim2.fromOffset(data.w or 280, data.h or 380),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z + 1,
	}, stage)
	Util.applyImage(img, data.url, true, 0)

	return stage, key, data
end

function AnimeArt.BrandRender(parent, preset, zBase, imageOverride)
	local z = zBase or 12
	local stage = create("Frame", {
		Name = "BrandAnimeStage",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 206, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = z,
	}, parent)

	local custom = normalizeOverride(imageOverride)
	if custom then
		Util.addFeatheredGlow(stage, "BrandAura", UDim2.fromScale(0.50, 0.52), 196, 196, Color3.fromHex("#E25A53"), 5, 0.985, 0.78, z)
		local img = create("ImageLabel", {
			Name = "BrandAnimeImage",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.96, 0.96),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z + 1,
		}, stage)
		Util.applyImage(img, custom, true, 0)
		return stage, "custom", { name = "Custom" }, img
	end

	local key, data = AnimeArt.ResolveHero(preset or "camellya")
	Util.addFeatheredGlow(stage, "BrandAura", UDim2.fromScale(0.50, 0.54), 196, 196, Color3.fromHex(data.aura or "#FB7185"), 5, 0.985, 0.76, z)

	local img = create("ImageLabel", {
		Name = "BrandAnimeImage",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, data.brandOx or 0, 0, data.brandOy or 0),
		Size = UDim2.fromOffset(data.brandW or 232, data.brandH or 320),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z + 1,
	}, stage)
	Util.applyImage(img, data.url, true, 0)

	return stage, key, data, img
end

function AnimeArt.Card(parent, preset, zBase, imageOverride)
	local z = zBase or 11
	local key = string.lower(tostring(preset or "changli"))
	local data = AnimeArt.CardPresets[key] or AnimeArt.CardPresets.changli

	local bg = create("Frame", {
		Name = "CardArtBg",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = z,
	}, parent)
	gradient(bg, 140, {
		ColorSequenceKeypoint.new(0, Color3.fromHex(data.top or "#261014")),
		ColorSequenceKeypoint.new(1, Color3.fromHex(data.bot or "#5C1B24")),
	})

	if data.glow then
		Util.addFeatheredGlow(bg, "ToneGlow", UDim2.fromScale(0.65, 0.28), 160, 140, Color3.fromHex(data.glow), 4, 0.97, 0.78, z + 1)
	end

	local custom = normalizeOverride(imageOverride)
	local img = create("ImageLabel", {
		Name = "CardImage",
		AnchorPoint = Vector2.new(0.5, custom and 0.5 or 0),
		Position = UDim2.new(0.5, 0, custom and 0.5 or 0, custom and 0 or (data.offsetY or 0)),
		Size = UDim2.new(1.02, 0, custom and 1.02 or (data.scaleH or 1.20), 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z + 2,
	}, bg)
	Util.applyImage(img, custom or data.url, true, 0)

	return bg
end

function AnimeArt.Thumb(parent, preset, zBase, imageOverride)
	local z = zBase or 10
	local key = string.lower(tostring(preset or "changli"))
	if key == "random" then
		key = AnimeArt.RandomThumb()
	end
	local data = AnimeArt.ThumbPresets[key] or AnimeArt.ThumbPresets.changli
	local parentCorner = parent and parent:FindFirstChildOfClass("UICorner")
	local rad = parentCorner and parentCorner.CornerRadius or UDim.new(0, 12)

	local bg = create("Frame", {
		Name = "ThumbArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = z,
	}, parent)
	create("UICorner", { CornerRadius = rad }, bg)
	gradient(bg, 135, {
		ColorSequenceKeypoint.new(0, Color3.fromHex(data.top or "#3D1B1D")),
		ColorSequenceKeypoint.new(1, Color3.fromHex(data.bot or "#2A1214")),
	})

	local custom = normalizeOverride(imageOverride)
	local img = create("ImageLabel", {
		Name = "ThumbImage",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.fromScale(1.18, 1.52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z + 1,
	}, bg)
	create("UICorner", { CornerRadius = rad }, img)
	Util.applyImage(img, custom or data.url, true, 0)

	return bg
end

function AnimeArt.Avatar(parent, index, px, zBase, imageOverride)
	local z = zBase or 7
	local count = #AnimeArt.AvatarPresets
	local idx
	if index == "random" then
		idx = AnimeArt.RandomAvatar()
	else
		idx = ((math.max(1, math.floor(tonumber(index) or 1)) - 1) % count) + 1
	end
	local data = AnimeArt.AvatarPresets[idx]

	local canvas = create("Frame", {
		Name = "AnimeAvatar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(px or 34, px or 34),
		BackgroundColor3 = Color3.fromHex(data.bg or "#3B1A1C"),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = z,
	}, parent)
	corner(canvas, 999)

	local custom = normalizeOverride(imageOverride)
	local img = create("ImageLabel", {
		Name = "AvatarImage",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, data.offsetY or 0, 0),
		Size = UDim2.fromScale(data.zoom or 1.25, data.fitH or 1.65),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z + 1,
	}, canvas)
	corner(img, 999)
	Util.applyImage(img, custom or data.url, true, 0)

	return canvas
end

AnimeArt.ThemeCharacters = {
	crimson = { brand = "camellya", heroes = { "camellya", "sukuna", "kurumi" }, label = "Camellya" },
	bloodmoon = { brand = "ellen", heroes = { "ellen", "phrolova", "makima" }, label = "Ellen Joe" },
	burgundy = { brand = "blade", heroes = { "blade", "carlotta", "yinlin" }, label = "Blade" },
	scarlet = { brand = "changli", heroes = { "changli", "lupa", "archer" }, label = "Changli" },
	sakura = { brand = "aihoshino", heroes = { "aihoshino", "mitsuri", "evernight" }, label = "Ai Hoshino" },
	amethyst = { brand = "acheron", heroes = { "acheron", "cantarella", "shinobu" }, label = "Acheron" },
	lavender = { brand = "castorice", heroes = { "castorice", "kafka", "frieren" }, label = "Castorice" },
	midnight = { brand = "jinwoo", heroes = { "jinwoo", "yuta", "giyu" }, label = "Sung Jin-Woo" },
	cyber = { brand = "gojo", heroes = { "gojo", "shorekeeper", "miyabi" }, label = "Satoru Gojo" },
	frost = { brand = "jingliu", heroes = { "jingliu", "cartethyia", "rem" }, label = "Jingliu" },
	emerald = { brand = "jiyan", heroes = { "jiyan", "feixiao", "muichiro" }, label = "Jiyan" },
	sunset = { brand = "rengoku", heroes = { "rengoku", "burnice", "gilgamesh" }, label = "Kyojuro Rengoku" },
	obsidian = { brand = "toji", heroes = { "toji", "zani", "evelyn" }, label = "Toji Fushiguro" },
	monochrome = { brand = "twob", heroes = { "twob", "jinhsi", "phainon" }, label = "2B (YoRHa)" },
}

function AnimeArt.ForTheme(themeKey)
	local k = string.lower(tostring(themeKey or "crimson"))
	return AnimeArt.ThemeCharacters[k] or AnimeArt.ThemeCharacters.crimson
end

function AnimeArt.GetCharacterName(key)
	local k = string.lower(tostring(key or ""))
	if AnimeArt.LegacyAliases and AnimeArt.LegacyAliases[k] then
		k = AnimeArt.LegacyAliases[k]
	end
	for _, info in pairs(AnimeArt.ThemeCharacters) do
		if info.brand == k then
			return info.label
		end
	end
	local preset = AnimeArt.HeroPresets and AnimeArt.HeroPresets[k]
	if type(preset) == "table" and preset.name then
		return tostring(preset.name)
	end
	return k ~= "" and (k:sub(1, 1):upper() .. k:sub(2)) or "Anime"
end

return AnimeArt

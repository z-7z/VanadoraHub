local Util = require(script.Parent.Util)

local create, corner, gradient = Util.create, Util.corner, Util.gradient

local AnimeArt = {}

AnimeArt.AssetBase = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/assets/"
AnimeArt.LogoUrl = AnimeArt.AssetBase .. "vanadora_logo.png?v=16"
AnimeArt.WordmarkUrl = AnimeArt.AssetBase .. "vanadora_wordmark.png?v=16"
AnimeArt.StatRingUrl = AnimeArt.AssetBase .. "stat_ring.png"

AnimeArt.HeroPresets = {
	ellen = {
		name = "Ellen Joe",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/e3/Agent_Ellen_Joe_Portrait.png/revision/latest/scale-to-width-down/1200?cb=20241007222138",
		aura = "#FB7185",
		w = 290,
		h = 370,
		ox = 6,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -4,
		brandOy = -4,
	},
	miyabi = {
		name = "Hoshimi Miyabi",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/da/Agent_Hoshimi_Miyabi_Portrait.png/revision/latest/scale-to-width-down/1200?cb=20250329051641",
		aura = "#7DD3FC",
		w = 290,
		h = 370,
		ox = 6,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	vivian = {
		name = "Vivian Banshee",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/f/f5/Agent_Vivian_Banshee_Portrait.png/revision/latest/scale-to-width-down/1200?cb=20250423003356",
		aura = "#C4B5FD",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	evelyn = {
		name = "Evelyn Chevalier",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d2/Agent_Evelyn_Chevalier_Portrait.png/revision/latest/scale-to-width-down/1200?cb=20250212182125",
		aura = "#FDE68A",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	astra = {
		name = "Astra Yao",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/4/44/Agent_Astra_Yao_Portrait.png/revision/latest?cb=20250122022513",
		aura = "#FCA5A5",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	burnice = {
		name = "Burnice White",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d1/Agent_Burnice_White_Portrait.png/revision/latest/scale-to-width-down/1200?cb=20241016140944",
		aura = "#FDBA74",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	jane = {
		name = "Jane Doe",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/1/11/Agent_Jane_Doe_Portrait.png/revision/latest?cb=20240904165715",
		aura = "#F43F5E",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	nicole = {
		name = "Nicole Demara",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/7/7a/Agent_Nicole_Demara_Portrait.png/revision/latest?cb=20240707011646",
		aura = "#F9A8D4",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	zhuyuan = {
		name = "Zhu Yuan",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/0/07/Agent_Zhu_Yuan_Portrait.png/revision/latest?cb=20240708205906",
		aura = "#93C5FD",
		w = 290,
		h = 370,
		ox = 4,
		oy = -2,
		brandW = 248,
		brandH = 318,
		brandOx = -2,
		brandOy = -2,
	},
	chisato = {
		name = "Chisato Nishikigi",
		url = "https://static.wikia.nocookie.net/lycoris-recoil/images/3/31/Chisato_Nishikigi.png/revision/latest?cb=20220621164004",
		aura = "#FB7185",
		w = 266,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	takina = {
		name = "Takina Inoue",
		url = "https://static.wikia.nocookie.net/lycoris-recoil/images/e/e1/Takina_Inoue.png/revision/latest?cb=20220621164845",
		aura = "#A5B4FC",
		w = 266,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	yor = {
		name = "Yor Forger",
		url = "https://static.wikia.nocookie.net/spy-x-family9171/images/5/53/Yor_Forger_Anime_3.png/revision/latest?cb=20211031154658",
		aura = "#FDA4AF",
		w = 266,
		h = 420,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 348,
		brandOx = 0,
		brandOy = 2,
	},
	anya = {
		name = "Anya Forger",
		url = "https://static.wikia.nocookie.net/spy-x-family9171/images/f/ff/Anya_Forger_Anime.png/revision/latest?cb=20230112004645",
		aura = "#FBCFE8",
		w = 260,
		h = 375,
		ox = 2,
		oy = 4,
		brandW = 218,
		brandH = 310,
		brandOx = 0,
		brandOy = 2,
	},
	makima = {
		name = "Makima",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/5/54/Makima_Reze_Arc_anime_design.png/revision/latest?cb=20250323073730",
		aura = "#F9A8D4",
		w = 264,
		h = 420,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 348,
		brandOx = 0,
		brandOy = 2,
	},
	reze = {
		name = "Reze",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/8/8a/Reze_Reze_Arc_anime_design.png/revision/latest?cb=20250323073718",
		aura = "#C4B5FD",
		w = 264,
		h = 420,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 348,
		brandOx = 0,
		brandOy = 2,
	},
	power = {
		name = "Power",
		url = "https://static.wikia.nocookie.net/chainsaw-man/images/a/ac/Power_anime_design_2.png/revision/latest?cb=20231006042039",
		aura = "#FECACA",
		w = 264,
		h = 420,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 348,
		brandOx = 0,
		brandOy = 2,
	},
	frieren = {
		name = "Frieren",
		url = "https://static.wikia.nocookie.net/frieren/images/3/35/Frieren_anime_profile.png/revision/latest?cb=20230521074853",
		aura = "#C7D2FE",
		w = 258,
		h = 330,
		ox = 2,
		oy = 4,
		brandW = 216,
		brandH = 268,
		brandOx = 0,
		brandOy = 4,
	},
	fern = {
		name = "Fern",
		url = "https://static.wikia.nocookie.net/frieren/images/3/3a/Fern_anime_profile.png/revision/latest?cb=20230807091524",
		aura = "#DDD6FE",
		w = 258,
		h = 330,
		ox = 2,
		oy = 4,
		brandW = 216,
		brandH = 268,
		brandOx = 0,
		brandOy = 4,
	},
	shinobu = {
		name = "Shinobu Kocho",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/e/e5/Shinobu_anime.png/revision/latest/scale-to-width-down/1200?cb=20241010231126",
		aura = "#C4B5FD",
		w = 268,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 226,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	mitsuri = {
		name = "Mitsuri Kanroji",
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/7/74/Mitsuri_anime.png/revision/latest/scale-to-width-down/1200?cb=20230614072150",
		aura = "#FBCFE8",
		w = 268,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 226,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	rem = {
		name = "Rem",
		url = "https://static.wikia.nocookie.net/rezero/images/c/c5/Rem_Anime_Season_3_Design.png/revision/latest?cb=20240607005514",
		aura = "#93C5FD",
		w = 264,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	emilia = {
		name = "Emilia",
		url = "https://static.wikia.nocookie.net/rezero/images/f/fd/Emilia_Anime_Season_3_Design.png/revision/latest?cb=20240606161933",
		aura = "#DDD6FE",
		w = 264,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 222,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	bocchi = {
		name = "Hitori Gotoh",
		url = "https://static.wikia.nocookie.net/bocchi-the-rock/images/9/98/Hitori_Gotoh_Character_Design_2.png/revision/latest?cb=20220915114341",
		aura = "#F9A8D4",
		w = 264,
		h = 410,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 340,
		brandOx = 0,
		brandOy = 2,
	},
	kurumi = {
		name = "Kurumi Tokisaki",
		url = "https://static.wikia.nocookie.net/date-a-live/images/7/7c/Charakurumi4_0.png/revision/latest?cb=20141024042045",
		aura = "#FB7185",
		w = 268,
		h = 405,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 336,
		brandOx = 0,
		brandOy = 2,
	},
	chahaein = {
		name = "Cha Hae-In",
		url = "https://static.wikia.nocookie.net/solo-leveling/images/2/2a/Cha_Hae-In_Anime.png/revision/latest?cb=20240211120027",
		aura = "#FDE68A",
		w = 276,
		h = 370,
		ox = 2,
		oy = 2,
		brandW = 232,
		brandH = 308,
		brandOx = 0,
		brandOy = 2,
	},
	nobara = {
		name = "Nobara Kugisaki",
		url = "https://static.wikia.nocookie.net/jujutsu-kaisen/images/d/dd/Nobara_Kugisaki_%28Anime_2%29.png/revision/latest?cb=20240621133809",
		aura = "#FDBA74",
		w = 264,
		h = 420,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 348,
		brandOx = 0,
		brandOy = 2,
	},
	sparkle = {
		name = "Sparkle",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/2/21/Character_Sparkle_Portrait.png/revision/latest?cb=20240302223027",
		aura = "#FB7185",
		w = 276,
		h = 330,
		ox = 2,
		oy = 2,
		brandW = 232,
		brandH = 278,
		brandOx = 0,
		brandOy = 2,
	},
	kafka = {
		name = "Kafka",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/3/3f/Character_Kafka_Portrait.png/revision/latest?cb=20240418074410",
		aura = "#C084FC",
		w = 262,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	acheron = {
		name = "Acheron",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/7/79/Character_Acheron_Portrait.png/revision/latest?cb=20240327022038",
		aura = "#A78BFA",
		w = 272,
		h = 398,
		ox = 2,
		oy = 2,
		brandW = 228,
		brandH = 334,
		brandOx = 0,
		brandOy = 2,
	},
	firefly = {
		name = "Firefly",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/9/9d/Character_Firefly_Portrait.png/revision/latest?cb=20240619155908",
		aura = "#6EE7B7",
		w = 278,
		h = 352,
		ox = 2,
		oy = 2,
		brandW = 234,
		brandH = 296,
		brandOx = 0,
		brandOy = 2,
	},
	robin = {
		name = "Robin",
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/c/c2/Character_Robin_Portrait.png/revision/latest?cb=20240525041256",
		aura = "#DDD6FE",
		w = 280,
		h = 330,
		ox = 2,
		oy = 2,
		brandW = 236,
		brandH = 280,
		brandOx = 0,
		brandOy = 2,
	},
	arlecchino = {
		name = "Arlecchino",
		url = "https://static.wikia.nocookie.net/gensin-impact/images/3/37/Arlecchino_Portrait.png/revision/latest?cb=20260302150150",
		aura = "#F43F5E",
		w = 278,
		h = 336,
		ox = 2,
		oy = 2,
		brandW = 234,
		brandH = 284,
		brandOx = 0,
		brandOy = 2,
	},
	anby = {
		name = "Anby Demara",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/b/bd/Agent_Anby_Demara_Portrait.png/revision/latest?cb=20240706234414",
		aura = "#34D399",
		w = 272,
		h = 385,
		ox = 2,
		oy = 2,
		brandW = 228,
		brandH = 324,
		brandOx = 0,
		brandOy = 2,
	},
	rina = {
		name = "Alexandrina",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/4/40/Agent_Alexandrina_Sebastiane_Portrait.png/revision/latest?cb=20240707002357",
		aura = "#E2E8F0",
		w = 276,
		h = 376,
		ox = 2,
		oy = 2,
		brandW = 232,
		brandH = 318,
		brandOx = 0,
		brandOy = 2,
	},
	yanagi = {
		name = "Tsukishiro Yanagi",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/c/cb/Agent_Tsukishiro_Yanagi_Portrait.png/revision/latest?cb=20241106030347",
		aura = "#F9A8D4",
		w = 270,
		h = 392,
		ox = 2,
		oy = 2,
		brandW = 226,
		brandH = 330,
		brandOx = 0,
		brandOy = 2,
	},
	caesar = {
		name = "Caesar King",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/b/b8/Agent_Caesar_King_Portrait.png/revision/latest?cb=20240925031439",
		aura = "#FB7185",
		w = 274,
		h = 384,
		ox = 2,
		oy = 2,
		brandW = 230,
		brandH = 324,
		brandOx = 0,
		brandOy = 2,
	},
	trigger = {
		name = "Trigger",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/a/a4/Agent_Trigger_Portrait.png/revision/latest?cb=20250402114449",
		aura = "#FCD34D",
		w = 266,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 224,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
	qingyi = {
		name = "Qingyi",
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d3/Agent_Qingyi_Portrait.png/revision/latest?cb=20251022204525",
		aura = "#67E8F9",
		w = 262,
		h = 415,
		ox = 2,
		oy = 2,
		brandW = 220,
		brandH = 344,
		brandOx = 0,
		brandOy = 2,
	},
}

AnimeArt.PortraitKeys = {
	"ellen",
	"miyabi",
	"vivian",
	"evelyn",
	"astra",
	"burnice",
	"jane",
	"nicole",
	"zhuyuan",
	"chisato",
	"takina",
	"yor",
	"anya",
	"makima",
	"reze",
	"power",
	"frieren",
	"fern",
	"shinobu",
	"mitsuri",
	"rem",
	"emilia",
	"bocchi",
	"kurumi",
	"chahaein",
	"nobara",
	"sparkle",
	"kafka",
	"acheron",
	"firefly",
	"robin",
	"arlecchino",
	"anby",
	"rina",
	"yanagi",
	"caesar",
	"trigger",
	"qingyi",
}

AnimeArt.CardPresets = {
	changli = {
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d2/Changli_Full_Sprite.png/revision/latest?cb=20240723101836",
		top = "#3A1315",
		bot = "#7F1D1D",
		glow = "#FB7185",
		scaleH = 1.24,
		offsetY = 0,
	},
	camellya = {
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d4/Camellya_Full_Sprite.png/revision/latest?cb=20241210024027",
		top = "#26101B",
		bot = "#6B122C",
		glow = "#F43F5E",
		scaleH = 1.24,
		offsetY = 0,
	},
	zerotwo = {
		url = "https://static.wikia.nocookie.net/darling-in-the-franxx/images/6/62/Zero_Two_Combat_Suit.png/revision/latest?cb=20180602115128",
		top = "#3A1019",
		bot = "#9F1239",
		glow = "#FDA4AF",
		scaleH = 1.18,
		offsetY = 0,
	},
	marin = {
		url = "https://static.wikia.nocookie.net/sono-bisque-doll-wa-koi-wo-suru/images/9/96/Marin_Kitagawa_Anime_Infobox.png/revision/latest?cb=20230828040806",
		top = "#32161E",
		bot = "#881337",
		glow = "#FBCFE8",
		scaleH = 1.16,
		offsetY = 0,
	},
	kurumi = {
		url = "https://static.wikia.nocookie.net/date-a-live/images/7/7c/Charakurumi4_0.png/revision/latest?cb=20141024042045",
		top = "#1D0E14",
		bot = "#5B1424",
		glow = "#FB7185",
		scaleH = 1.16,
		offsetY = 0,
	},
	esdeath = {
		url = "https://static.wikia.nocookie.net/akamegakill/images/0/05/Esdeath.png/revision/latest?cb=20140704143840",
		top = "#111A2E",
		bot = "#1E3A5F",
		glow = "#93C5FD",
		scaleH = 1.12,
		offsetY = 0,
	},
}
AnimeArt.CardPresets.samurai = AnimeArt.CardPresets.changli
AnimeArt.CardPresets.solar = AnimeArt.CardPresets.zerotwo
AnimeArt.CardPresets.void = AnimeArt.CardPresets.camellya
AnimeArt.CardPresets.chainsaw = AnimeArt.CardPresets.kurumi

AnimeArt.ThumbPresets = {
	changli = {
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d2/Changli_Full_Sprite.png/revision/latest?cb=20240723101836",
		top = "#5C1B1E",
		bot = "#B91C1C",
		centered = false,
	},
	camellya = {
		url = "https://static.wikia.nocookie.net/wutheringwaves/images/d/d4/Camellya_Full_Sprite.png/revision/latest?cb=20241210024027",
		top = "#3B1122",
		bot = "#9F1239",
		centered = false,
	},
	ellen = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/ed/Agent_Ellen_Joe_Icon.png/revision/latest?cb=20251215071723",
		top = "#45131A",
		bot = "#881337",
		centered = true,
	},
	miyabi = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/9/94/Agent_Hoshimi_Miyabi_Icon.png/revision/latest?cb=20251124024758",
		top = "#14243B",
		bot = "#1E3A5F",
		centered = true,
	},
	astra = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/b/b8/Agent_Astra_Yao_Icon.png/revision/latest?cb=20251125002054",
		top = "#4A181A",
		bot = "#991B1B",
		centered = true,
	},
	vivian = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d5/Agent_Vivian_Banshee_Icon.png/revision/latest?cb=20251124030057",
		top = "#271746",
		bot = "#5B21B6",
		centered = true,
	},
	burnice = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/f/f9/Agent_Burnice_White_Icon.png/revision/latest?cb=20241019195418",
		top = "#5C2113",
		bot = "#C2410C",
		centered = true,
	},
	evelyn = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/1/17/Agent_Evelyn_Chevalier_Icon.png/revision/latest?cb=20250123234408",
		top = "#422014",
		bot = "#92400E",
		centered = true,
	},
	jane = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/e7/Agent_Jane_Doe_Icon.png/revision/latest?cb=20241226185547",
		top = "#36121A",
		bot = "#7F1D1D",
		centered = true,
	},
	nicole = {
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/2/21/Agent_Nicole_Demara_Icon.png/revision/latest?cb=20241226184348",
		top = "#4A1530",
		bot = "#BE185D",
		centered = true,
	},
	acheron = {
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/2/24/Character_Acheron_Icon.png/revision/latest?cb=20240605043757",
		top = "#1E1538",
		bot = "#4C1D95",
		centered = true,
	},
	zerotwo = {
		url = "https://static.wikia.nocookie.net/darling-in-the-franxx/images/6/62/Zero_Two_Combat_Suit.png/revision/latest?cb=20180602115128",
		top = "#4C1120",
		bot = "#BE123C",
		centered = true,
	},
	marin = {
		url = "https://static.wikia.nocookie.net/sono-bisque-doll-wa-koi-wo-suru/images/9/96/Marin_Kitagawa_Anime_Infobox.png/revision/latest?cb=20230828040806",
		top = "#4A192C",
		bot = "#9D174D",
		centered = true,
	},
	nezuko = {
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/0/0e/Nezuko_anime_right_face.png/revision/latest?cb=20241228000758",
		top = "#4D1728",
		bot = "#9D174D",
		centered = true,
	},
	kurumi = {
		url = "https://static.wikia.nocookie.net/date-a-live/images/7/7c/Charakurumi4_0.png/revision/latest?cb=20141024042045",
		top = "#261016",
		bot = "#7F1D1D",
		centered = true,
	},
	esdeath = {
		url = "https://static.wikia.nocookie.net/akamegakill/images/0/05/Esdeath.png/revision/latest?cb=20140704143840",
		top = "#172554",
		bot = "#1D4ED8",
		centered = true,
	},
}
AnimeArt.ThumbPresets.kitsune = AnimeArt.ThumbPresets.changli
AnimeArt.ThumbPresets.slayer = AnimeArt.ThumbPresets.miyabi
AnimeArt.ThumbPresets.pirate = AnimeArt.ThumbPresets.astra
AnimeArt.ThumbPresets.shadow = AnimeArt.ThumbPresets.camellya
AnimeArt.ThumbPresets.jujutsu = AnimeArt.ThumbPresets.vivian
AnimeArt.ThumbPresets.mugen = AnimeArt.ThumbPresets.burnice
AnimeArt.ThumbPresets.chainsaw = AnimeArt.ThumbPresets.zerotwo

AnimeArt.ThumbKeys = {
	"changli",
	"camellya",
	"ellen",
	"miyabi",
	"astra",
	"vivian",
	"burnice",
	"evelyn",
	"jane",
	"nicole",
	"acheron",
	"zerotwo",
	"marin",
	"nezuko",
	"kurumi",
	"esdeath",
}

AnimeArt.AvatarPresets = {
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/ed/Agent_Ellen_Joe_Icon.png/revision/latest?cb=20251215071723",
		bg = "#3B151B",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/9/94/Agent_Hoshimi_Miyabi_Icon.png/revision/latest?cb=20251124024758",
		bg = "#1A2B42",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/b/b8/Agent_Astra_Yao_Icon.png/revision/latest?cb=20251125002054",
		bg = "#4A1B1D",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/kimetsu-no-yaiba/images/0/0e/Nezuko_anime_right_face.png/revision/latest?cb=20241228000758",
		bg = "#FCE7F3",
		zoom = 1.14,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/d/d5/Agent_Vivian_Banshee_Icon.png/revision/latest?cb=20251124030057",
		bg = "#2C1D4F",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/f/f9/Agent_Burnice_White_Icon.png/revision/latest?cb=20241019195418",
		bg = "#4A2116",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/1/17/Agent_Evelyn_Chevalier_Icon.png/revision/latest?cb=20250123234408",
		bg = "#3D2218",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/e/e7/Agent_Jane_Doe_Icon.png/revision/latest?cb=20241226185547",
		bg = "#36141C",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/2/21/Agent_Nicole_Demara_Icon.png/revision/latest?cb=20241226184348",
		bg = "#4A1832",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/houkai-star-rail/images/2/24/Character_Acheron_Icon.png/revision/latest?cb=20240605043757",
		bg = "#241940",
		zoom = 1.06,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/darling-in-the-franxx/images/6/62/Zero_Two_Combat_Suit.png/revision/latest?cb=20180602115128",
		bg = "#FFE4E6",
		zoom = 1.08,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/sono-bisque-doll-wa-koi-wo-suru/images/9/96/Marin_Kitagawa_Anime_Infobox.png/revision/latest?cb=20230828040806",
		bg = "#FCE7F3",
		zoom = 1.08,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/frieren/images/3/35/Frieren_anime_profile.png/revision/latest?cb=20230521074853",
		bg = "#E0E7FF",
		zoom = 1.24,
		fitH = 1.65,
		offsetY = -0.02,
	},
	{
		url = "https://static.wikia.nocookie.net/frieren/images/3/3a/Fern_anime_profile.png/revision/latest?cb=20230807091524",
		bg = "#EDE9FE",
		zoom = 1.24,
		fitH = 1.65,
		offsetY = -0.02,
	},
	{
		url = "https://static.wikia.nocookie.net/akamegakill/images/0/05/Esdeath.png/revision/latest?cb=20140704143840",
		bg = "#DBEAFE",
		zoom = 1.08,
		centered = true,
	},
	{
		url = "https://static.wikia.nocookie.net/zenless-zone-zero/images/f/fb/Agent_Zhu_Yuan_Icon.png/revision/latest?cb=20251124072127",
		bg = "#1D2A44",
		zoom = 1.06,
		centered = true,
	},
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
		return pool[1] or "ellen"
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
	local key = string.lower(tostring(preset or "ellen"))
	if key == "random" or not AnimeArt.HeroPresets[key] then
		if key == "random" then
			key = AnimeArt.RandomHero()
		else
			key = "ellen"
		end
	end
	return key, AnimeArt.HeroPresets[key]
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

	-- 4. All thumbnails & avatars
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
	if o.concurrency == nil then o.concurrency = 6 end
	if o.preloadGPU == nil then o.preloadGPU = true end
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

	local key, data = AnimeArt.ResolveHero(preset or "miyabi")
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
		ScaleType = Enum.ScaleType.Crop,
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
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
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
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = z + 1,
	}, canvas)
	corner(img, 999)
	Util.applyImage(img, custom or data.url, true, 0)

	return canvas
end

AnimeArt.ThemeCharacters = {
	crimson = { brand = "kurumi", heroes = { "kurumi", "ellen", "arlecchino" }, label = "Kurumi Tokisaki" },
	bloodmoon = { brand = "ellen", heroes = { "ellen", "yor", "jane" }, label = "Ellen Joe" },
	burgundy = { brand = "miyabi", heroes = { "ellen", "astra", "chisato" }, label = "Hoshimi Miyabi" },
	scarlet = { brand = "chisato", heroes = { "chisato", "makima", "sparkle" }, label = "Chisato Nishikigi" },
	sakura = { brand = "mitsuri", heroes = { "mitsuri", "bocchi", "nicole" }, label = "Mitsuri Kanroji" },
	amethyst = { brand = "acheron", heroes = { "acheron", "kafka", "vivian" }, label = "Acheron" },
	lavender = { brand = "shinobu", heroes = { "shinobu", "fern", "robin" }, label = "Shinobu Kocho" },
	midnight = { brand = "rem", heroes = { "rem", "takina", "zhuyuan" }, label = "Rem" },
	cyber = { brand = "zhuyuan", heroes = { "zhuyuan", "miyabi", "rem" }, label = "Zhu Yuan" },
	frost = { brand = "frieren", heroes = { "frieren", "emilia", "robin" }, label = "Frieren" },
	emerald = { brand = "firefly", heroes = { "firefly", "reze", "zhuyuan" }, label = "Firefly" },
	sunset = { brand = "burnice", heroes = { "burnice", "nobara", "power" }, label = "Burnice White" },
	obsidian = { brand = "chahaein", heroes = { "chahaein", "evelyn", "firefly" }, label = "Cha Hae-In" },
	monochrome = { brand = "arlecchino", heroes = { "arlecchino", "takina", "yor" }, label = "Arlecchino" },
}

function AnimeArt.ForTheme(themeKey)
	local k = string.lower(tostring(themeKey or "burgundy"))
	return AnimeArt.ThemeCharacters[k] or AnimeArt.ThemeCharacters.burgundy
end

function AnimeArt.GetCharacterName(key)
	local k = string.lower(tostring(key or ""))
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

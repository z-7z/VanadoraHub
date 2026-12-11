local Theme = {}

-- `typeof` is Roblox-only: it is either absent or reports "table" outside Studio.
-- Keep a structural Color3 predicate so this module loads and unit-tests in plain
-- Luau without changing behaviour on Roblox.
local _rbxTypeof = typeof
local function isColor3(v)
	if type(v) ~= "table" and type(v) ~= "userdata" then
		return false
	end
	if _rbxTypeof then
		local ok, tag = pcall(_rbxTypeof, v)
		if ok and tag == "Color3" then
			return true
		end
	end
	local r, g, b = v.R, v.G, v.B
	return type(r) == "number" and type(g) == "number" and type(b) == "number"
end

local function hex(s)
	local clean = tostring(s or "#000000"):gsub("^#", "")
	if #clean == 3 then
		clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
	end
	local r = tonumber(clean:sub(1, 2), 16) or 0
	local g = tonumber(clean:sub(3, 4), 16) or 0
	local b = tonumber(clean:sub(5, 6), 16) or 0
	return Color3.fromRGB(r, g, b)
end

Theme.Order = {
	"crimson",
	"bloodmoon",
	"burgundy",
	"scarlet",
	"sakura",
	"amethyst",
	"lavender",
	"midnight",
	"cyber",
	"frost",
	"emerald",
	"sunset",
	"obsidian",
	"monochrome",
	"aqua",
	"citrine",
	"coralreef",
	"prism",
	"verdant",
	"rosegold",
}

Theme.ColorKeys = {
	"shellTop",
	"shellMid",
	"shellBot",
	"shellStroke",
	"railTop",
	"railBot",
	"cardTop",
	"cardBot",
	"cardInner",
	"cardHover",
	"statTop",
	"statBot",
	"searchBg",
	"iconBtn",
	"heroTop",
	"heroMid",
	"heroBot",
	"waveLeft",
	"waveRight",
	"coral",
	"coralDeep",
	"coralSoft",
	"cream",
	"creamDark",
	"violet",
	"violetSoft",
	"textSoft",
	"textMuted",
	"textDim",
	"border",
	"borderSoft",
	"divider",
	"dashed",
	"tagBg",
}

Theme.Presets = {
	crimson = {
		name = "Crimson Noir",
		palette = "Red & Black",
		character = "camellya",
		characterName = "Camellya",
		heroes = { "camellya", "sukuna", "kurumi" },
		shellTop = hex("#1A0A0D"),
		shellMid = hex("#130709"),
		shellBot = hex("#0D0406"),
		shellStroke = hex("#5E1B24"),
		railTop = hex("#120608"),
		railBot = hex("#0A0305"),
		cardTop = hex("#17080B"),
		cardBot = hex("#0F0507"),
		cardInner = hex("#0A0304"),
		cardHover = hex("#260D12"),
		statTop = hex("#1B090E"),
		statBot = hex("#100508"),
		searchBg = hex("#210A0E"),
		iconBtn = hex("#15070A"),
		heroTop = hex("#E11D48"),
		heroMid = hex("#BE123C"),
		heroBot = hex("#881337"),
		waveLeft = hex("#F43F5E"),
		waveRight = hex("#9F1239"),
		coral = hex("#F43F5E"),
		coralDeep = hex("#BE123C"),
		coralSoft = hex("#FB7185"),
		cream = hex("#FDE68A"),
		creamDark = hex("#190609"),
		violet = hex("#C084FC"),
		violetSoft = hex("#E9D5FF"),
		green = hex("#4ADE80"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#F7DADE"),
		textMuted = hex("#B5848C"),
		textDim = hex("#7E545B"),
		border = hex("#F995A6"),
		borderSoft = hex("#6f1e2c"),
		divider = hex("#4a161f"),
		dashed = hex("#FBB6C2"),
		tagBg = hex("#5C1321"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	bloodmoon = {
		name = "Blood & Onyx",
		palette = "Black & Ruby",
		character = "ellen",
		characterName = "Ellen Joe",
		heroes = { "ellen", "phrolova", "makima" },
		shellTop = hex("#16080B"),
		shellMid = hex("#100508"),
		shellBot = hex("#090304"),
		shellStroke = hex("#4E1721"),
		railTop = hex("#0E0406"),
		railBot = hex("#080203"),
		cardTop = hex("#140609"),
		cardBot = hex("#0C0305"),
		cardInner = hex("#070203"),
		cardHover = hex("#230B10"),
		statTop = hex("#17080C"),
		statBot = hex("#0D0407"),
		searchBg = hex("#1B080D"),
		iconBtn = hex("#110508"),
		heroTop = hex("#DC2626"),
		heroMid = hex("#B91C1C"),
		heroBot = hex("#7F1D1D"),
		waveLeft = hex("#EF4444"),
		waveRight = hex("#991B1B"),
		coral = hex("#EF4444"),
		coralDeep = hex("#B91C1C"),
		coralSoft = hex("#F87171"),
		cream = hex("#FFE4E6"),
		creamDark = hex("#180608"),
		violet = hex("#FB7185"),
		violetSoft = hex("#FDA4AF"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#F59E0B"),
		red = hex("#F87171"),
		text = hex("#FFFFFF"),
		textSoft = hex("#F3D5D8"),
		textMuted = hex("#A9797F"),
		textDim = hex("#754E53"),
		border = hex("#F69898"),
		borderSoft = hex("#6C1F21"),
		divider = hex("#461518"),
		dashed = hex("#F9B8B8"),
		tagBg = hex("#52121B"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	burgundy = {
		name = "Burgundy Velvet",
		palette = "Burgundy & Coral",
		character = "blade",
		characterName = "Blade",
		heroes = { "blade", "carlotta", "yinlin" },
		shellTop = hex("#592A2B"),
		shellMid = hex("#4D2324"),
		shellBot = hex("#451E1F"),
		shellStroke = hex("#6D3839"),
		railTop = hex("#2D1516"),
		railBot = hex("#231011"),
		cardTop = hex("#2E1516"),
		cardBot = hex("#241011"),
		cardInner = hex("#1F0E0F"),
		cardHover = hex("#3A1C1D"),
		statTop = hex("#2D171B"),
		statBot = hex("#211114"),
		searchBg = hex("#3E1D1E"),
		iconBtn = hex("#281314"),
		heroTop = hex("#E35C54"),
		heroMid = hex("#D14D47"),
		heroBot = hex("#B83E3A"),
		waveLeft = hex("#DC524C"),
		waveRight = hex("#C2423D"),
		coral = hex("#E25A53"),
		coralDeep = hex("#BD3F3A"),
		coralSoft = hex("#FF7B73"),
		cream = hex("#F8EBA7"),
		creamDark = hex("#271314"),
		violet = hex("#8873F6"),
		violetSoft = hex("#B2A4FF"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#F59E0B"),
		red = hex("#F87171"),
		text = hex("#FFFFFF"),
		textSoft = hex("#EEDADA"),
		textMuted = hex("#B08887"),
		textDim = hex("#8A6565"),
		border = hex("#EFA4A0"),
		borderSoft = hex("#76312E"),
		divider = hex("#773534"),
		dashed = hex("#F4C0BE"),
		tagBg = hex("#6C2826"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	scarlet = {
		name = "Scarlet Rose",
		palette = "Scarlet & Cream",
		character = "changli",
		characterName = "Changli",
		heroes = { "changli", "lupa", "archer" },
		shellTop = hex("#441B1E"),
		shellMid = hex("#371518"),
		shellBot = hex("#2B1013"),
		shellStroke = hex("#6B2D32"),
		railTop = hex("#240E10"),
		railBot = hex("#1B0A0C"),
		cardTop = hex("#281012"),
		cardBot = hex("#1D0B0D"),
		cardInner = hex("#16080A"),
		cardHover = hex("#38171B"),
		statTop = hex("#2B1216"),
		statBot = hex("#1E0C0F"),
		searchBg = hex("#351518"),
		iconBtn = hex("#220D0F"),
		heroTop = hex("#F05252"),
		heroMid = hex("#D9383A"),
		heroBot = hex("#B4232A"),
		waveLeft = hex("#F87171"),
		waveRight = hex("#C82832"),
		coral = hex("#F25C54"),
		coralDeep = hex("#C8322E"),
		coralSoft = hex("#FF8A80"),
		cream = hex("#FFF1C1"),
		creamDark = hex("#280F11"),
		violet = hex("#F59E0B"),
		violetSoft = hex("#FCD34D"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#FBE3DF"),
		textMuted = hex("#C49492"),
		textDim = hex("#916867"),
		border = hex("#f8a5a1"),
		borderSoft = hex("#792E2C"),
		divider = hex("#6A292A"),
		dashed = hex("#FAC1BE"),
		tagBg = hex("#6D2226"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	sakura = {
		name = "Sakura Bloom",
		palette = "Pink & Rose Noir",
		character = "aihoshino",
		characterName = "Ai Hoshino",
		heroes = { "aihoshino", "mitsuri", "evernight" },
		shellTop = hex("#2F1625"),
		shellMid = hex("#25111D"),
		shellBot = hex("#1C0C16"),
		shellStroke = hex("#5F2E4B"),
		railTop = hex("#1C0D16"),
		railBot = hex("#140910"),
		cardTop = hex("#22101B"),
		cardBot = hex("#180B13"),
		cardInner = hex("#12080E"),
		cardHover = hex("#321728"),
		statTop = hex("#251120"),
		statBot = hex("#180B15"),
		searchBg = hex("#2C1423"),
		iconBtn = hex("#1D0D17"),
		heroTop = hex("#DB2777"),
		heroMid = hex("#BE185D"),
		heroBot = hex("#9D174D"),
		waveLeft = hex("#F9A8D4"),
		waveRight = hex("#BE185D"),
		coral = hex("#F472B6"),
		coralDeep = hex("#BE185D"),
		coralSoft = hex("#FBCFE8"),
		cream = hex("#D9F99D"),
		creamDark = hex("#210E18"),
		violet = hex("#C084FC"),
		violetSoft = hex("#E9D5FF"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#FCE7F3"),
		textMuted = hex("#C492B0"),
		textDim = hex("#8F647E"),
		border = hex("#F9B1D7"),
		borderSoft = hex("#763759"),
		divider = hex("#5A2A45"),
		dashed = hex("#fbc9e3"),
		tagBg = hex("#612045"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	amethyst = {
		name = "Violet Eclipse",
		palette = "Purple & Black",
		character = "acheron",
		characterName = "Acheron",
		heroes = { "acheron", "cantarella", "shinobu" },
		shellTop = hex("#1B112B"),
		shellMid = hex("#140C21"),
		shellBot = hex("#0E0818"),
		shellStroke = hex("#472C70"),
		railTop = hex("#110A1C"),
		railBot = hex("#0B0613"),
		cardTop = hex("#160E24"),
		cardBot = hex("#0F091A"),
		cardInner = hex("#0A0612"),
		cardHover = hex("#24173B"),
		statTop = hex("#1A102B"),
		statBot = hex("#100A1B"),
		searchBg = hex("#1F1333"),
		iconBtn = hex("#130B20"),
		heroTop = hex("#9333EA"),
		heroMid = hex("#7E22CE"),
		heroBot = hex("#581C87"),
		waveLeft = hex("#A855F7"),
		waveRight = hex("#6B21A8"),
		coral = hex("#A855F7"),
		coralDeep = hex("#7E22CE"),
		coralSoft = hex("#D8B4FE"),
		cream = hex("#FECDD3"),
		creamDark = hex("#160B24"),
		violet = hex("#F43F5E"),
		violetSoft = hex("#FB7185"),
		green = hex("#4ADE80"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#ECE2FA"),
		textMuted = hex("#A592C4"),
		textDim = hex("#726191"),
		border = hex("#CFA2FB"),
		borderSoft = hex("#502a78"),
		divider = hex("#3A2058"),
		dashed = hex("#DEBEFC"),
		tagBg = hex("#431D70"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	lavender = {
		name = "Butterfly Lilac",
		palette = "Lilac & Twilight",
		character = "castorice",
		characterName = "Castorice",
		heroes = { "castorice", "kafka", "frieren" },
		shellTop = hex("#261D3D"),
		shellMid = hex("#1E1631"),
		shellBot = hex("#171126"),
		shellStroke = hex("#524080"),
		railTop = hex("#181229"),
		railBot = hex("#110D1E"),
		cardTop = hex("#1E1633"),
		cardBot = hex("#151025"),
		cardInner = hex("#100C1C"),
		cardHover = hex("#2C214A"),
		statTop = hex("#211938"),
		statBot = hex("#161026"),
		searchBg = hex("#271D42"),
		iconBtn = hex("#1A132C"),
		heroTop = hex("#7C3AED"),
		heroMid = hex("#6D28D9"),
		heroBot = hex("#5B21B6"),
		waveLeft = hex("#C4B5FD"),
		waveRight = hex("#6D28D9"),
		coral = hex("#B794F4"),
		coralDeep = hex("#6D28D9"),
		coralSoft = hex("#DDD6FE"),
		cream = hex("#CCFBF1"),
		creamDark = hex("#1B142E"),
		violet = hex("#5EEAD4"),
		violetSoft = hex("#99F6E4"),
		green = hex("#34D399"),
		blue = hex("#60A5FA"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#EDE9FE"),
		textMuted = hex("#A99EC9"),
		textDim = hex("#766B99"),
		border = hex("#D7C4F9"),
		borderSoft = hex("#5B4880"),
		divider = hex("#463765"),
		dashed = hex("#E4D6FB"),
		tagBg = hex("#422E78"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	midnight = {
		name = "Sapphire Night",
		palette = "Blue & Navy",
		character = "jinwoo",
		characterName = "Sung Jin-Woo",
		heroes = { "jinwoo", "yuta", "giyu" },
		shellTop = hex("#121D33"),
		shellMid = hex("#0D1628"),
		shellBot = hex("#09101E"),
		shellStroke = hex("#28416E"),
		railTop = hex("#0B1322"),
		railBot = hex("#070C17"),
		cardTop = hex("#0F192D"),
		cardBot = hex("#0A1221"),
		cardInner = hex("#070D18"),
		cardHover = hex("#182745"),
		statTop = hex("#111D34"),
		statBot = hex("#0B1324"),
		searchBg = hex("#14223B"),
		iconBtn = hex("#0C1526"),
		heroTop = hex("#3B82F6"),
		heroMid = hex("#2563EB"),
		heroBot = hex("#1D4ED8"),
		waveLeft = hex("#60A5FA"),
		waveRight = hex("#1E40AF"),
		coral = hex("#60A5FA"),
		coralDeep = hex("#2563EB"),
		coralSoft = hex("#93C5FD"),
		cream = hex("#E0F2FE"),
		creamDark = hex("#0B1526"),
		violet = hex("#F472B6"),
		violetSoft = hex("#F9A8D4"),
		green = hex("#34D399"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#DCEBFF"),
		textMuted = hex("#86A1C7"),
		textDim = hex("#587094"),
		border = hex("#A8CEFC"),
		borderSoft = hex("#2f517f"),
		divider = hex("#233B5F"),
		dashed = hex("#C3DDFD"),
		tagBg = hex("#1B3766"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	cyber = {
		name = "Cyber Cyan",
		palette = "Cyan & Dark Slate",
		character = "gojo",
		characterName = "Satoru Gojo",
		heroes = { "gojo", "shorekeeper", "miyabi" },
		shellTop = hex("#0E2029"),
		shellMid = hex("#0A1820"),
		shellBot = hex("#071117"),
		shellStroke = hex("#1F4C5E"),
		railTop = hex("#08141A"),
		railBot = hex("#050D12"),
		cardTop = hex("#0C1C24"),
		cardBot = hex("#081319"),
		cardInner = hex("#050E12"),
		cardHover = hex("#132C38"),
		statTop = hex("#0E212B"),
		statBot = hex("#08151C"),
		searchBg = hex("#112630"),
		iconBtn = hex("#09171E"),
		heroTop = hex("#0891B2"),
		heroMid = hex("#0E7490"),
		heroBot = hex("#155E75"),
		waveLeft = hex("#22D3EE"),
		waveRight = hex("#0E7490"),
		coral = hex("#22D3EE"),
		coralDeep = hex("#0E7490"),
		coralSoft = hex("#67E8F9"),
		cream = hex("#FEF08A"),
		creamDark = hex("#08171F"),
		violet = hex("#818CF8"),
		violetSoft = hex("#A5B4FC"),
		green = hex("#34D399"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#CFFAFE"),
		textMuted = hex("#7DAAB8"),
		textDim = hex("#517885"),
		border = hex("#85E7F6"),
		borderSoft = hex("#156575"),
		divider = hex("#124754"),
		dashed = hex("#ABEEF9"),
		tagBg = hex("#123F52"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	frost = {
		name = "Silver Frost",
		palette = "Ice Blue & Silver",
		character = "jingliu",
		characterName = "Jingliu",
		heroes = { "jingliu", "cartethyia", "rem" },
		shellTop = hex("#1E2838"),
		shellMid = hex("#171F2C"),
		shellBot = hex("#111722"),
		shellStroke = hex("#455875"),
		railTop = hex("#131A26"),
		railBot = hex("#0E131C"),
		cardTop = hex("#182130"),
		cardBot = hex("#121924"),
		cardInner = hex("#0D131C"),
		cardHover = hex("#243147"),
		statTop = hex("#1A2434"),
		statBot = hex("#121A26"),
		searchBg = hex("#1F2B3E"),
		iconBtn = hex("#151D2B"),
		heroTop = hex("#0284C7"),
		heroMid = hex("#0369A1"),
		heroBot = hex("#075985"),
		waveLeft = hex("#7DD3FC"),
		waveRight = hex("#0369A1"),
		coral = hex("#7DD3FC"),
		coralDeep = hex("#0369A1"),
		coralSoft = hex("#BAE6FD"),
		cream = hex("#FEF3C7"),
		creamDark = hex("#141C29"),
		violet = hex("#C4B5FD"),
		violetSoft = hex("#DDD6FE"),
		green = hex("#34D399"),
		blue = hex("#7DD3FC"),
		amber = hex("#FCD34D"),
		red = hex("#FDA4AF"),
		text = hex("#FFFFFF"),
		textSoft = hex("#E2E8F0"),
		textMuted = hex("#94A3B8"),
		textDim = hex("#64748B"),
		border = hex("#b8e7fd"),
		borderSoft = hex("#406882"),
		divider = hex("#334e63"),
		dashed = hex("#CEEEFE"),
		tagBg = hex("#223B59"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	emerald = {
		name = "Emerald Jade",
		palette = "Green & Forest Noir",
		character = "jiyan",
		characterName = "Jiyan",
		heroes = { "jiyan", "feixiao", "muichiro" },
		shellTop = hex("#0E241C"),
		shellMid = hex("#0A1B15"),
		shellBot = hex("#07130F"),
		shellStroke = hex("#1F5441"),
		railTop = hex("#081611"),
		railBot = hex("#050F0B"),
		cardTop = hex("#0C1F18"),
		cardBot = hex("#081510"),
		cardInner = hex("#050F0B"),
		cardHover = hex("#143026"),
		statTop = hex("#0F241D"),
		statBot = hex("#091712"),
		searchBg = hex("#112A21"),
		iconBtn = hex("#0A1913"),
		heroTop = hex("#059669"),
		heroMid = hex("#047857"),
		heroBot = hex("#065F46"),
		waveLeft = hex("#34D399"),
		waveRight = hex("#065F46"),
		coral = hex("#34D399"),
		coralDeep = hex("#047857"),
		coralSoft = hex("#6EE7B7"),
		cream = hex("#FEF08A"),
		creamDark = hex("#081A13"),
		violet = hex("#38BDF8"),
		violetSoft = hex("#7DD3FC"),
		green = hex("#4ADE80"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#FB7185"),
		text = hex("#FFFFFF"),
		textSoft = hex("#D1FAE5"),
		textMuted = hex("#7CB09D"),
		textDim = hex("#4F7D6C"),
		border = hex("#8FE7C7"),
		borderSoft = hex("#1c674c"),
		divider = hex("#164A38"),
		dashed = hex("#B2EED8"),
		tagBg = hex("#114533"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	sunset = {
		name = "Sunset Flame",
		palette = "Orange & Espresso",
		character = "rengoku",
		characterName = "Kyojuro Rengoku",
		heroes = { "rengoku", "burnice", "gilgamesh" },
		shellTop = hex("#2B170E"),
		shellMid = hex("#21110A"),
		shellBot = hex("#180C07"),
		shellStroke = hex("#66371F"),
		railTop = hex("#1A0D08"),
		railBot = hex("#120905"),
		cardTop = hex("#22120B"),
		cardBot = hex("#170C07"),
		cardInner = hex("#110805"),
		cardHover = hex("#331C11"),
		statTop = hex("#26140D"),
		statBot = hex("#180C08"),
		searchBg = hex("#2E180E"),
		iconBtn = hex("#1C0E08"),
		heroTop = hex("#EA580C"),
		heroMid = hex("#C2410C"),
		heroBot = hex("#9A3412"),
		waveLeft = hex("#FB923C"),
		waveRight = hex("#9A3412"),
		coral = hex("#FB923C"),
		coralDeep = hex("#C2410C"),
		coralSoft = hex("#FDBA74"),
		cream = hex("#FEF08A"),
		creamDark = hex("#211008"),
		violet = hex("#F43F5E"),
		violetSoft = hex("#FB7185"),
		green = hex("#4ADE80"),
		blue = hex("#38BDF8"),
		amber = hex("#FBBF24"),
		red = hex("#F87171"),
		text = hex("#FFFFFF"),
		textSoft = hex("#FFEDD5"),
		textMuted = hex("#C2987E"),
		textDim = hex("#8C6751"),
		border = hex("#FDC394"),
		borderSoft = hex("#79451F"),
		divider = hex("#593218"),
		dashed = hex("#FDD6B5"),
		tagBg = hex("#612A10"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	obsidian = {
		name = "Obsidian Gold",
		palette = "Black & Gold",
		character = "toji",
		characterName = "Toji Fushiguro",
		heroes = { "toji", "zani", "evelyn" },
		shellTop = hex("#171510"),
		shellMid = hex("#110F0B"),
		shellBot = hex("#0B0A07"),
		shellStroke = hex("#4D4226"),
		railTop = hex("#0D0C09"),
		railBot = hex("#080705"),
		cardTop = hex("#13110D"),
		cardBot = hex("#0B0A07"),
		cardInner = hex("#070604"),
		cardHover = hex("#211E15"),
		statTop = hex("#16140E"),
		statBot = hex("#0D0B08"),
		searchBg = hex("#1A1711"),
		iconBtn = hex("#100E0A"),
		heroTop = hex("#B45309"),
		heroMid = hex("#92400E"),
		heroBot = hex("#6B310B"),
		waveLeft = hex("#FACC15"),
		waveRight = hex("#854D0E"),
		coral = hex("#F5C451"),
		coralDeep = hex("#A16207"),
		coralSoft = hex("#FDE08D"),
		cream = hex("#FEF9C3"),
		creamDark = hex("#171308"),
		violet = hex("#F59E0B"),
		violetSoft = hex("#FCD34D"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#FBBF24"),
		red = hex("#F87171"),
		text = hex("#FFFFFF"),
		textSoft = hex("#F5F0DC"),
		textMuted = hex("#ABA185"),
		textDim = hex("#756E57"),
		border = hex("#FADF9F"),
		borderSoft = hex("#6d5928"),
		divider = hex("#483C1E"),
		dashed = hex("#FBE9BD"),
		tagBg = hex("#473915"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
	monochrome = {
		name = "Phantom Noir",
		palette = "Black & White",
		character = "twob",
		characterName = "2B (YoRHa)",
		heroes = { "twob", "jinhsi", "phainon" },
		shellTop = hex("#18181B"),
		shellMid = hex("#111114"),
		shellBot = hex("#09090B"),
		shellStroke = hex("#3F3F46"),
		railTop = hex("#0F0F12"),
		railBot = hex("#08080A"),
		cardTop = hex("#141417"),
		cardBot = hex("#0C0C0E"),
		cardInner = hex("#070709"),
		cardHover = hex("#222227"),
		statTop = hex("#17171B"),
		statBot = hex("#0D0D10"),
		searchBg = hex("#1C1C21"),
		iconBtn = hex("#111114"),
		heroTop = hex("#3F3F46"),
		heroMid = hex("#2E2E34"),
		heroBot = hex("#18181B"),
		waveLeft = hex("#71717A"),
		waveRight = hex("#27272A"),
		coral = hex("#E4E4E7"),
		coralDeep = hex("#52525B"),
		coralSoft = hex("#FAFAFA"),
		cream = hex("#F4F4F5"),
		creamDark = hex("#09090B"),
		violet = hex("#EF4444"),
		violetSoft = hex("#F87171"),
		green = hex("#4ADE80"),
		blue = hex("#60A5FA"),
		amber = hex("#FBBF24"),
		red = hex("#F87171"),
		text = hex("#FFFFFF"),
		textSoft = hex("#E4E4E7"),
		textMuted = hex("#A1A1AA"),
		textDim = hex("#71717A"),
		border = hex("#f0f0f2"),
		borderSoft = hex("#67676a"),
		divider = hex("#454548"),
		dashed = hex("#F5F5F6"),
		tagBg = hex("#2D2D34"),
		white = hex("#FFFFFF"),
		black = hex("#000000"),
	},
-- ===== Theme Pack v2 (generated by tools/gen-theme-pack.js; do not edit by hand) =====
	-- 6 additional anime-matched palettes: hero gradients are WCAG-AA verified (>= 5.3:1 vs #FFFFFF).
	aqua = {
		name = 'Aqua Reverie',
		palette = 'Cyan & Abyss',
		character = 'shorekeeper',
		characterName = 'The Shorekeeper',
		heroes = { "shorekeeper", "ruanmei", "vivian" },
		shellTop = hex('#0e2a33'),
		shellMid = hex('#0b2128'),
		shellBot = hex('#08191f'),
		shellStroke = hex('#14606f'),
		railTop = hex('#08171c'),
		railBot = hex('#061215'),
		cardTop = hex('#0a1d24'),
		cardBot = hex('#08171c'),
		cardInner = hex('#061216'),
		cardHover = hex('#114551'),
		statTop = hex('#0a1f26'),
		statBot = hex('#07161b'),
		searchBg = hex('#103b46'),
		iconBtn = hex('#08191f'),
		heroTop = hex('#1e7481'),
		heroMid = hex('#116976'),
		heroBot = hex('#0e5661'),
		waveLeft = hex('#4adbf1'),
		waveRight = hex('#0e5964'),
		coral = hex('#22d3ee'),
		coralDeep = hex('#137887'),
		coralSoft = hex('#6de2f4'),
		cream = hex('#FDE68A'),
		creamDark = hex('#07151a'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#D6F6FB'),
		textMuted = hex('#7c9aa1'),
		textDim = hex('#547179'),
		border = hex('#85e7f6'),
		borderSoft = hex('#146675'),
		divider = hex('#124f5c'),
		dashed = hex('#abeef9'),
		tagBg = hex('#124c58'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
	citrine = {
		name = 'Citrine Forge',
		palette = 'Gold & Charcoal',
		character = 'saber',
		characterName = 'Saber',
		heroes = { "saber", "astra", "brant" },
		shellTop = hex('#2b2210'),
		shellMid = hex('#221b0c'),
		shellBot = hex('#1a140a'),
		shellStroke = hex('#6c5625'),
		railTop = hex('#181309'),
		railBot = hex('#120e07'),
		cardTop = hex('#1e180b'),
		cardBot = hex('#171209'),
		cardInner = hex('#130f07'),
		cardHover = hex('#4b3c1a'),
		statTop = hex('#20190c'),
		statBot = hex('#161208'),
		searchBg = hex('#3f3217'),
		iconBtn = hex('#1a140a'),
		heroTop = hex('#7e6732'),
		heroMid = hex('#745c26'),
		heroBot = hex('#5f4c1f'),
		waveLeft = hex('#f7cf70'),
		waveRight = hex('#675222'),
		coral = hex('#f5c451'),
		coralDeep = hex('#846a2c'),
		coralSoft = hex('#f8d88c'),
		cream = hex('#FDE68A'),
		creamDark = hex('#161108'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#FBF0D2'),
		textMuted = hex('#9d937b'),
		textDim = hex('#746a54'),
		border = hex('#fadf9f'),
		borderSoft = hex('#745d27'),
		divider = hex('#57461e'),
		dashed = hex('#fbe9bd'),
		tagBg = hex('#53421d'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
	coralreef = {
		name = 'Coral Reef',
		palette = 'Coral & Deep Sea',
		character = 'chahaein',
		characterName = 'Cha Hae-In',
		heroes = { "chahaein", "rin", "nagi" },
		shellTop = hex('#2e1613'),
		shellMid = hex('#24110f'),
		shellBot = hex('#1c0d0b'),
		shellStroke = hex('#703e20'),
		railTop = hex('#190c0a'),
		railBot = hex('#130908'),
		cardTop = hex('#200f0d'),
		cardBot = hex('#190c0a'),
		cardInner = hex('#140a08'),
		cardHover = hex('#4f2a1a'),
		statTop = hex('#22100e'),
		statBot = hex('#180b0a'),
		searchBg = hex('#432217'),
		iconBtn = hex('#1c0d0b'),
		heroTop = hex('#955d2f'),
		heroMid = hex('#8c5121'),
		heroBot = hex('#73431b'),
		waveLeft = hex('#fca65f'),
		waveRight = hex('#693d19'),
		coral = hex('#fb923c'),
		coralDeep = hex('#9f5d26'),
		coralSoft = hex('#fcb77e'),
		cream = hex('#FDE68A'),
		creamDark = hex('#170b0a'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#FDE3D3'),
		textMuted = hex('#a0877d'),
		textDim = hex('#765e56'),
		border = hex('#fdc394'),
		borderSoft = hex('#784320'),
		divider = hex('#5b311c'),
		dashed = hex('#fdd6b5'),
		tagBg = hex('#572f1b'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
	prism = {
		name = 'Prism Pulse',
		palette = 'Rainbow & Ink',
		character = 'frieren',
		characterName = 'Frieren',
		heroes = { "frieren", "fern", "sparkle" },
		shellTop = hex('#1e1533'),
		shellMid = hex('#171028'),
		shellBot = hex('#120d1f'),
		shellStroke = hex('#4a3b73'),
		railTop = hex('#110c1c'),
		railBot = hex('#0d0915'),
		cardTop = hex('#150f24'),
		cardBot = hex('#100b1c'),
		cardInner = hex('#0d0916'),
		cardHover = hex('#342853'),
		statTop = hex('#161026'),
		statBot = hex('#100b1b'),
		searchBg = hex('#2c2147'),
		iconBtn = hex('#120d1f'),
		heroTop = hex('#7060a0'),
		heroMid = hex('#665599'),
		heroBot = hex('#54467e'),
		waveLeft = hex('#b7a0fb'),
		waveRight = hex('#463a69'),
		coral = hex('#a78bfa'),
		coralDeep = hex('#7461ae'),
		coralSoft = hex('#c5b2fc'),
		cream = hex('#FDE68A'),
		creamDark = hex('#0f0b1a'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#E8E0FF'),
		textMuted = hex('#8d85a3'),
		textDim = hex('#655c7a'),
		border = hex('#cfbffc'),
		borderSoft = hex('#4f417a'),
		divider = hex('#3c2f5f'),
		dashed = hex('#ded3fd'),
		tagBg = hex('#392d5b'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
	verdant = {
		name = 'Verdant Grove',
		palette = 'Lime & Moss',
		character = 'chihiro',
		characterName = 'Chihiro',
		heroes = { "chihiro", "kaiju8", "tengen" },
		shellTop = hex('#182514'),
		shellMid = hex('#131d10'),
		shellBot = hex('#0e160c'),
		shellStroke = hex('#3b5a15'),
		railTop = hex('#0d140b'),
		railBot = hex('#0a1008'),
		cardTop = hex('#111a0e'),
		cardBot = hex('#0d140b'),
		cardInner = hex('#0b1009'),
		cardHover = hex('#294014'),
		statTop = hex('#121b0f'),
		statBot = hex('#0c130a'),
		searchBg = hex('#233614'),
		iconBtn = hex('#0e160c'),
		heroTop = hex('#507519'),
		heroMid = hex('#446a0b'),
		heroBot = hex('#385709'),
		waveLeft = hex('#9ad540'),
		waveRight = hex('#375609'),
		coral = hex('#84cc16'),
		coralDeep = hex('#4e790d'),
		coralSoft = hex('#aedd65'),
		cream = hex('#FDE68A'),
		creamDark = hex('#0c130a'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#E9F7D4'),
		textMuted = hex('#8b997e'),
		textDim = hex('#616f57'),
		border = hex('#bbe37f'),
		borderSoft = hex('#3f6111'),
		divider = hex('#304a14'),
		dashed = hex('#d0eca6'),
		tagBg = hex('#2e4614'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
	rosegold = {
		name = 'Rose Gold',
		palette = 'Rose Gold & Ink',
		character = 'marin',
		characterName = 'Marin Kitagawa',
		heroes = { "marin", "yor", "emilia" },
		shellTop = hex('#2a1418'),
		shellMid = hex('#211013'),
		shellBot = hex('#190c0e'),
		shellStroke = hex('#6d323b'),
		railTop = hex('#170b0d'),
		railBot = hex('#12080a'),
		cardTop = hex('#1d0e11'),
		cardBot = hex('#170b0d'),
		cardInner = hex('#12090b'),
		cardHover = hex('#4b2329'),
		statTop = hex('#1f0f12'),
		statBot = hex('#160a0c'),
		searchBg = hex('#3f1d23'),
		iconBtn = hex('#190c0e'),
		heroTop = hex('#a2525e'),
		heroMid = hex('#994551'),
		heroBot = hex('#7e3943'),
		waveLeft = hex('#fc8b9b'),
		waveRight = hex('#692f38'),
		coral = hex('#fb7185'),
		coralDeep = hex('#af4f5d'),
		coralSoft = hex('#fca1ae'),
		cream = hex('#FDE68A'),
		creamDark = hex('#150a0c'),
		violet = hex('#C084FC'),
		violetSoft = hex('#E9D5FF'),
		green = hex('#4ADE80'),
		blue = hex('#60A5FA'),
		amber = hex('#FBBF24'),
		red = hex('#FB7185'),
		text = hex('#FFFFFF'),
		textSoft = hex('#FDE0E6'),
		textMuted = hex('#9e8489'),
		textDim = hex('#745b60'),
		border = hex('#fdb1bc'),
		borderSoft = hex('#76363f'),
		divider = hex('#582830'),
		dashed = hex('#fdc9d1'),
		tagBg = hex('#54272e'),
		white = hex('#FFFFFF'),
		black = hex('#000000'),
	},
-- ===== end Theme Pack v2 =====
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Black = Enum.Font.GothamBlack,
	Mono = Enum.Font.Code,
}

Theme.FontPresets = {
	{ key = "gotham", name = "Gotham", tag = "Default", enum = Enum.Font.Gotham, family = "rbxasset://fonts/families/GothamSSm.json" },
	{ key = "builder", name = "Builder Sans", tag = "Modern", enum = Enum.Font.BuilderSans, family = "rbxasset://fonts/families/BuilderSans.json" },
	{ key = "fredoka", name = "Fredoka One", tag = "Rounded", enum = Enum.Font.FredokaOne, family = "rbxasset://fonts/families/FredokaOne.json" },
	{ key = "ubuntu", name = "Ubuntu", tag = "Clean", enum = Enum.Font.Ubuntu, family = "rbxasset://fonts/families/Ubuntu.json" },
	{ key = "nunito", name = "Nunito", tag = "Soft", enum = Enum.Font.Nunito, family = "rbxasset://fonts/families/Nunito.json" },
	{ key = "source", name = "Source Sans", tag = "Crisp", enum = Enum.Font.SourceSans, family = "rbxasset://fonts/families/SourceSansPro.json" },
	{ key = "roboto", name = "Roboto", tag = "Classic", enum = Enum.Font.Roboto, family = "rbxasset://fonts/families/Roboto.json" },
	{ key = "robotomono", name = "Roboto Mono", tag = "Mono", enum = Enum.Font.RobotoMono, family = "rbxasset://fonts/families/RobotoMono.json" },
	{ key = "code", name = "Code", tag = "Terminal", enum = Enum.Font.Code, family = "rbxasset://fonts/families/Inconsolata.json" },
	{ key = "montserrat", name = "Montserrat", tag = "Geometric", enum = Enum.Font.GothamBold, family = "rbxasset://fonts/families/Montserrat.json" },
	{ key = "josefin", name = "Josefin Sans", tag = "Editorial", enum = Enum.Font.JosefinSans, family = "rbxasset://fonts/families/JosefinSans.json" },
	{ key = "oswald", name = "Oswald", tag = "Condensed", enum = Enum.Font.Oswald, family = "rbxasset://fonts/families/Oswald.json" },
	{ key = "merriweather", name = "Merriweather", tag = "Serif", enum = Enum.Font.Merriweather, family = "rbxasset://fonts/families/Merriweather.json" },
	{ key = "michroma", name = "Michroma", tag = "Sci-Fi", enum = Enum.Font.Michroma, family = "rbxasset://fonts/families/Michroma.json" },
}

Theme.FontWeights = {
	{ key = "Regular", label = "Regular" },
	{ key = "Medium", label = "Medium" },
	{ key = "SemiBold", label = "SemiBold" },
	{ key = "Bold", label = "Bold" },
	{ key = "Heavy", label = "Heavy" },
}

Theme.WindowSizes = {
	{ key = "compact", label = "Compact", w = 900, h = 580 },
	{ key = "default", label = "Default", w = 1040, h = 652 },
	{ key = "wide", label = "Wide", w = 1160, h = 700 },
	{ key = "ultra", label = "Ultra", w = 1260, h = 740 },
}

Theme.Tween = {
	Fast = TweenInfo.new(0.20, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Snap = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Cascade = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	ThemeShift = TweenInfo.new(0.42, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Silk = TweenInfo.new(0.48, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Glide = TweenInfo.new(0.42, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.48, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.11, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Drag = TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
	Breathe = TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}

Theme.Radius = {
	Shell = 30,
	Rail = 22,
	Hero = 24,
	Card = 18,
	Row = 15,
	Control = 12,
	Small = 9,
	Pill = 999,
}

function Theme.List()
	local out = {}
	for i, key in ipairs(Theme.Order) do
		local p = Theme.Presets[key]
		if p then
			out[i] = {
				key = key,
				name = p.name or key,
				palette = p.palette or "",
				character = p.character or "miyabi",
				characterName = p.characterName or "",
				heroes = p.heroes or {},
				preset = p,
			}
		end
	end
	return out
end

function Theme.GetMeta(key)
	local k = string.lower(tostring(key or "burgundy"))
	local p = Theme.Presets[k] or Theme.Presets.burgundy
	return {
		key = Theme.Presets[k] and k or "burgundy",
		name = p.name or k,
		palette = p.palette or "",
		character = p.character or "miyabi",
		characterName = p.characterName or "",
		heroes = p.heroes or {},
	}
end

local function relativeLuminance(c)
	return 0.2126 * (c.R ^ 2.2) + 0.7152 * (c.G ^ 2.2) + 0.0722 * (c.B ^ 2.2)
end

function Theme.ContrastText(bg, darkCol, lightCol)
	if not isColor3(bg) then
		return lightCol or Color3.fromRGB(255, 255, 255)
	end
	if relativeLuminance(bg) >= 0.42 then
		return darkCol or Color3.fromRGB(16, 17, 22)
	end
	return lightCol or Color3.fromRGB(255, 255, 255)
end

function Theme.WithAccent(base, accent)
	local copy = {}
	for k, v in pairs(base) do
		copy[k] = v
	end
	local col = accent
	if type(accent) == "string" then
		local stripped = accent:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^#", "")
		if #stripped == 6 or #stripped == 3 then
			if stripped:match("^[0-9a-fA-F]+$") then
				col = hex(stripped)
			end
		end
	end
	if isColor3(col) then
		local lum = relativeLuminance(col)
		copy.coral = col
		copy.coralSoft = col:Lerp(Color3.new(1, 1, 1), lum > 0.55 and 0.14 or 0.34)
		copy.waveLeft = col:Lerp(Color3.new(1, 1, 1), 0.18)
		copy.waveRight = col:Lerp(Color3.new(0, 0, 0), lum > 0.42 and 0.58 or 0.24)
		copy.shellStroke = copy.shellTop:Lerp(col, 0.32)
		if lum > 0.22 then
			-- High-luminance accent (white, silver, yellow, gold, ice-blue, cyan, lime, orange):
			-- scale card/hero/button gradients to exact WCAG AA luminance targets (>= 5.3:1 vs #FFFFFF),
			-- keeping copy.coral intact while auto-contrast switches text to charcoal (#0F1016) on light pills.
			local function scaleToLum(targetL)
				if lum <= targetL then return col end
				local factor = (targetL / lum) ^ (1 / 2.2)
				return col:Lerp(Color3.new(0, 0, 0), math.clamp(1 - factor, 0, 0.92))
			end
			copy.coralDeep = scaleToLum(0.145)
			copy.heroTop = scaleToLum(0.155)
			copy.heroMid = scaleToLum(0.115)
			copy.heroBot = scaleToLum(0.065)
			copy.tagBg = copy.cardBot:Lerp(col, 0.18)
		else
			copy.coralDeep = col:Lerp(Color3.new(0, 0, 0), 0.28)
			copy.heroTop = col:Lerp(Color3.new(1, 1, 1), 0.08)
			copy.heroMid = col
			copy.heroBot = col:Lerp(Color3.new(0, 0, 0), 0.30)
			copy.tagBg = copy.cardBot:Lerp(col, 0.36)
		end
	end
	return copy
end

-- ── Theme Pack v2 extended API ────────────────────────────────────────────
Theme.PackKeys = { "aqua", "citrine", "coralreef", "prism", "verdant", "rosegold" }

function Theme.IsPack(key)
	local k = string.lower(tostring(key or ""))
	for _, v in ipairs(Theme.PackKeys or {}) do
		if v == k then
			return true
		end
	end
	return false
end

-- Contrast ratio per WCAG 2.1 (relative-luminance formula shared with ContrastText).
function Theme.ContrastRatio(a, b)
	if not isColor3(a) or not isColor3(b) then
		return 1
	end
	local la, lb = relativeLuminance(a), relativeLuminance(b)
	if la < lb then
		la, lb = lb, la
	end
	return (la + 0.05) / (lb + 0.05)
end

-- Audits every preset (or one) and reports the weakest text pair.
function Theme.Audit(presetKey)
	local rows = {}
	local keys = presetKey and { string.lower(tostring(presetKey)) } or Theme.Order
	for _, k in ipairs(keys) do
		local p = Theme.Presets[k]
		if p then
			local heroCR = math.min(
				Theme.ContrastRatio(p.heroTop, p.white or Color3.new(1, 1, 1)),
				Theme.ContrastRatio(p.heroMid, p.white or Color3.new(1, 1, 1)),
				Theme.ContrastRatio(p.heroBot, p.white or Color3.new(1, 1, 1))
			)
			local deepCR = Theme.ContrastRatio(p.coralDeep or p.coral, p.white or Color3.new(1, 1, 1))
			local shellCR = Theme.ContrastRatio(p.text or Color3.new(1, 1, 1), p.cardBot or p.shellBot or Color3.new(0, 0, 0))
			rows[#rows + 1] = {
				key = k,
				name = p.name or k,
				pack = Theme.IsPack(k),
				hero = heroCR,
				deep = deepCR,
				shell = shellCR,
				pass = heroCR >= 4.5 and deepCR >= 4.5 and shellCR >= 4.5,
			}
		end
	end
	return rows
end

-- Returns key -> hex string, handy for config export & Discord embeds.
function Theme.Export(key, accent)
	local resolved = Theme.Resolve(key, accent)
	local out = {}
	for _, name in ipairs(Theme.ColorKeys) do
		if isColor3(resolved[name]) then
			out[name] = string.format("#%02X%02X%02X", math.floor(resolved[name].R * 255 + 0.5), math.floor(resolved[name].G * 255 + 0.5), math.floor(resolved[name].B * 255 + 0.5))
		end
	end
	-- `text` is the one colour every consumer reads but that predates ColorKeys.
	-- Include it (and any other Color3 that escaped the key list) so an exported
	-- palette can always be re-imported without losing the label colour.
	for name, v in pairs(resolved) do
		if out[name] == nil and isColor3(v) then
			out[name] = string.format("#%02X%02X%02X", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5))
		end
	end
	return out
end

-- Parses a palette table (#RRGGBB strings) back into a resolved preset.
function Theme.Import(palette, baseKey)
	local base = Theme.Presets[string.lower(tostring(baseKey or "burgundy"))] or Theme.Presets.burgundy
	local copy = {}
	for k, v in pairs(base) do
		copy[k] = v
	end
	if type(palette) == "table" then
		for k, v in pairs(palette) do
			if type(v) == "string" and v:sub(1, 1) == "#" and #v == 7 then
				copy[k] = hex(v)
			end
		end
	end
	return copy
end

-- Deterministic shuffle of the palette list so the Settings grid feels fresh each session.
function Theme.Shuffled(seed)
	local list = Theme.List()
	local n = #list
	local state = (tonumber(seed) or os.time()) % 2147483647
	for i = n, 2, -1 do
		state = (state * 1103515245 + 12345) % 2147483648
		local j = (state % i) + 1
		list[i], list[j] = list[j], list[i]
	end
	return list
end

function Theme.Resolve(nameOrTable, accent)
	local base = Theme.Presets.burgundy
	if type(nameOrTable) == "string" then
		base = Theme.Presets[string.lower(nameOrTable)] or base
	end
	local copy = {}
	for k, v in pairs(base) do
		copy[k] = v
	end
	if type(nameOrTable) == "table" then
		for k, v in pairs(nameOrTable) do
			if type(v) == "string" and v:sub(1, 1) == "#" then
				copy[k] = hex(v)
			else
				copy[k] = v
			end
		end
	end
	-- `text` is the primary label colour and every preset needs one. A preset that
	-- omits it (possible via Theme.Import of a partial palette, or a hand-edited
	-- entry) makes every downstream contrast read collapse to 1, so fill it in
	-- before anything downstream looks at the table.
	if copy.text == nil then
		copy.text = copy.white or Color3.fromRGB(255, 255, 255)
	end
	if accent ~= nil then
		copy = Theme.WithAccent(copy, accent)
	end
	return copy
end

local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(0, 0, 0)

local function clamp01(x)
	if x < 0 then return 0 end
	if x > 1 then return 1 end
	return x
end

-- Perceptual luminance matching Theme.ContrastRatio's curve.
local function lum(c)
	return 0.2126 * (c.R ^ 2.2) + 0.7152 * (c.G ^ 2.2) + 0.0722 * (c.B ^ 2.2)
end

-- Mixes two colours in linear-ish space, which avoids the muddy mid-tones that
-- a raw :Lerp produces between two dark colours.
local function mix(a, b, t)
	t = clamp01(t)
	local ar, ag, ab = a.R ^ 2.2, a.G ^ 2.2, a.B ^ 2.2
	local br, bg, bb = b.R ^ 2.2, b.G ^ 2.2, b.B ^ 2.2
	return Color3.new(
		(ar + (br - ar) * t) ^ (1 / 2.2),
		(ag + (bg - ag) * t) ^ (1 / 2.2),
		(ab + (bb - ab) * t) ^ (1 / 2.2)
	)
end

-- Pushes `c` away from `mid` (0.5 grey) by `amount`, i.e. a saturation boost
-- that leaves the hue untouched.
local function saturate(c, amount)
	local maxC = math.max(c.R, c.G, c.B)
	local minC = math.min(c.R, c.G, c.B)
	if maxC <= minC then
		return c
	end
	local mean = (maxC + minC) * 0.5
	local f = 1 + amount
	return Color3.new(
		clamp01((c.R - mean) * f + mean),
		clamp01((c.G - mean) * f + mean),
		clamp01((c.B - mean) * f + mean)
	)
end

-- ── AA self-heal ──────────────────────────────────────────────────────────────
-- The encrypted run-time hook repairs any palette whose hero gradient falls below
-- 4.5:1 so the shipped UI is always legible. Applying the *same* curve here keeps
-- a standalone Theme.lua byte-for-byte consistent with the hooked runtime, which
-- is what Export / Audit / the chrome layer above all read from.
-- Math is identical to the hook's `_scale`/`_repair`: scale toward black along the
-- 2.2 gamma curve until the target luminance is met. Idempotent by construction --
-- a palette that already passes is left untouched, so running it twice (e.g. module
-- load, then the hook) cannot shift a colour twice.

local function crOf(a, b)
	return Theme.ContrastRatio(a, b)
end

local function scaleToLum(c, targetL)
	local l = lum(c)
	if l <= targetL then
		return c
	end
	local t = 1 - (targetL / l) ^ (1 / 2.2)
	if t < 0 then t = 0 elseif t > 0.92 then t = 0.92 end
	return c:Lerp(BLACK, t)
end

-- True when the three-stop hero gradient already clears 4.5:1 against white.
-- `ApplyAA` compares *this* against the raw gradient: the clamped `scaleToLum`
-- can still read >0.15 after a pass, so testing the target directly would re-darken
-- the ramp on every call.
local function heroPasses(p, white)
	return isColor3(p.heroTop) and crOf(p.heroTop, white) >= 4.5
		and isColor3(p.heroMid) and crOf(p.heroMid, white) >= 4.5
		and isColor3(p.heroBot) and crOf(p.heroBot, white) >= 4.5
end

-- Mutates `p` in place, exactly like the hook. Returns true when it changed something.
function Theme.ApplyAA(p)
	if type(p) ~= "table" then
		return false
	end
	local white = p.white or WHITE
	local changed = false
	if not heroPasses(p, white) then
		local base = p.coral or p.coralDeep or p.heroMid or Color3.fromRGB(190, 18, 60)
		if isColor3(base) then
			-- Only write values that are themselves AA-clean, otherwise the ramp is
			-- repaired and then re-repaired forever.
			-- Straight sRGB :Lerp (not the gamma-space `mix` above) because this ramp
			-- must land on the exact values the encrypted hook computes; the hook has
			-- always used :Lerp and matching it keeps standalone and hooked runs byte-
			-- identical.
			local top = scaleToLum(base:Lerp(white, 0.10), 0.150)
			local mid = scaleToLum(base, 0.115)
			local bot = scaleToLum(base:Lerp(BLACK, 0.30), 0.070)
			if crOf(top, white) >= 4.5 and crOf(mid, white) >= 4.5 and crOf(bot, white) >= 4.5 then
				p.heroTop, p.heroMid, p.heroBot = top, mid, bot
				changed = true
			end
		end
	end
	if isColor3(p.coralDeep) and crOf(p.coralDeep, white) < 4.5 then
		-- Byte-for-byte the hook's rule: heal from `coral` when the current value
		-- fails. Standing alone this looks odd (coral is often lighter), but the
		-- encrypted runtime applies the same expression, so diverging here would
		-- make a standalone Theme.lua disagree with the shipped cores.
		local src = p.coral or p.coralDeep
		if isColor3(src) then
			p.coralDeep = scaleToLum(src, 0.154)
			changed = true
		end
	end
	if isColor3(p.textMuted) and isColor3(p.cardBot) and crOf(p.textMuted, p.cardBot) < 4.5 then
		p.textMuted = p.text or white
		changed = true
	end
	return changed
end

-- Heals every preset and reports what moved. Call it yourself, or let the module
-- do it once on load (see the bottom of this file).
function Theme.ApplyAllAA()
	local touched = {}
	for _, k in ipairs(Theme.Order) do
		if Theme.ApplyAA(Theme.Presets[k]) then
			touched[#touched + 1] = k
		end
	end
	return touched
end

-- ── Chrome: derived depth colours + contrast-safe mood profiles ───────────────
-- Everything below is *additive*. No existing preset colour is read-and-written:
-- `Theme.ChromeColors` only computes new keys, and `Theme.Profile` only picks a
-- set of visual parameters (hairline weight, glow reach, rim strength). A window
-- that ignores these keys renders exactly as it did before.

Theme.ChromeColors = {
	"sky",        -- lightest tint of the hero gradient, used for top highlights
	"skySoft",    -- barely-there wash behind cards
	"aurora",     -- secondary highlight, hue-shifted from coral
	"auroraSoft",
	"foilTop",    -- top edge of the metallic border
	"foilBot",    -- bottom edge of the metallic border
	"rimLight",   -- 1px inner light on cards
	"rimDark",    -- 1px inner shadow on cards
	"glow",       -- tint for the drop shadow behind floating panels
	"glowSoft",
	"inkDeep",    -- darkest usable surface (falls back to cardBot)
	"glass",      -- translucent panel fill
	"glassEdge",
	"scrim",      -- dim layer behind modals
}

-- Chromatic neighbour: rotate the hue 32° away from the accent so `aurora`
-- complements `coral` without competing with it.
local function hueShift(c, degrees)
	local h, s, v = c:ToHSV()
	h = (h + degrees / 360) % 1
	return Color3.fromHSV(h, s, v)
end

-- Builds the chrome keys for one resolved preset. Pure: reads the palette,
-- writes only into a fresh table, never mutates the preset itself.
function Theme.BuildChrome(preset, profileKey)
	local p = preset
	if type(p) ~= "table" then
		return {}
	end
	local out = {}
	local accent = p.coral or p.heroMid or Color3.fromRGB(190, 18, 60)
	local deep = p.cardBot or p.shellBot or BLACK
	local shell = p.shellTop or deep
	local prof = Theme.Profiles and Theme.Profiles[profileKey or ""] or nil
	local glowGain = prof and prof.glowGain or 1
	local rimGain = prof and prof.rimGain or 1
	local satGain = prof and prof.satGain or 0
	local skyLift = prof and prof.skyLift or 0.30

	local acc = saturate(accent, satGain)

	out.sky = mix(mix(acc, WHITE, skyLift), p.shellStroke or acc, 0.22)
	out.skySoft = mix(deep, out.sky, 0.10)
	out.aurora = hueShift(acc, 32)
	out.auroraSoft = mix(out.aurora, deep, 0.55)
	out.foilTop = mix(p.border or acc, WHITE, 0.34 * rimGain)
	out.foilBot = mix(p.border or acc, BLACK, 0.42 * rimGain)
	out.rimLight = mix(p.cardInner or deep, WHITE, 0.09 * rimGain)
	out.rimDark = mix(deep, BLACK, 0.55 * rimGain)
	out.glow = mix(acc, deep, 0.30)
	out.glowSoft = mix(acc, deep, 0.72)
	out.inkDeep = mix(deep, BLACK, 0.38)
	out.glass = mix(p.cardTop or deep, shell, 0.45)
	out.glassEdge = mix(p.borderSoft or p.border or acc, WHITE, 0.12)
	out.scrim = mix(BLACK, deep, 0.30)

	-- Keep glow readable: never brighter than the accent itself.
	if lum(out.glow) > lum(acc) then
		out.glow = mix(acc, deep, 0.45 * glowGain)
	end
	if lum(out.sky) < 0.02 then
		out.sky = mix(acc, WHITE, 0.55)
	end
	return out
end

-- Profiles let the same 20 palettes read warmer, cooler, flatter or glossier.
-- They only move *derived* chrome + a handful of scalar hints; no palette colour
-- is overwritten, so switching profiles can never break a preset.
Theme.Profiles = {
	balanced  = { label = "Balanced",  blurb = "The shipped look",              rimGain = 1.00, glowGain = 1.00, satGain = 0.00, skyLift = 0.30, hairline = 1.00, blur = 1.00 },
	gloss     = { label = "Gloss",     blurb = "Brighter foils, wet highlights", rimGain = 1.45, glowGain = 1.25, satGain = 0.06, skyLift = 0.42, hairline = 1.15, blur = 1.35 },
	matte     = { label = "Matte",     blurb = "Flat panels, no glare",         rimGain = 0.35, glowGain = 0.45, satGain = -0.08, skyLift = 0.18, hairline = 0.85, blur = 0.60 },
	neon      = { label = "Neon",      blurb = "Saturated accents, hot rims",   rimGain = 1.30, glowGain = 1.85, satGain = 0.22, skyLift = 0.36, hairline = 1.10, blur = 1.50 },
	liquid    = { label = "Liquid",    blurb = "Soft glass, deep falloff",      rimGain = 0.80, glowGain = 1.15, satGain = 0.04, skyLift = 0.34, hairline = 1.25, blur = 1.70 },
	paper     = { label = "Paper",     blurb = "Low contrast, editorial",       rimGain = 0.55, glowGain = 0.30, satGain = -0.14, skyLift = 0.14, hairline = 0.75, blur = 0.45 },
	hologram  = { label = "Hologram",  blurb = "Iridescent, high-key",          rimGain = 1.55, glowGain = 1.55, satGain = 0.14, skyLift = 0.50, hairline = 1.20, blur = 1.60 },
	dusk      = { label = "Dusk",      blurb = "Warm shadows, low sun",         rimGain = 0.90, glowGain = 0.85, satGain = 0.02, skyLift = 0.26, hairline = 1.00, blur = 1.10 },
}

Theme.ProfileOrder = { "balanced", "gloss", "matte", "neon", "liquid", "paper", "hologram", "dusk" }

function Theme.IsProfile(key)
	return type(key) == "string" and Theme.Profiles[key] ~= nil
end

function Theme.GetProfile(key)
	return Theme.Profiles[key or "balanced"] or Theme.Profiles.balanced
end

-- Resolves a preset *and* its chrome in one call. Consumers that only want the
-- palette keep using Theme.Resolve; nothing here changes its return shape.
function Theme.ResolveChrome(keyOrTable, accent, profileKey)
	local base = Theme.Resolve(keyOrTable, accent)
	local chrome = Theme.BuildChrome(base, profileKey)
	return base, chrome
end

-- Applies a profile to an already-resolved palette, returning a *new* table with
-- the chrome keys merged in. Safe to call repeatedly; never aliases `palette`.
function Theme.WithProfile(palette, profileKey)
	if type(palette) ~= "table" then
		return {}
	end
	local out = {}
	for k, v in pairs(palette) do
		out[k] = v
	end
	local chrome = Theme.BuildChrome(palette, profileKey)
	for k, v in pairs(chrome) do
		out[k] = v
	end
	out.__profile = profileKey or "balanced"
	return out
end

-- Extends Theme.Export's output with the chrome hexes, so palette dumps stay
-- useful for designers.
function Theme.ExportChrome(key, accent, profileKey)
	local base, chrome = Theme.ResolveChrome(key, accent, profileKey)
	local out = {}
	local function put(name, col)
		if isColor3(col) then
			out[name] = string.format("#%02X%02X%02X",
				math.floor(col.R * 255 + 0.5),
				math.floor(col.G * 255 + 0.5),
				math.floor(col.B * 255 + 0.5))
		end
	end
	for _, name in ipairs(Theme.ColorKeys) do
		put(name, base[name])
	end
	for _, name in ipairs(Theme.ChromeColors) do
		put(name, chrome[name])
	end
	return out
end

-- Every profile × every preset must stay AA-clean. Returns
-- { rows = n, fails = { "preset/profile: reason", ... }, worst = 0..21 }
function Theme.AuditProfiles()
	local fails, worst = {}, 0
	local rows = 0
	for _, pk in ipairs(Theme.Order) do
		local preset = Theme.Presets[pk]
		if type(preset) == "table" then
			for _, profKey in ipairs(Theme.ProfileOrder) do
				rows = rows + 1
				local resolved = Theme.WithProfile(Theme.Resolve(pk), profKey)
				local bg = resolved.heroTop
				if isColor3(bg) then
					local cr = Theme.ContrastRatio(resolved.text, bg)
					if cr < worst or worst == 0 then worst = cr end
					if cr < 4.5 then
						fails[#fails + 1] = string.format("%s/%s: text on heroTop %.2f", pk, profKey, cr)
					end
					-- Text on the card surface is what most UI actually uses.
					if isColor3(resolved.cardBot) then
						local cr2 = Theme.ContrastRatio(resolved.textSoft, resolved.cardBot)
						if cr2 < 4.5 then
							fails[#fails + 1] = string.format("%s/%s: textSoft on cardBot %.2f", pk, profKey, cr2)
						end
					end
				else
					fails[#fails + 1] = string.format("%s/%s: heroTop is not a Color3", pk, profKey)
				end
			end
		end
	end
	return { rows = rows, fails = fails, worst = worst }
end

-- ── Hub-style profile selection (parity with the encrypted hook) ─────────────
-- The core keeps the active mood profile on the hub; mirroring it here means a
-- project that loads Theme.lua directly can call the same three functions.
local _activeProfile = "balanced"

function Theme.GetActiveProfile()
	return _activeProfile
end

function Theme.SetProfile(key)
	if not Theme.Profiles[key] then
		return false
	end
	_activeProfile = key
	return true
end

function Theme.GetProfileList()
	local out = {}
	for _, k in ipairs(Theme.ProfileOrder) do
		local p = Theme.Profiles[k]
		out[#out + 1] = { key = k, label = p.label, blurb = p.blurb }
	end
	return out
end

-- Keep a standalone Theme.lua in sync with the hooked runtime: heal every preset
-- once on load. Palettes that already pass are untouched, and because ApplyAA now
-- only writes AA-clean values, the second pass (the encrypted hook) is a no-op.
Theme.RepairedOnLoad = Theme.ApplyAllAA()

return Theme

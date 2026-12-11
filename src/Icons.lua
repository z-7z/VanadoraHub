local Util = require(script.Parent.Util)

local Icons = {}

Icons.Pack = "solar"
Icons.RemoteCommit = "46d30c19ba7bc601d6ec794a48dc3a89568b1eec"
Icons.RemoteBase = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/vendor/icons/"
Icons.SupportedPacks = {
	solar = true,
	lucide = true,
	craft = true,
	geist = true,
	sfsymbols = true,
	gravity = true,
}

Icons.Solar = {
	["home-2-bold"] = "rbxassetid://117906088481880",
	["home-smile-bold"] = "rbxassetid://87523684474921",
	["home-bold"] = "rbxassetid://110908061043900",
	["home-2-linear"] = "rbxassetid://113192541185690",
	["gamepad-bold"] = "rbxassetid://132228762224767",
	["gamepad-old-bold"] = "rbxassetid://110201467031230",
	["gamepad-linear"] = "rbxassetid://81369494519380",
	["gameboy-bold"] = "rbxassetid://112631387612132",
	["gift-bold"] = "rbxassetid://134626236985841",
	["tv-bold"] = "rbxassetid://81328242137501",
	["monitor-bold"] = "rbxassetid://79734853554211",
	["display-bold"] = "rbxassetid://80243112979186",
	["laptop-bold"] = "rbxassetid://71947327712110",
	["devices-bold"] = "rbxassetid://124420224859502",
	["monitor-smartphone-bold"] = "rbxassetid://103539301635769",
	["moon-stars-bold"] = "rbxassetid://108940075201970",
	["moon-bold"] = "rbxassetid://125873389519219",
	["bag-4-bold"] = "rbxassetid://99683328329836",
	["bag-5-bold"] = "rbxassetid://80797096909615",
	["bag-3-bold"] = "rbxassetid://133056900985022",
	["bag-bold"] = "rbxassetid://81962890075637",
	["bag-heart-bold"] = "rbxassetid://125637933423553",
	["bag-smile-bold"] = "rbxassetid://109018139365567",
	["shop-bold"] = "rbxassetid://87353934937155",
	["box-bold"] = "rbxassetid://129773998837019",
	["chat-round-dots-bold"] = "rbxassetid://127493229409116",
	["chat-round-bold"] = "rbxassetid://78330615352102",
	["chat-square-bold"] = "rbxassetid://90706166955323",
	["cart-large-minimalistic-bold"] = "rbxassetid://108576259995833",
	["cart-large-minimalistic-linear"] = "rbxassetid://122606586618226",
	["cart-large-2-bold"] = "rbxassetid://76055686947636",
	["cart-bold"] = "rbxassetid://138472043527451",
	["bell-bold"] = "rbxassetid://117594985029884",
	["bell-bing-bold"] = "rbxassetid://90010061712906",
	["bell-linear"] = "rbxassetid://92764160980131",
	["bell-outline"] = "rbxassetid://81679114644003",
	["users-group-rounded-bold"] = "rbxassetid://126742251911152",
	["users-group-two-rounded-bold"] = "rbxassetid://127970090727557",
	["fire-bold"] = "rbxassetid://135755743158580",
	["fire-linear"] = "rbxassetid://95185774022524",
	["flame-bold"] = "rbxassetid://136450031647569",
	["flame-linear"] = "rbxassetid://71778267927645",
	["like-bold"] = "rbxassetid://92774442572396",
	["play-bold"] = "rbxassetid://94251290360710",
	["pause-bold"] = "rbxassetid://108033303358492",
	["shield-check-bold"] = "rbxassetid://138813829483190",
	["shield-star-bold"] = "rbxassetid://70874760305945",
	["shield-bold"] = "rbxassetid://105619007041452",
	["shield-minimalistic-bold"] = "rbxassetid://80494162837154",
	["bolt-bold"] = "rbxassetid://130006650864115",
	["bolt-circle-bold"] = "rbxassetid://111887894232172",
	["crown-bold"] = "rbxassetid://116760779834746",
	["crown-star-bold"] = "rbxassetid://137184309074044",
	["star-bold"] = "rbxassetid://98157183283283",
	["stars-minimalistic-bold"] = "rbxassetid://73767297526258",
	["rocket-2-bold"] = "rbxassetid://107854914989794",
	["rocket-bold"] = "rbxassetid://125278137665075",
	["eye-bold"] = "rbxassetid://111781708911036",
	["key-bold"] = "rbxassetid://93569468678423",
	["settings-bold"] = "rbxassetid://140704441124047",
	["tuning-2-bold"] = "rbxassetid://82333306930313",
	["widget-bold"] = "rbxassetid://124133264580702",
	["window-frame-bold"] = "rbxassetid://87953247223226",
	["copy-bold"] = "rbxassetid://107485544510830",
	["compass-bold"] = "rbxassetid://127242665382390",
	["diskette-bold"] = "rbxassetid://100311085528798",
	["check-read-bold"] = "rbxassetid://138274208772827",
	["check-circle-bold"] = "rbxassetid://82820801644879",
	["magic-stick-3-bold"] = "rbxassetid://134561599449883",
	["add-circle-bold"] = "rbxassetid://139478909806812",
	["close-circle-bold"] = "rbxassetid://103154043386406",
	["arrow-right-linear"] = "rbxassetid://109308343571802",
	["alt-arrow-right-linear"] = "rbxassetid://72436148617777",
	["alt-arrow-down-linear"] = "rbxassetid://122671882141370",
	["magnifer-linear"] = "rbxassetid://79669273658084",
	["magnifer-bold"] = "rbxassetid://75236956926329",
	["minimalistic-magnifer-linear"] = "rbxassetid://78636204443332",
	["minimize-square-2-linear"] = "rbxassetid://83034805103222",
	["maximize-square-2-linear"] = "rbxassetid://91543634308612",
	["ghost-bold"] = "rbxassetid://98147715916360",
	["cup-star-bold"] = "rbxassetid://124495333491453",
	["medal-star-bold"] = "rbxassetid://108976549774193",
	["target-bold"] = "rbxassetid://71083101429210",
	["danger-triangle-bold"] = "rbxassetid://111725057016862",
	["info-circle-bold"] = "rbxassetid://94529541997278",
	["folder-bold"] = "rbxassetid://101207683756324",
	["refresh-bold"] = "rbxassetid://129337684713976",
	["trash-bin-trash-bold"] = "rbxassetid://76323366897784",
	["code-bold"] = "rbxassetid://137231383216181",
	["programming-bold"] = "rbxassetid://71466343335951",
	["download-bold"] = "rbxassetid://134000208220434",
	["bookmark-bold"] = "rbxassetid://119882071213128",
	["heart-bold"] = "rbxassetid://119572392737590",
	["cpu-bolt-bold"] = "rbxassetid://92919014193893",
	["power-bold"] = "rbxassetid://116822581093037",
	["logout-2-bold"] = "rbxassetid://95446907300146",
}

Icons.Lucide = {
	["house"] = "rbxassetid://98755624629571",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["gamepad"] = "rbxassetid://121607283959010",
	["gift"] = "rbxassetid://109855212076373",
	["tv"] = "rbxassetid://135687724791776",
	["moon"] = "rbxassetid://83380517901735",
	["moon-star"] = "rbxassetid://82782200506348",
	["shopping-bag"] = "rbxassetid://71885477293226",
	["message-circle"] = "rbxassetid://127255077587058",
	["message-square"] = "rbxassetid://83881670383280",
	["shopping-cart"] = "rbxassetid://128420521375441",
	["bell"] = "rbxassetid://97392696311902",
	["users"] = "rbxassetid://115398113982385",
	["search"] = "rbxassetid://121018724060431",
	["flame"] = "rbxassetid://98218034436456",
	["thumbs-up"] = "rbxassetid://111137070767020",
	["play"] = "rbxassetid://135609604299893",
	["pause"] = "rbxassetid://74873705394436",
	["x"] = "rbxassetid://110786993356448",
	["plus"] = "rbxassetid://111774323017047",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-down"] = "rbxassetid://134243273101015",
	["arrow-right"] = "rbxassetid://113692007244654",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["shield"] = "rbxassetid://110987169760162",
	["shield-check"] = "rbxassetid://87354736164608",
	["zap"] = "rbxassetid://130551565616516",
	["star"] = "rbxassetid://136141469398409",
	["crown"] = "rbxassetid://127843403295538",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["settings"] = "rbxassetid://80758916183665",
	["compass"] = "rbxassetid://115123411028382",
	["eye"] = "rbxassetid://100033680381365",
	["copy"] = "rbxassetid://78979572434545",
	["save"] = "rbxassetid://126116963775616",
	["key"] = "rbxassetid://96510194465420",
	["key-round"] = "rbxassetid://83619031955390",
	["check"] = "rbxassetid://93898873302694",
	["minimize-2"] = "rbxassetid://116269596042539",
	["maximize-2"] = "rbxassetid://73085922906397",
	["rocket"] = "rbxassetid://87412317685854",
	["monitor"] = "rbxassetid://72664649203050",
	["sparkles"] = "rbxassetid://138635884129147",
	["circle-dot"] = "rbxassetid://82947033619201",
	["crosshair"] = "rbxassetid://134242818164054",
	["download"] = "rbxassetid://134814648082393",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["trash-2"] = "rbxassetid://109843431391323",
	["heart"] = "rbxassetid://116559368303288",
	["bookmark"] = "rbxassetid://121093149326239",
	["terminal"] = "rbxassetid://106783148545356",
	["code"] = "rbxassetid://107380207681249",
	["folder"] = "rbxassetid://80846616596607",
	["info"] = "rbxassetid://124560466474914",
	["log-out"] = "rbxassetid://84895399304975",
	["layers"] = "rbxassetid://81973586053257",
	["palette"] = "rbxassetid://86350350950064",
	["volume-2"] = "rbxassetid://89344380902620",
	["globe"] = "rbxassetid://114238209622913",
	["server"] = "rbxassetid://92188766517878",
	["wifi"] = "rbxassetid://104669375183960",
	["cpu"] = "rbxassetid://77549309870247",
	["gauge"] = "rbxassetid://110273524101447",
	["trophy"] = "rbxassetid://131545003268773",
}

local ALIASES_SOLAR = {
	home = "solar:home-2-bold",
	gamepad = "solar:gamepad-bold",
	gameboy = "solar:gameboy-bold",
	gift = "solar:gift-bold",
	tv = "solar:tv-bold",
	moon = "solar:moon-stars-bold",
	bag = "solar:bag-4-bold",
	shop = "solar:shop-bold",
	box = "solar:box-bold",
	chat = "solar:chat-round-dots-bold",
	cart = "solar:cart-large-minimalistic-linear",
	bell = "solar:bell-linear",
	users = "solar:users-group-rounded-bold",
	search = "solar:magnifer-linear",
	flame = "solar:fire-bold",
	thumb = "solar:like-bold",
	play = "solar:play-bold",
	pause = "solar:pause-bold",
	close = "lucide:x",
	x = "lucide:x",
	plus = "lucide:plus",
	chevright = "solar:alt-arrow-right-linear",
	chevdown = "solar:alt-arrow-down-linear",
	arrowright = "solar:arrow-right-linear",
	sword = "lucide:swords",
	swords = "lucide:swords",
	blade = "lucide:sword",
	shield = "solar:shield-check-bold",
	bolt = "solar:bolt-bold",
	star = "solar:star-bold",
	crown = "solar:crown-bold",
	sliders = "solar:tuning-2-bold",
	settings = "solar:settings-bold",
	compass = "solar:compass-bold",
	eye = "solar:eye-bold",
	copy = "solar:copy-bold",
	save = "solar:diskette-bold",
	key = "solar:key-bold",
	check = "lucide:check",
	checkcircle = "solar:check-circle-bold",
	minimize = "lucide:minimize-2",
	expand = "lucide:maximize-2",
	rocket = "solar:rocket-2-bold",
	pc = "solar:laptop-bold",
	monitor = "solar:monitor-bold",
	spark = "solar:stars-minimalistic-bold",
	sparkles = "solar:stars-minimalistic-bold",
	magic = "solar:magic-stick-3-bold",
	dota = "solar:cup-star-bold",
	trophy = "solar:cup-star-bold",
	medal = "solar:medal-star-bold",
	target = "solar:target-bold",
	crosshair = "lucide:crosshair",
	ghost = "solar:ghost-bold",
	warn = "solar:danger-triangle-bold",
	info = "solar:info-circle-bold",
	folder = "solar:folder-bold",
	refresh = "solar:refresh-bold",
	trash = "solar:trash-bin-trash-bold",
	code = "solar:code-bold",
	terminal = "solar:programming-bold",
	download = "solar:download-bold",
	bookmark = "solar:bookmark-bold",
	heart = "solar:heart-bold",
	cpu = "solar:cpu-bolt-bold",
	power = "solar:power-bold",
	logout = "solar:logout-2-bold",
	widget = "solar:widget-bold",
	window = "solar:window-frame-bold",
	layers = "lucide:layers",
	palette = "lucide:palette",
	volume = "lucide:volume-2",
	globe = "lucide:globe",
	server = "lucide:server",
	wifi = "lucide:wifi",
	gauge = "lucide:gauge",
	dot = "lucide:circle-dot",
}

local ALIASES_LUCIDE = {
	home = "lucide:house",
	gamepad = "lucide:gamepad-2",
	gameboy = "lucide:gamepad",
	gift = "lucide:gift",
	tv = "lucide:tv",
	moon = "lucide:moon-star",
	bag = "lucide:shopping-bag",
	shop = "lucide:shopping-bag",
	box = "lucide:layers",
	chat = "lucide:message-circle",
	cart = "lucide:shopping-cart",
	bell = "lucide:bell",
	users = "lucide:users",
	search = "lucide:search",
	flame = "lucide:flame",
	thumb = "lucide:thumbs-up",
	play = "lucide:play",
	pause = "lucide:pause",
	close = "lucide:x",
	x = "lucide:x",
	plus = "lucide:plus",
	chevright = "lucide:chevron-right",
	chevdown = "lucide:chevron-down",
	arrowright = "lucide:arrow-right",
	sword = "lucide:swords",
	swords = "lucide:swords",
	blade = "lucide:sword",
	shield = "lucide:shield-check",
	bolt = "lucide:zap",
	star = "lucide:star",
	crown = "lucide:crown",
	sliders = "lucide:sliders-horizontal",
	settings = "lucide:settings",
	compass = "lucide:compass",
	eye = "lucide:eye",
	copy = "lucide:copy",
	save = "lucide:save",
	key = "lucide:key-round",
	check = "lucide:check",
	checkcircle = "lucide:check",
	minimize = "lucide:minimize-2",
	expand = "lucide:maximize-2",
	rocket = "lucide:rocket",
	pc = "lucide:monitor",
	monitor = "lucide:monitor",
	spark = "lucide:sparkles",
	sparkles = "lucide:sparkles",
	magic = "lucide:sparkles",
	dota = "lucide:trophy",
	trophy = "lucide:trophy",
	medal = "lucide:trophy",
	target = "lucide:crosshair",
	crosshair = "lucide:crosshair",
	ghost = "lucide:sparkles",
	warn = "lucide:info",
	info = "lucide:info",
	folder = "lucide:folder",
	refresh = "lucide:refresh-cw",
	trash = "lucide:trash-2",
	code = "lucide:code",
	terminal = "lucide:terminal",
	download = "lucide:download",
	bookmark = "lucide:bookmark",
	heart = "lucide:heart",
	cpu = "lucide:cpu",
	power = "lucide:log-out",
	logout = "lucide:log-out",
	widget = "lucide:layers",
	window = "lucide:monitor",
	layers = "lucide:layers",
	palette = "lucide:palette",
	volume = "lucide:volume-2",
	globe = "lucide:globe",
	server = "lucide:server",
	wifi = "lucide:wifi",
	gauge = "lucide:gauge",
	dot = "lucide:circle-dot",
}

Icons.Shapes = {
	vanadora = {
		{ 7.2, 11.4, 3.0, 12.6, "f", 0.7, -23 },
		{ 12.8, 11.4, 3.0, 12.6, "f", 0.7, 23 },
		{ 10.0, 16.4, 2.8, 2.8, "f", 0.5, 45 },
		{ 10.0, 5.2, 3.1, 3.1, "f", 0.5, 45 },
	},
	dot = {
		{ 10.0, 10.0, 6.0, 6.0, "f", 99 },
	},
}

Icons.Images = {}

local REMOTE_PACKS = {}
local REMOTE_PENDING = {}

local function loadRemotePack(pack, callback)
	if not Icons.SupportedPacks[pack] then
		return
	end
	if REMOTE_PACKS[pack] then
		callback(REMOTE_PACKS[pack])
		return
	end
	if REMOTE_PENDING[pack] then
		table.insert(REMOTE_PENDING[pack], callback)
		return
	end
	REMOTE_PENDING[pack] = { callback }

	task.spawn(function()
		local cacheName = "icons_" .. pack .. "_" .. string.sub(Icons.RemoteCommit, 1, 8) .. ".lua"
		local src = Util.readCacheFile(cacheName)
		if not src then
			src = Util.httpGet(Icons.RemoteBase .. pack .. "/dist/Icons.lua")
			if src then
				Util.writeCacheFile(cacheName, src)
			end
		end
		local tbl = {}
		if type(src) == "string" and #src > 32 then
			for k, v in string.gmatch(src, '%["([^"]+)"%]%s*=%s*"(rbxassetid://%d+)"') do
				tbl[k] = v
			end
		end
		REMOTE_PACKS[pack] = tbl
		local waiters = REMOTE_PENDING[pack]
		REMOTE_PENDING[pack] = nil
		if waiters then
			for _, fn in ipairs(waiters) do
				pcall(fn, tbl)
			end
		end
	end)
end

function Icons.SetPack(packName)
	local p = string.lower(tostring(packName or "solar"))
	if Icons.SupportedPacks[p] then
		Icons.Pack = p
	end
end

function Icons.GetPack()
	return Icons.Pack
end

function Icons.PreloadPack(packName)
	local p = string.lower(tostring(packName or Icons.Pack))
	loadRemotePack(p, function() end)
end

function Icons.Register(name, def)
	local k = tostring(name)
	if type(def) == "string" or type(def) == "number" then
		Icons.Images[k] = def
	elseif type(def) == "table" then
		Icons.Shapes[k] = def
	end
end

function Icons.Resolve(key)
	if type(key) == "number" then
		return "rbxassetid://" .. tostring(key), false, nil, nil
	end
	if type(key) ~= "string" or key == "" then
		return Icons.Lucide["circle-dot"], false, nil, nil
	end
	if Icons.Images[key] ~= nil then
		local custom = Icons.Images[key]
		if type(custom) == "string" and string.match(custom, "^%a+:") and not string.match(custom, "^https?://") and not string.match(custom, "^rbx") then
			return Icons.Resolve(custom)
		end
		local isUrl = type(custom) == "string" and string.match(custom, "^https?://") ~= nil
		return custom, isUrl, nil, nil
	end
	if string.match(key, "^%d+$") then
		return "rbxassetid://" .. key, false, nil, nil
	end
	if string.match(key, "^rbx") then
		return key, false, nil, nil
	end
	if string.match(key, "^https?://") then
		return key, true, nil, nil
	end
	if Icons.Shapes[key] and key == "vanadora" then
		return nil, false, nil, nil
	end

	local lower = string.lower(key)
	local map = Icons.Pack == "lucide" and ALIASES_LUCIDE or ALIASES_SOLAR
	local mapped = map[lower] or ALIASES_SOLAR[lower] or ALIASES_LUCIDE[lower]
	local spec = mapped or lower

	local pack, name = string.match(spec, "^([%a%d_%-]+):(.+)$")
	if pack and name then
		pack = string.lower(pack)
		if pack == "solar" and Icons.Solar[name] then
			return Icons.Solar[name], false, nil, nil
		elseif pack == "lucide" and Icons.Lucide[name] then
			return Icons.Lucide[name], false, nil, nil
		elseif REMOTE_PACKS[pack] and REMOTE_PACKS[pack][name] then
			return REMOTE_PACKS[pack][name], false, nil, nil
		elseif Icons.SupportedPacks[pack] then
			return nil, false, pack, name
		end
	end

	if Icons.Pack == "lucide" then
		if Icons.Lucide[lower] then
			return Icons.Lucide[lower], false, nil, nil
		end
		if Icons.Solar[lower] then
			return Icons.Solar[lower], false, nil, nil
		end
	else
		if Icons.Solar[lower] then
			return Icons.Solar[lower], false, nil, nil
		end
		if Icons.Solar[lower .. "-bold"] then
			return Icons.Solar[lower .. "-bold"], false, nil, nil
		end
		if Icons.Lucide[lower] then
			return Icons.Lucide[lower], false, nil, nil
		end
	end

	if REMOTE_PACKS[Icons.Pack] and REMOTE_PACKS[Icons.Pack][lower] then
		return REMOTE_PACKS[Icons.Pack][lower], false, nil, nil
	end

	if Icons.Shapes[key] then
		return nil, false, nil, nil
	end

	return Icons.Lucide["circle-dot"], false, Icons.Pack, lower
end

function Icons.GetBuiltinCount()
	local n = 0
	for _ in pairs(Icons.Solar) do
		n += 1
	end
	for _ in pairs(Icons.Lucide) do
		n += 1
	end
	return n
end

function Icons.create(parent, key, px, color, position, zIndex, cutoutColor, preserveColor)
	local sizePx = px or 16
	local z = zIndex or 4
	local holder = Util.create("Frame", {
		Name = "Icon_" .. tostring(key),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(sizePx, sizePx),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)

	local parts = {}
	local resolved, isUrl, remotePack, remoteName = Icons.Resolve(key)

	if resolved ~= nil or remotePack ~= nil then
		local tint = (isUrl and preserveColor ~= false) and Color3.new(1, 1, 1) or color
		local lbl = Util.create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ImageColor3 = tint,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z,
		}, holder)
		if resolved ~= nil then
			Util.applyImage(lbl, resolved, isUrl, 0)
		end
		if remotePack and remoteName then
			loadRemotePack(remotePack, function(tbl)
				local id = tbl[remoteName] or tbl[remoteName .. "-bold"]
				if id and lbl.Parent then
					lbl.Image = id
				end
			end)
		end
		if not (isUrl and preserveColor ~= false) then
			parts[1] = { inst = lbl, prop = "ImageColor3" }
		end
		local obj = { holder = holder, image = lbl }
		function obj.setColor(newColor, info)
			for _, pt in ipairs(parts) do
				Util.tween(pt.inst, info, { [pt.prop] = newColor })
			end
		end
		function obj.setTransparency(tr, info)
			Util.tween(lbl, info, { ImageTransparency = tr })
		end
		return obj
	end

	local canvas = Util.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, holder)
	Util.create("UIScale", { Scale = sizePx / 20 }, canvas)

	local specs = Icons.Shapes[key] or Icons.Shapes.dot
	for _, sp in ipairs(specs) do
		local f = Util.create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(sp[1], sp[2]),
			Size = UDim2.fromOffset(sp[3], sp[4]),
			Rotation = sp[7] or 0,
			BackgroundColor3 = color,
			BackgroundTransparency = sp[5] == "f" and 0 or 1,
			BorderSizePixel = 0,
			ZIndex = z,
		}, canvas)
		Util.corner(f, sp[6] or 0)
		if sp[5] == "f" then
			table.insert(parts, { inst = f, prop = "BackgroundColor3" })
		else
			local st = Util.stroke(f, color, sp[8] or 1.6, 0)
			table.insert(parts, { inst = st, prop = "Color" })
		end
	end

	local obj = { holder = holder }
	function obj.setColor(newColor, info)
		for _, pt in ipairs(parts) do
			Util.tween(pt.inst, info, { [pt.prop] = newColor })
		end
	end
	function obj.setTransparency() end
	return obj
end

return Icons

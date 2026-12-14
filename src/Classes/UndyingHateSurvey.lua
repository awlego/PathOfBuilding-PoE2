-- Path of Building
--
-- Class: Undying Hate Survey
-- Logs the hidden value the game rolls for a timeless jewel (Undying Hate or Heroic Tragedy) in each jewel socket,
-- read from character fetches, so a player can walk one jewel around the tree (and Divine it between rounds) to
-- record what each socket gets. "souls" is the number on the jewel throughout: souls, or deeds for Heroic Tragedy.
--
-- The 0.5 tree had 12 jewel sockets, one per clock hour, so a clock position named a socket. The 1.0 tree has 60,
-- up to 7 per hour, so here a socket goes by a code (its hour, then a letter counting out from the centre: "4b") and
-- by the closest notable with a name of its own, which the in-game tree search finds ("by Heavy Buffer").
--
local ipairs = ipairs
local pairs = pairs
local t_insert = table.insert
local t_concat = table.concat
local s_format = string.format
local dkjson = require "dkjson"

local UndyingHate = LoadModule("Modules/UndyingHate")

-- The two jewels' conqueror names differ, so the log tells them apart without a jewel column. "tree" is the tree
-- version the value was read on: a patch can move the sockets, so the survey only uses rows of its own tree.
local HEADER = "time,character,souls,conqueror,socket,clock,hidden,tree"
-- The most socket codes the round line shows
local ROUND_LINE_MAX = 16

---@class UndyingHateSurvey
local UndyingHateSurveyClass = newClass("UndyingHateSurvey")

function UndyingHateSurveyClass:UndyingHateSurvey(tree, logPath)
	self.tree = tree
	self.logPath = logPath
	for index, radius in ipairs(data.jewelRadius) do
		if radius.label == "Very Large" then
			self.radiusIndex = index
			break
		end
	end

	-- The jewel sockets the jewels can sit in, clockwise from the start of the 12 o'clock hour, centre outwards
	self.sockets = { }
	self.socketById = { }
	for _, id in ipairs(tree.jewelSlots) do
		local node = tree.nodes[id]
		if UndyingHate.isJewelSocket(node) then
			local socket = { id = id, node = node, clock = UndyingHate.socketClock(node), dist = (node.x * node.x + node.y * node.y) ^ 0.5 }
			t_insert(self.sockets, socket)
			self.socketById[id] = socket
		end
	end
	table.sort(self.sockets, function(a, b)
		if a.clock ~= b.clock then
			return a.clock % 12 < b.clock % 12
		end
		if a.dist ~= b.dist then
			return a.dist < b.dist
		end
		return a.id < b.id
	end)
	local inHour = { }
	for index, socket in ipairs(self.sockets) do
		socket.index = index
		inHour[socket.clock] = (inHour[socket.clock] or 0) + 1
		socket.code = socket.clock..string.char(96 + inHour[socket.clock])
	end
	self:NameSockets()

	self.allRows = { } -- every row of the log, whatever its tree
	self.rows = { } -- this tree's
	self.logged = { } -- [jewel name][souls][socket id] = hidden value, on this tree
	self:Load()
	return self
end

function UndyingHateSurveyClass:Load()
	for _, row in ipairs(UndyingHate.readSurveyLog(self.logPath)) do
		self:Remember(row)
	end
end

---Names each socket after the closest notable or keystone whose name no other passive has, each name used once
function UndyingHateSurveyClass:NameSockets()
	local nameCount = { }
	local landmarks = { }
	for _, node in pairs(self.tree.nodes) do
		if (node.type == "Notable" or node.type == "Keystone") and node.dn and node.x and not node.ascendancyName then
			nameCount[node.dn] = (nameCount[node.dn] or 0) + 1
			t_insert(landmarks, node)
		end
	end
	local pairings = { }
	for _, socket in ipairs(self.sockets) do
		for _, node in ipairs(landmarks) do
			if nameCount[node.dn] == 1 then
				local dx, dy = node.x - socket.node.x, node.y - socket.node.y
				t_insert(pairings, { socket = socket, name = node.dn, dist = dx * dx + dy * dy })
			end
		end
	end
	table.sort(pairings, function(a, b)
		if a.dist ~= b.dist then
			return a.dist < b.dist
		end
		if a.socket.id ~= b.socket.id then
			return a.socket.id < b.socket.id
		end
		return a.name < b.name
	end)
	local taken = { }
	for _, pairing in ipairs(pairings) do
		if not pairing.socket.near and not taken[pairing.name] then
			pairing.socket.near = pairing.name
			taken[pairing.name] = true
		end
	end
end

---How to tell the player where a socket is: "4b, by Heavy Buffer (4 o'clock)"
function UndyingHateSurveyClass:Where(socket)
	if type(socket) == "number" then
		socket = self.socketById[socket]
	end
	if not socket then
		return "?"
	end
	return s_format("%s, %s (%d o'clock)", socket.code, socket.near and "by "..socket.near or "node "..socket.id, socket.clock)
end

function UndyingHateSurveyClass:Remember(row)
	t_insert(self.allRows, row)
	if row.tree ~= self.tree.treeVersion then
		return
	end
	t_insert(self.rows, row)
	local bySouls = self.logged[row.jewel] or { }
	self.logged[row.jewel] = bySouls
	bySouls[row.souls] = bySouls[row.souls] or { }
	bySouls[row.souls][row.socket] = row.hidden
end

---Hidden values logged for one jewel and number, by socket id
function UndyingHateSurveyClass:LoggedFor(jewel, souls)
	return self.logged[jewel] and self.logged[jewel][souls] or { }
end

function UndyingHateSurveyClass:Append(row)
	local file, errMsg = io.open(self.logPath, "a")
	if not file then
		return errMsg or "can't open the log"
	end
	if file:seek("end") == 0 then
		file:write(HEADER, "\n")
	end
	file:write(s_format("%s,%s,%d,%s,%d,%d,%d,%s\n", row.time, row.character, row.souls, row.conqueror, row.socket, row.clock, row.hidden, row.tree))
	file:close()
	self:Remember(row)
	-- So any such jewel picks it up in this socket without a restart
	UndyingHate.addKnown(row.jewel, row.souls, row.socket, row.hidden, "survey", row.tree)
end

---The Undying Hates and Heroic Tragedies socketed in a character fetched from the API:
---{ { jewel, souls, conqueror, hidden, socket }, ... }, or nil and the reason there are none
function UndyingHateSurveyClass:FindJewels(charData)
	local found, why = { }, nil
	for _, item in ipairs(charData.jewels or { }) do
		for _, mod in ipairs(item.mods and item.mods.explicit or { }) do
			local stats = mod.stats
			local jewel = stats and stats.local_unique_jewel_alternate_tree_seed
				and (UndyingHate.jewelByVersion[stats.local_unique_jewel_alternate_tree_version] or UndyingHate.jewels[item.name])
			if jewel then
				local hidden = stats.local_unique_jewel_break_timeless_jewel_calculators
				if hidden then
					local keystone = stats.local_unique_jewel_alternate_tree_keystone
					t_insert(found, {
						jewel = jewel.name,
						souls = stats.local_unique_jewel_alternate_tree_seed,
						conqueror = jewel.conquerors[keystone] or tostring(keystone),
						hidden = hidden,
						socket = item.x and self.tree.jewelSlots[item.x + 1],
					})
				else
					why = "The fetch has the "..jewel.name.." but not its hidden value."
				end
				break
			end
		end
	end
	if found[1] then
		return found
	end
	return nil, why or "No Undying Hate or Heroic Tragedy is socketed. Socket it, log out, Fetch."
end

function UndyingHateSurveyClass:IsAllocated(socketId)
	return not self.allocated or self.allocated[socketId]
end

---Next socket clockwise from the jewel's current one that this round hasn't logged yet, or nil when the round is done
function UndyingHateSurveyClass:NextSocket()
	local current = self.current
	if not current then
		return nil
	end
	local done = self:LoggedFor(current.jewel, current.souls)
	local start = self.socketById[current.socket].index
	for step = 1, #self.sockets do
		local socket = self.sockets[(start + step - 1) % #self.sockets + 1]
		if self:IsAllocated(socket.id) and not done[socket.id] then
			return socket
		end
	end
end

---First allocated socket in the survey's order, where a new round starts
function UndyingHateSurveyClass:FirstSocket()
	for _, socket in ipairs(self.sockets) do
		if self:IsAllocated(socket.id) then
			return socket
		end
	end
end

---Hidden values logged for one jewel and number on this tree, in the survey's order: { { socket, hidden }, ... }
function UndyingHateSurveyClass:LoggedSockets(jewel, souls)
	local done = self:LoggedFor(jewel, souls)
	local list = { }
	for _, socket in ipairs(self.sockets) do
		if done[socket.id] then
			t_insert(list, { socket = socket.id, hidden = done[socket.id] })
		end
	end
	return list
end

---Notables the jewel gives in a socket, most copies first: { { name, count }, ... }
function UndyingHateSurveyClass:Notables(socketId, hidden, jewel)
	local conquerorType = UndyingHate.jewels[jewel or "Undying Hate"].conquerorType
	local seed = UndyingHate.seedFromHidden(hidden)
	local counts = { }
	for nodeId, node in pairs(self.tree.nodes[socketId].nodesInRadius[self.radiusIndex]) do
		if node.type == "Notable" then
			local picked = self.tree.legion.nodeById[UndyingHate.notableId(nodeId, seed, conquerorType)]
			local name = picked and picked.dn or "?"
			counts[name] = (counts[name] or 0) + 1
		end
	end
	local list = { }
	for name, count in pairs(counts) do
		t_insert(list, { name = name, count = count })
	end
	table.sort(list, function(a, b)
		if a.count ~= b.count then
			return a.count > b.count
		end
		return a.name < b.name
	end)
	return list
end

---Logs the timeless jewels in a fetched character and returns a status line about the one being walked round
function UndyingHateSurveyClass:Record(charData, character)
	if charData.passives and charData.passives.hashes then
		self.allocated = { }
		for _, id in ipairs(charData.passives.hashes) do
			self.allocated[id] = true
		end
	end
	local jewels, why = self:FindJewels(charData)
	if not jewels then
		return colorCodes.WARNING..why
	end

	-- Every placement in the fetch is worth logging, even of a jewel that just sits in the build
	local results = { }
	for _, jewel in ipairs(jewels) do
		local socket = jewel.socket and self.socketById[jewel.socket]
		if socket then
			jewel.clock = socket.clock
			local result = { jewel = jewel, known = self:LoggedFor(jewel.jewel, jewel.souls)[jewel.socket] }
			if result.known ~= jewel.hidden then
				result.new = true
				result.err = self:Append({ time = os.date("!%Y-%m-%dT%H:%M:%SZ"), character = character or "", souls = jewel.souls,
					conqueror = jewel.conqueror, socket = jewel.socket, clock = socket.clock, hidden = jewel.hidden, jewel = jewel.jewel,
					tree = self.tree.treeVersion })
			end
			t_insert(results, result)
		end
	end
	if not results[1] then
		return colorCodes.WARNING.."The jewel is in socket "..tostring(jewels[1].socket)..", not one of the tree's "..#self.sockets.." regular jewel sockets."
	end

	-- Follow the jewel that's new here, else the one this round was following, else the first
	local previous = self.current
	local follow
	for _, result in ipairs(results) do
		if result.new then
			follow = follow or result
		end
	end
	for _, result in ipairs(results) do
		if not follow and previous and result.jewel.jewel == previous.jewel then
			follow = result
		end
	end
	follow = follow or results[1]
	local others = 0
	for _, result in ipairs(results) do
		if result.new and result ~= follow then
			others = others + 1
		end
	end
	local jewel = follow.jewel
	self.current = jewel
	local where = s_format("%d %s at %s", jewel.souls, UndyingHate.jewels[jewel.jewel].number, self:Where(jewel.socket))
	if follow.err then
		return colorCodes.NEGATIVE.."Couldn't write the log: "..follow.err
	end
	if not follow.new then
		if previous and previous.jewel == jewel.jewel and previous.souls == jewel.souls and previous.socket == jewel.socket then
			-- The API only sees a move once the character logs out
			return colorCodes.WARNING..s_format("Still at %s. Moved it? Log the character out, then Fetch.", self.socketById[jewel.socket].code)
		end
		return "^7"..where.." is already logged (hidden "..jewel.hidden..")."
	end
	local also = others > 0 and s_format(" Also logged %d other jewel%s.", others, others > 1 and "s" or "") or ""
	if follow.known then
		-- Every placement seen so far fits value = f(souls, socket); a mismatch is worth knowing about
		return colorCodes.NEGATIVE..where..": hidden "..jewel.hidden..", but the log has "..follow.known..". Logged both."
	end
	return colorCodes.POSITIVE.."Logged "..where..": hidden "..jewel.hidden.."."..also
end

---Allocated sockets this round has logged, and how many are allocated
function UndyingHateSurveyClass:RoundProgress()
	local done = self.current and self:LoggedFor(self.current.jewel, self.current.souls) or { }
	local logged, total = 0, 0
	for _, socket in ipairs(self.sockets) do
		if self:IsAllocated(socket.id) then
			total = total + 1
			if done[socket.id] then
				logged = logged + 1
			end
		end
	end
	return logged, total
end

---The allocated sockets' codes colored by state: logged this round, next, still to do. Before the first fetch
---nothing says which are allocated, so it gives how many sockets each hour has instead.
function UndyingHateSurveyClass:RoundLine()
	if not self.allocated then
		local perHour = { }
		for _, socket in ipairs(self.sockets) do
			perHour[socket.clock] = (perHour[socket.clock] or 0) + 1
		end
		local parts = { }
		for hour = 0, 11 do
			local clock = hour == 0 and 12 or hour
			if perHour[clock] then
				t_insert(parts, "^7"..clock.."^8x"..perHour[clock])
			end
		end
		return t_concat(parts, "  ")
	end
	local done = self.current and self:LoggedFor(self.current.jewel, self.current.souls) or { }
	local nextSocket = self:NextSocket()
	local parts, hidden = { }, 0
	for _, socket in ipairs(self.sockets) do
		if self:IsAllocated(socket.id) then
			if #parts < ROUND_LINE_MAX then
				local color = "^7"
				if done[socket.id] then
					color = colorCodes.POSITIVE
				elseif socket == nextSocket then
					color = colorCodes.WARNING
				end
				t_insert(parts, color..socket.code)
			else
				hidden = hidden + 1
			end
		end
	end
	if hidden > 0 then
		t_insert(parts, "^8+"..hidden)
	end
	return t_concat(parts, "  ")
end

---How many jewel numbers (souls or deeds) the log has for this tree
function UndyingHateSurveyClass:SoulsCount()
	local count = 0
	for _, bySouls in pairs(self.logged) do
		for _ in pairs(bySouls) do
			count = count + 1
		end
	end
	return count
end

---The whole log as JSON for the Undying Hate Solver page (no character names). "tree" files each row under its patch.
function UndyingHateSurveyClass:ExportJson()
	local rows = { }
	for _, row in ipairs(self.allRows) do
		t_insert(rows, { jewel = row.jewel, souls = row.souls, conqueror = row.conqueror, socket = row.socket, hidden = row.hidden, time = row.time, tree = row.tree })
	end
	return dkjson.encode({ format = "undying-hate-survey/1", rows = rows })
end

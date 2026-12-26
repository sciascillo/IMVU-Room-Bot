-- IMVU-Room-Bot
-- Prototipo originale ispirato al modello funzionale dei bot stanza:
-- 1) musica, 2) controllo chat, 3) controllo persone presenti.
-- Implementazione basata sullo scripting ufficiale IMVU per Live Room.
-- Incolla questo file nell'editor scripting della tua Live Room.

local CONFIG = {
  language = "it", -- "it" oppure "en"
  botName = "TaeBot",

  -- CID autorizzati oltre al proprietario della stanza.
  moderatorCids = {
    -- 12345678,
  },

  music = {
    enabled = true,
    autoplay = false,
    loop = true,
    requestsEnabled = true,
    requestDuration = 240,
    volume = 80,
    screenPid = 52977230, -- 0 = schermo gia presente nella stanza
    screenLabel = "screen",
    targetName = "material1",
    node = "furniture.Floor.300",
    x = -0.11,
    y = 0,
    z = -5.36,
    yaw = 1.7,
    initialQueue = {
      -- { title = "Jazz Cat", url = "https://www.youtube.com/watch?v=zWLAbNHn5Ho", duration = 180 },
    },
  },

  chat = {
    enabled = true,
    welcomeEnabled = true,
    rules = "Rispetto per tutti, niente spam, niente insulti.",
    bannedWords = {
      -- "parola1", "parola2",
    },
    floodLimit = 6,          -- messaggi consentiti nella finestra
    floodWindowSeconds = 8,  -- finestra anti-flood
    repeatLimit = 3,         -- messaggi identici consecutivi
    maxStrikes = 3,          -- alla soglia rimuove l'avatar dalla scena
    removeFromSceneOnMaxStrikes = true,
  },

  people = {
    enabled = true,
    watchCids = {
      -- 12345678,
    },
    watchNames = {
      -- "nome da osservare",
    },
    alertModerators = true,
    rememberVisitors = true, -- usa data.load/data.save se disponibili
    dataScope = "account",   -- "account" condivide tra le tue stanze scriptate
    dataLabel = "imvu_room_bot_visitor",
  },
}

local TEXT = {
  it = {
    started = "avviato. Musica, chat e persone sotto osservazione.",
    stopped = "fermato.",
    welcome = "Benvenuto/a, ",
    help = "Comandi: !help, !rules, !queue, !add <link YouTube>, !who, !stats. Moderatori: !play, !pause, !next, !stop, !volume 0-100, !watch, !poll domanda|opzione1|opzione2, !remove <CID>.",
    rulesPrefix = "Regole: ",
    queueEmpty = "La coda e vuota.",
    nowPlaying = "Ora suona: ",
    paused = "Musica in pausa.",
    musicStopped = "Musica fermata.",
    endQueue = "Fine della coda.",
    volume = "Volume musica: ",
    requestAdded = " ha aggiunto una richiesta alla coda (posizione ",
    requestsClosed = "Le richieste musicali sono chiuse.",
    invalidRequest = "Mandami un link YouTube valido: !add https://www.youtube.com/watch?v=...",
    controlOnly = "Solo proprietario e moderatori autorizzati possono usare questo comando.",
    nobody = "Nessuno risulta presente.",
    present = "Presenti: ",
    watchEmpty = "La watchlist e vuota.",
    watchPrefix = "Watchlist CID: ",
    pollUsage = "Uso: !poll domanda|opzione1|opzione2",
    pollDone = "Sondaggio concluso. Vincitore: ",
    pollFailed = "Sondaggio non riuscito.",
    removeUsage = "Uso: !remove <CID>",
    removedScene = "Avatar rimosso dalla scena: ",
    warning = "Avviso ",
    banned = "parola vietata",
    flood = "troppi messaggi ravvicinati",
    repeated = "messaggio ripetuto",
    maxStrikes = "ha raggiunto il limite di avvisi e viene rimosso dalla scena.",
    joined = "entrato/a",
    left = "uscito/a",
    sceneJoined = "entrato/a in scena",
    sceneLeft = "uscito/a dalla scena",
    moved = "si e spostato/a in scena",
    watchAlert = "Watchlist: ",
    statsUnavailable = "Statistiche non disponibili: data store non attivo o record non ancora caricato.",
    statsPrefix = "Le tue statistiche: visite ",
    statsMessages = ", messaggi ",
    statsStrikes = ", avvisi ",
    nameChanged = "Ultima visita eri conosciuto/a come ",
    pong = "Pong, ",
  },
  en = {
    started = "started. Music, chat, and people are being watched.",
    stopped = "stopped.",
    welcome = "Welcome, ",
    help = "Commands: !help, !rules, !queue, !add <YouTube link>, !who, !stats. Moderators: !play, !pause, !next, !stop, !volume 0-100, !watch, !poll question|option1|option2, !remove <CID>.",
    rulesPrefix = "Rules: ",
    queueEmpty = "The queue is empty.",
    nowPlaying = "Now playing: ",
    paused = "Music paused.",
    musicStopped = "Music stopped.",
    endQueue = "End of queue.",
    volume = "Music volume: ",
    requestAdded = " added a request to the queue (position ",
    requestsClosed = "Music requests are closed.",
    invalidRequest = "Send me a valid YouTube link: !add https://www.youtube.com/watch?v=...",
    controlOnly = "Only the owner and authorized moderators can use this command.",
    nobody = "Nobody appears to be present.",
    present = "Present: ",
    watchEmpty = "The watchlist is empty.",
    watchPrefix = "Watchlist CIDs: ",
    pollUsage = "Usage: !poll question|option1|option2",
    pollDone = "Poll finished. Winner: ",
    pollFailed = "Poll failed.",
    removeUsage = "Usage: !remove <CID>",
    removedScene = "Avatar removed from the scene: ",
    warning = "Warning ",
    banned = "banned word",
    flood = "too many messages in a short time",
    repeated = "repeated message",
    maxStrikes = "reached the warning limit and is being removed from the scene.",
    joined = "joined",
    left = "left",
    sceneJoined = "joined the scene",
    sceneLeft = "left the scene",
    moved = "moved in the scene",
    watchAlert = "Watchlist: ",
    statsUnavailable = "Stats unavailable: data store is not active or the record has not loaded yet.",
    statsPrefix = "Your stats: visits ",
    statsMessages = ", messages ",
    statsStrikes = ", warnings ",
    nameChanged = "Last time you visited, you were known as ",
    pong = "Pong, ",
  },
}

local L = TEXT[CONFIG.language] or TEXT.it
local script = {}

local now = 0
local queue = {}
local currentIndex = 1
local playing = false
local paused = false
local startedAt = 0
local pausedElapsed = 0
local pendingPlayAt = nil
local screenPlacedAt = nil
local people = {}
local visitorRecords = {}

for _, item in ipairs(CONFIG.music.initialQueue) do
  table.insert(queue, {
    title = item.title or "YouTube",
    url = item.url,
    duration = item.duration or CONFIG.music.requestDuration,
    requestedBy = CONFIG.botName,
  })
end

local function debug(message)
  imvu.debug("[" .. CONFIG.botName .. "] " .. tostring(message))
end

local function announce(message)
  imvu.message_audience("[" .. CONFIG.botName .. "] " .. message)
end

local function reply(context, user, message)
  if context == "audience_whisper" or context == "scene_whisper" then
    imvu.whisper_audience_member(user.cid, "[" .. CONFIG.botName .. "] " .. message)
  else
    announce(message)
  end
end

local function lower(value)
  return string.lower(tostring(value or ""))
end

local function trim(value)
  return (string.gsub(tostring(value or ""), "^%s*(.-)%s*$", "%1"))
end

local function isModerator(user)
  if not user or not user.cid then return false end
  if user.cid == imvu.get_owner_cid() then return true end
  for _, cid in ipairs(CONFIG.moderatorCids) do
    if cid == user.cid then return true end
  end
  return false
end

local function personState(user)
  local key = tostring(user.cid)
  if not people[key] then
    people[key] = {
      cid = user.cid,
      name = user.name or key,
      strikes = 0,
      messageTimes = {},
      lastMessage = "",
      repeatCount = 0,
      present = false,
      inScene = false,
    }
  end
  people[key].name = user.name or people[key].name
  return people[key]
end

local function dataAvailable()
  return data ~= nil and data.load ~= nil and data.save ~= nil
end

local function visitorKey(cid)
  return {
    visitor = cid,
    scope = CONFIG.people.dataScope,
    label = CONFIG.people.dataLabel,
  }
end

local function saveVisitorRecord(cid)
  if not CONFIG.people.rememberVisitors or not dataAvailable() then return end
  local record = visitorRecords[tostring(cid)]
  if not record then return end
  data.save(visitorKey(cid), record, function() end, imvu.debug)
end

local function loadVisitorRecord(user, countVisit)
  if not CONFIG.people.rememberVisitors or not dataAvailable() then return end
  local key = tostring(user.cid)
  if visitorRecords[key] then
    if countVisit then
      visitorRecords[key].visits = (visitorRecords[key].visits or 0) + 1
      visitorRecords[key].name = user.name
      saveVisitorRecord(user.cid)
    end
    return
  end

  data.load(visitorKey(user.cid), function(record)
    if type(record) ~= "table" then
      record = { name = user.name, visits = 0, messages = 0, strikes = 0 }
    end
    if record.name and record.name ~= user.name then
      announce(L.nameChanged .. record.name .. ", " .. user.name .. ".")
    end
    record.name = user.name
    if countVisit then record.visits = (record.visits or 0) + 1 end
    record.messages = record.messages or 0
    record.strikes = record.strikes or 0
    visitorRecords[key] = record
    saveVisitorRecord(user.cid)
  end, imvu.debug)
end

local function isWatched(user)
  for _, cid in ipairs(CONFIG.people.watchCids) do
    if cid == user.cid then return true end
  end
  local name = lower(user.name)
  for _, watchedName in ipairs(CONFIG.people.watchNames) do
    if lower(watchedName) == name then return true end
  end
  return false
end

local function alertModerators(message)
  debug(message)
  if not CONFIG.people.alertModerators then return end
  local audience = imvu.get_audience_members() or {}
  local present = {}
  for _, member in ipairs(audience) do
    present[tostring(member.cid)] = true
  end
  local ownerCid = imvu.get_owner_cid()
  if present[tostring(ownerCid)] then
    imvu.whisper_audience_member(ownerCid, "[" .. CONFIG.botName .. "] " .. message)
  end
  for _, cid in ipairs(CONFIG.moderatorCids) do
    if present[tostring(cid)] then
      imvu.whisper_audience_member(cid, "[" .. CONFIG.botName .. "] " .. message)
    end
  end
end

local function mediaParams(item, timestamp)
  return {
    media_title = item.title,
    media_url = item.url,
    media_timestamp = timestamp or 0,
    media_volume = CONFIG.music.volume,
    label = CONFIG.music.screenLabel,
    target_name = CONFIG.music.targetName,
    provider = "youtube",
    format = "recording",
  }
end

local function currentItem()
  return queue[currentIndex]
end

local function placeScreen()
  if not CONFIG.music.enabled or CONFIG.music.screenPid <= 0 or screenPlacedAt then return end
  imvu.place_furniture({
    pid = CONFIG.music.screenPid,
    label = CONFIG.music.screenLabel,
    node = CONFIG.music.node,
    x = CONFIG.music.x,
    y = CONFIG.music.y,
    z = CONFIG.music.z,
    yaw = CONFIG.music.yaw,
  })
  screenPlacedAt = now
  debug("Schermo YouTube piazzato / YouTube screen placed.")
end

local function playCurrent(timestamp)
  if not CONFIG.music.enabled then return end
  local item = currentItem()
  if not item then
    announce(L.queueEmpty)
    playing = false
    paused = false
    return
  end
  placeScreen()
  if screenPlacedAt and now - screenPlacedAt < 2 then
    pendingPlayAt = screenPlacedAt + 2
    return
  end
  imvu.control_media("play_media", mediaParams(item, timestamp or 0))
  playing = true
  paused = false
  startedAt = now - (timestamp or 0)
  pausedElapsed = 0
  announce(L.nowPlaying .. item.title)
end

local function nextTrack()
  if #queue == 0 then
    announce(L.queueEmpty)
    return
  end
  currentIndex = currentIndex + 1
  if currentIndex > #queue then
    if CONFIG.music.loop then
      currentIndex = 1
    else
      currentIndex = #queue
      playing = false
      paused = false
      imvu.control_media("stop_media", mediaParams(queue[currentIndex], 0))
      announce(L.endQueue)
      return
    end
  end
  playCurrent(0)
end

local function queueSummary()
  if #queue == 0 then return L.queueEmpty end
  local lines = {}
  local last = math.min(#queue, currentIndex + 4)
  for index = currentIndex, last do
    local marker = index == currentIndex and "> " or "- "
    table.insert(lines, marker .. index .. ". " .. queue[index].title)
  end
  return table.concat(lines, " | ")
end

local function extractYouTubeUrl(message)
  local url = string.match(message, "https?://[^%s]+")
  if url then
    url = string.gsub(url, "[%)%],%.]+$", "")
    local lowered = lower(url)
    if string.find(lowered, "youtube%.com/watch", 1, false)
      or string.find(lowered, "youtube%.com/shorts/", 1, false)
      or string.find(lowered, "youtu%.be/", 1, false) then
      return url
    end
    return nil
  end
  local videoId = string.match(message, "^!%a+%s+([%w_-]+)%s*$")
  if videoId and #videoId >= 8 then
    return "https://www.youtube.com/watch?v=" .. videoId
  end
  return nil
end

local function addStrike(user, reason)
  local state = personState(user)
  state.strikes = state.strikes + 1
  local record = visitorRecords[tostring(user.cid)]
  if record then
    record.strikes = (record.strikes or 0) + 1
    saveVisitorRecord(user.cid)
  end
  announce(L.warning .. state.strikes .. "/" .. CONFIG.chat.maxStrikes .. " " .. user.name .. ": " .. reason .. ".")
  alertModerators(user.name .. " (" .. user.cid .. ") strike " .. state.strikes .. ": " .. reason)
  if CONFIG.chat.removeFromSceneOnMaxStrikes and state.strikes >= CONFIG.chat.maxStrikes then
    announce(user.name .. " " .. L.maxStrikes)
    imvu.remove_user_from_scene(user.cid)
    state.inScene = false
  end
end

local function moderateMessage(user, message)
  if not CONFIG.chat.enabled or isModerator(user) then return false end
  local state = personState(user)
  local lowered = lower(message)

  for _, word in ipairs(CONFIG.chat.bannedWords) do
    if word ~= "" and string.find(lowered, lower(word), 1, true) then
      addStrike(user, L.banned)
      return true
    end
  end

  if lowered == state.lastMessage and lowered ~= "" then
    state.repeatCount = state.repeatCount + 1
  else
    state.repeatCount = 1
    state.lastMessage = lowered
  end
  if state.repeatCount > CONFIG.chat.repeatLimit then
    state.repeatCount = 0
    addStrike(user, L.repeated)
    return true
  end

  table.insert(state.messageTimes, now)
  local kept = {}
  for _, timestamp in ipairs(state.messageTimes) do
    if now - timestamp <= CONFIG.chat.floodWindowSeconds then
      table.insert(kept, timestamp)
    end
  end
  state.messageTimes = kept
  if #kept > CONFIG.chat.floodLimit then
    state.messageTimes = {}
    addStrike(user, L.flood)
    return true
  end

  return false
end

local function presentSummary()
  local names = {}
  local seen = {}
  local function addMembers(members)
    for _, member in ipairs(members or {}) do
      local key = tostring(member.cid)
      if not seen[key] then
        seen[key] = true
        table.insert(names, member.name .. " (" .. member.cid .. ")")
      end
    end
  end
  addMembers(imvu.get_scene_members())
  addMembers(imvu.get_audience_members())
  if #names == 0 then return L.nobody end
  return L.present .. table.concat(names, ", ")
end

local function startPoll(context, user, raw)
  local parts = {}
  for part in string.gmatch(raw, "([^|]+)") do
    table.insert(parts, trim(part))
  end
  if #parts < 3 then
    reply(context, user, L.pollUsage)
    return
  end
  local question = table.remove(parts, 1)
  imvu.create_poll({
    type = "custom",
    content = question,
    duration = 60,
    options = parts,
  }, function(results)
    if results and results.tallies and results.tallies[1] then
      announce(L.pollDone .. tostring(results.tallies[1].content or "?"))
    else
      announce(L.pollFailed)
    end
  end, function(error)
    debug(error)
    announce(L.pollFailed)
  end)
end

function script.event_start()
  debug(CONFIG.botName .. " " .. L.started)
  placeScreen()
  if CONFIG.music.autoplay and #queue > 0 then
    pendingPlayAt = now + 3
  end
end

function script.event_stop()
  debug(CONFIG.botName .. " " .. L.stopped)
end

function script.event_begin_iteration(iteration, steadyClock)
  now = steadyClock or now
  if pendingPlayAt and now >= pendingPlayAt then
    pendingPlayAt = nil
    playCurrent(pausedElapsed or 0)
    return
  end
  if playing and not paused then
    local item = currentItem()
    if item and item.duration and item.duration > 0 and now - startedAt >= item.duration + 2 then
      nextTrack()
    end
  end
end

function script.event_state_changed(context, user)
  if not CONFIG.people.enabled or not user or not user.cid then return end
  local state = personState(user)
  local action = nil

  if context == "audience_join" then
    state.present = true
    action = L.joined
    loadVisitorRecord(user, true)
    if CONFIG.chat.enabled and CONFIG.chat.welcomeEnabled then
      imvu.whisper_audience_member(user.cid, "[" .. CONFIG.botName .. "] " .. L.welcome .. user.name .. ". " .. L.rulesPrefix .. CONFIG.chat.rules)
    end
  elseif context == "audience_leave" then
    state.present = false
    state.inScene = false
    action = L.left
    saveVisitorRecord(user.cid)
  elseif context == "scene_join" then
    state.present = true
    state.inScene = true
    action = L.sceneJoined
    loadVisitorRecord(user, false)
  elseif context == "scene_leave" then
    state.inScene = false
    action = L.sceneLeft
  elseif context == "scene_move" then
    state.inScene = true
    action = L.moved
  end

  if action then
    debug(user.name .. " (" .. user.cid .. ") " .. action .. ".")
    if isWatched(user) and context ~= "scene_move" then
      alertModerators(L.watchAlert .. user.name .. " (" .. user.cid .. ") " .. action .. ".")
    end
  end
end

function script.event_message_received(context, user, message)
  if not user or not user.cid then return end
  local state = personState(user)
  state.present = true
  loadVisitorRecord(user, false)
  local record = visitorRecords[tostring(user.cid)]
  if record then
    record.messages = (record.messages or 0) + 1
    if record.messages % 20 == 0 then saveVisitorRecord(user.cid) end
  end

  local raw = trim(message)
  local lowered = lower(raw)

  if moderateMessage(user, raw) then
    return
  end

  if lowered == "!ping" then
    reply(context, user, L.pong .. user.name .. ".")
  elseif lowered == "!help" or lowered == "!bot" then
    reply(context, user, L.help)
  elseif lowered == "!rules" then
    reply(context, user, L.rulesPrefix .. CONFIG.chat.rules)
  elseif lowered == "!queue" then
    reply(context, user, queueSummary())
  elseif lowered == "!who" then
    reply(context, user, presentSummary())
  elseif lowered == "!stats" then
    if record then
      reply(context, user, L.statsPrefix .. (record.visits or 0) .. L.statsMessages .. (record.messages or 0) .. L.statsStrikes .. (record.strikes or 0) .. ".")
    else
      reply(context, user, L.statsUnavailable)
    end
  elseif string.sub(lowered, 1, 5) == "!add " or string.sub(lowered, 1, 9) == "!request " then
    if not CONFIG.music.enabled or not CONFIG.music.requestsEnabled then
      reply(context, user, L.requestsClosed)
      return
    end
    local url = extractYouTubeUrl(raw)
    if not url then
      reply(context, user, L.invalidRequest)
      return
    end
    table.insert(queue, {
      title = "Request by " .. user.name,
      url = url,
      duration = CONFIG.music.requestDuration,
      requestedBy = user.name,
    })
    announce(user.name .. L.requestAdded .. #queue .. ").")
    if not playing and not paused then
      currentIndex = #queue
      playCurrent(0)
    end
  elseif lowered == "!play" or lowered == "!pause" or lowered == "!next" or lowered == "!stop"
    or string.sub(lowered, 1, 8) == "!volume " or lowered == "!watch"
    or string.sub(lowered, 1, 6) == "!poll " or string.sub(lowered, 1, 8) == "!remove " then
    if not isModerator(user) then
      reply(context, user, L.controlOnly)
      return
    end

    if lowered == "!play" then
      playCurrent(paused and pausedElapsed or 0)
    elseif lowered == "!pause" then
      local item = currentItem()
      if item and playing then
        pausedElapsed = math.max(0, now - startedAt)
        imvu.control_media("pause_media", mediaParams(item, pausedElapsed))
        paused = true
        announce(L.paused)
      end
    elseif lowered == "!next" then
      nextTrack()
    elseif lowered == "!stop" then
      local item = currentItem()
      if item then imvu.control_media("stop_media", mediaParams(item, 0)) end
      playing = false
      paused = false
      announce(L.musicStopped)
    elseif string.sub(lowered, 1, 8) == "!volume " then
      local value = tonumber(string.sub(lowered, 9))
      if value then
        CONFIG.music.volume = math.max(0, math.min(100, math.floor(value)))
        local item = currentItem()
        if item then
          imvu.control_media("set_volume", mediaParams(item, math.max(0, now - startedAt)))
        end
        announce(L.volume .. CONFIG.music.volume .. "%")
      end
    elseif lowered == "!watch" then
      if #CONFIG.people.watchCids == 0 and #CONFIG.people.watchNames == 0 then
        reply(context, user, L.watchEmpty)
      else
        reply(context, user, L.watchPrefix .. table.concat(CONFIG.people.watchCids, ", ") .. " | " .. table.concat(CONFIG.people.watchNames, ", "))
      end
    elseif string.sub(lowered, 1, 6) == "!poll " then
      startPoll(context, user, string.sub(raw, 7))
    elseif string.sub(lowered, 1, 8) == "!remove " then
      local cid = tonumber(string.sub(lowered, 9))
      if not cid then
        reply(context, user, L.removeUsage)
      else
        imvu.remove_user_from_scene(cid)
        announce(L.removedScene .. cid)
      end
    end
  end
end

return script

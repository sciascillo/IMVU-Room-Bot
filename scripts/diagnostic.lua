-- IMVU-Room-Bot: script diagnostico
-- Serve a isolare il problema prima di installare il bot completo.
-- 1) Incollalo in un nuovo room script.
-- 2) Salva e premi Play.
-- 3) Controlla il log a destra: deve comparire DIAGNOSTICA AVVIATA.
-- 4) In chat scrivi !ping, poi !screen, poi !test.

local script = {}
local now = 0
local screenPlacedAt = nil
local pendingTestAt = nil

local SCREEN = {
  pid = 52977230,
  label = "screen",
  node = "furniture.Floor.300",
  x = -0.11,
  y = 0,
  z = -5.36,
  yaw = 1.7,
}

local function countMembers(members)
  local count = 0
  for _ in ipairs(members or {}) do
    count = count + 1
  end
  return count
end

local function placeScreen()
  if screenPlacedAt then
    imvu.debug("[Diagnostica] Schermo gia piazzato.")
    return
  end
  imvu.place_furniture(SCREEN)
  screenPlacedAt = now
  imvu.debug("[Diagnostica] place_furniture chiamato per PID " .. SCREEN.pid .. ".")
  imvu.message_audience("[Diagnostica] Schermo richiesto. Se non compare, il problema e nodo/posizione o permessi.")
end

local function playTest()
  if not screenPlacedAt then
    placeScreen()
    pendingTestAt = now + 3
    imvu.message_audience("[Diagnostica] Aspetto 3 secondi che lo schermo si piazzi, poi provo il video.")
    return
  end
  if now - screenPlacedAt < 3 then
    pendingTestAt = screenPlacedAt + 3
    return
  end
  imvu.control_media("play_media", {
    media_title = "Jazz Cat - test IMVU-Room-Bot",
    media_url = "https://www.youtube.com/watch?v=zWLAbNHn5Ho",
    media_timestamp = 0,
    media_volume = 80,
    label = SCREEN.label,
    target_name = "material1",
    provider = "youtube",
    format = "recording",
  })
  imvu.debug("[Diagnostica] control_media play_media chiamato.")
  imvu.message_audience("[Diagnostica] Video di prova richiesto. Se lo schermo resta nero, prova un altro video o un altro client IMVU.")
end

function script.event_start()
  imvu.debug("[Diagnostica] DIAGNOSTICA AVVIATA")
  imvu.debug("[Diagnostica] Owner CID: " .. tostring(imvu.get_owner_cid()))
  imvu.debug("[Diagnostica] Audience: " .. countMembers(imvu.get_audience_members()) .. " | Scene: " .. countMembers(imvu.get_scene_members()))
  imvu.debug("[Diagnostica] data store disponibile: " .. tostring(data ~= nil and data.load ~= nil and data.save ~= nil))
  imvu.message_audience("[Diagnostica] Script attivo. Scrivi !ping, !who, !screen oppure !test.")
end

function script.event_stop()
  imvu.debug("[Diagnostica] Script fermato.")
end

function script.event_begin_iteration(iteration, steadyClock)
  now = steadyClock or now
  if pendingTestAt and now >= pendingTestAt then
    pendingTestAt = nil
    playTest()
  end
end

function script.event_state_changed(context, user)
  imvu.debug("[Diagnostica] Stato: " .. tostring(context) .. " | " .. tostring(user.name) .. " (" .. tostring(user.cid) .. ")")
  if context == "audience_join" then
    imvu.whisper_audience_member(user.cid, "[Diagnostica] Benvenuto/a, " .. user.name .. ". Lo script ti ha visto entrare.")
  end
end

function script.event_message_received(context, user, message)
  local lowered = string.lower(message or "")
  imvu.debug("[Diagnostica] Messaggio da " .. tostring(user.name) .. " (" .. tostring(user.cid) .. "): " .. tostring(message))
  if lowered == "!ping" then
    imvu.message_audience("[Diagnostica] Pong, " .. user.name .. ". Chat e script comunicano.")
  elseif lowered == "!who" then
    imvu.message_audience("[Diagnostica] Audience: " .. countMembers(imvu.get_audience_members()) .. " | Scene: " .. countMembers(imvu.get_scene_members()))
  elseif lowered == "!screen" then
    placeScreen()
  elseif lowered == "!test" then
    playTest()
  end
end

return script

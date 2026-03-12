
-- Optionen
options.timeout   = 120
options.create    = true
options.subscribe = true
options.info = false

-- Account (iCloud IMAP)
account = IMAP {
  server   = os.getenv('IMAP_SERVER'),
  port     = tonumber(os.getenv('IMAP_PORT')),
  ssl      = os.getenv('IMAP_SSL'),
  username = os.getenv('IMAP_USERNAME'),
  password = os.getenv('IMAP_PASSWORD'),
}

local INBOX   = account['INBOX']
local DELETED = account['Trash']

local msg_count=0;

-- Check für alle Messages aus den unattended upgrades
-- Sind alle da, so schreibe eine OK-Datei mit beliebigem Inhalt.

local function find_pattern(needle, haystack)
  local startPos, endPos = string.find(haystack, needle, 1, true)  -- das letzte ‘true’ schaltet Pattern‑Matching aus
  if startPos then
    return true
  else
    return false
  end
end

local function check_host(host, name)
  local result = "MISSING"
  for _, msg in ipairs(rset) do
    local mbox= msg[1]
    local uid = msg[2]

    local subject = mbox[uid]:fetch_field('subject')

    if find_pattern(host, subject) then
      result = "FAILING"
      if find_pattern("SUCCESS", subject) then
        result = "SUCCESS"
      end
    end
  end
  f:write(result .. " " .. name .. "\n")
end

rset = INBOX:contain_subject("unattended-upgrades result for ") + INBOX:contain_subject("Ergebnis der automatischen Systemaktualisierung für ")

f = io.open("./result",'w')

check_host("tstrato", "tstrato")
check_host("ubuntu", "ubuntu")
check_host("vdr", "vdr")
check_host("ip87-106-178-247.pbiaas.com", "praxis_web")
check_host("STH-MM-IE", "praxis_client")

if #rset > 0 then
  -- die Mails müssen dann auch weggeräumt werden, nach Trash
  rset:move_messages(DELETED)
end

f:close()

-- unattended-upgrades result for vdr: SUCCESS
-- unattended-upgrades result for ip87-106-178-247.pbiaas.com: SUCCESS
-- unattended-upgrades result for ubuntu: SUCCESS
-- unattended-upgrades result for tstrato: SUCCESS
-- Ergebnis der automatischen Systemaktualisierung für STH-MM-IE: SUCCESS
-- ab 04:00
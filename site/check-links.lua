local function trim(value)
  return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normalize(path)
  local trailing_slash = path:sub(-1) == "/"
  local parts = {}
  for part in path:gmatch("[^/]+") do
    if part == ".." then
      if #parts > 0 then table.remove(parts) end
    elseif part ~= "." then
      parts[#parts + 1] = part
    end
  end
  local normalized = "/" .. table.concat(parts, "/")
  if trailing_slash and normalized ~= "/" then normalized = normalized .. "/" end
  return normalized
end

local function decode(value)
  return (value:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local function file_exists(path)
  local file = io.open(path, "rb")
  if file then file:close(); return true end
  return false
end

function Pandoc(doc)
  local site_root = pandoc.utils.stringify(doc.meta["site-root"] or "")
  local route = pandoc.utils.stringify(doc.meta.route or "/")
  if site_root == "" then error("site-root metadata is required") end

  local page_path = route == "/" and (site_root .. "/index.html") or (site_root .. route .. "index.html")
  local page_file, page_error = io.open(page_path, "rb")
  if not page_file then error("cannot read built page " .. page_path .. ": " .. page_error) end
  local page_html = page_file:read("*a")
  page_file:close()
  local known_ids = {}
  for id in page_html:gmatch('id="([^"]+)"') do known_ids[id] = true end

  local function check_target(raw_href, check_fragment)
    local href = trim(raw_href)
    local url = href
    local absolute_host = url:match("^https?://([^/]+)")
    if absolute_host then
      if absolute_host ~= "zov-lang.pages.dev" then return end
      url = url:gsub("^https?://[^/]+", "")
    elseif url:match("^[%a][%w+%.%-]*:") then
      return
    end

    local fragment = url:match("#(.*)$")
    url = url:gsub("#.*$", ""):gsub("%?.*$", "")
    local target_route
    if url == "" then
      target_route = route
    elseif url:sub(1, 1) == "/" then
      target_route = normalize(url)
    else
      local base = route:match("^(.*)/") or ""
      target_route = normalize(base .. "/" .. url)
    end

    local target = target_route
    if target:sub(-1) == "/" then
      target = site_root .. target .. "index.html"
    else
      target = site_root .. target
    end
    if not file_exists(target) then
      error(route .. ": missing target " .. href)
    end

    if check_fragment and fragment and fragment ~= "" then
      local id = decode(fragment)
      if target == page_path then
        if not known_ids[id] then error(route .. ": missing fragment #" .. id .. " in " .. href) end
      else
        local target_html_file = io.open(target, "rb")
        if target_html_file then
          local target_html = target_html_file:read("*a")
          target_html_file:close()
          if not target_html:find('id="' .. id .. '"', 1, true) then
            error(route .. ": missing fragment #" .. id .. " in " .. href)
          end
        end
      end
    end
  end

  doc:walk {
    Link = function(link) check_target(link.target, true); return link end,
    Image = function(image) check_target(image.src, false); return image end
  }
  return doc
end

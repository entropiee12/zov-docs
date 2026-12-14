function Pandoc(doc)
  local used = {}
  local has_title_heading = false

  doc = doc:walk {
    Header = function(header)
      if header.level == 1 then has_title_heading = true end
      if header.identifier and header.identifier ~= "" then
        used[header.identifier] = true
        return header
      end

      local value = pandoc.utils.stringify(header.content):lower()
      value = value:gsub("&", "")
      value = value:gsub("™", "")
      value = value:gsub("–", "")
      value = value:gsub("—", "")
      value = value:gsub("[^%w%s%-%_]", "")
      value = value:gsub("%s+", "-")
      value = value:gsub("^%-+", ""):gsub("%-+$", "")
      local base = value
      if base == "" then return header end

      local suffix = 0
      while used[value] do
        suffix = suffix + 1
        value = base .. "-" .. suffix
      end
      used[value] = true
      header.identifier = value
      return header
    end
  }

  if has_title_heading then
    doc.meta["content-has-title"] = true
  end

  local record = {
    title = pandoc.utils.stringify(doc.meta.title or ""),
    url = pandoc.utils.stringify(doc.meta.route or "/"),
    summary = pandoc.utils.stringify(doc.meta.description or ""),
    text = pandoc.utils.stringify(doc.blocks):sub(1, 12000)
  }
  local output = pandoc.utils.stringify(doc.meta["search-output"] or "")
  if output == "" then error("search-output metadata is required") end
  local file, message = io.open(output, "w")
  if not file then error("cannot write search index entry: " .. message) end
  file:write(pandoc.json.encode(record), "\n")
  file:close()

  return doc
end

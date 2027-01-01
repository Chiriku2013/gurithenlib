local httpService = game:GetService("HttpService")

local GurithenSave = {} do
	GurithenSave.Folder = "GurithenSettings"
	GurithenSave.Ignore = {}
	GurithenSave.Library = nil
	GurithenSave.Options = nil

	GurithenSave.Parser = {
		Toggle = {
			Save = function(idx, object)
				return { type = "Toggle", idx = idx, value = object.Value }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue then
					opt:SetValue(data.value)
				end
			end,
		},
		Slider = {
			Save = function(idx, object)
				return { type = "Slider", idx = idx, value = tostring(object.Value) }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue then
					opt:SetValue(tonumber(data.value) or data.value)
				end
			end,
		},
		Dropdown = {
			Save = function(idx, object)
				return { type = "Dropdown", idx = idx, value = object.Value, multi = object.Multi }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue then
					opt:SetValue(data.value)
				end
			end,
		},
		Colorpicker = {
			Save = function(idx, object)
				local hex = typeof(object.Value) == "Color3" and object.Value:ToHex() or "FFFFFF"
				return { type = "Colorpicker", idx = idx, value = hex, transparency = object.Transparency or 0 }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValueRGB then
					local ok, col = pcall(Color3.fromHex, data.value or "FFFFFF")
					if ok then
						opt:SetValueRGB(col, data.transparency or 0)
					end
				end
			end,
		},
		Keybind = {
			Save = function(idx, object)
				local keyVal = typeof(object.Value) == "EnumItem" and object.Value.Name or object.Value
				return { type = "Keybind", idx = idx, mode = object.Mode, key = keyVal }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue then
					pcall(opt.SetValue, opt, data.key, data.mode)
				end
			end,
		},
		Input = {
			Save = function(idx, object)
				return { type = "Input", idx = idx, text = tostring(object.Value or "") }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue and type(data.text) == "string" then
					opt:SetValue(data.text)
				end
			end,
		},
		Progress = {
			Save = function(idx, object)
				return { type = "Progress", idx = idx, value = object.Value }
			end,
			Load = function(idx, data)
				local opt = GurithenSave.Options and GurithenSave.Options[idx]
				if opt and opt.SetValue then
					opt:SetValue(data.value)
				end
			end,
		},
	}

	function GurithenSave:SetIgnoreIndexes(list)
		for _, key in ipairs(list) do
			self.Ignore[key] = true
		end
	end

	function GurithenSave:SetFolder(folder)
		self.Folder = folder
		self:BuildFolderTree()
	end

	function GurithenSave:IgnoreThemeSettings()
		self:SetIgnoreIndexes({
			"InterfaceTheme", "AcrylicToggle", "TransparentToggle", "MenuKeybind",
			"GurithenTheme", "GurithenRipple", "GurithenGlow", "GurithenHover",
			"GurithenSound", "GurithenBorder", "GurithenParticles", "GurithenRainbow",
			"GurithenScale", "GurithenGlass", "GurithenAcrylic", "GurithenNotify",
			"GurithenLanguage", "IslandMode", "IslandIntroStyle",
			"GurithenButtonImage", "GurithenBackground",
		})
	end

	function GurithenSave:Save(name)
		if not name or name == "" then
			return false, "no config file is selected"
		end

		self:BuildFolderTree()
		local fullPath = self.Folder .. "/settings/" .. name .. ".json"
		local data = { objects = {} }

		for idx, option in pairs(self.Options or {}) do
			if self.Ignore[idx] then continue end
			local parser = self.Parser[option.Type]
			if not parser then continue end

			local ok, entry = pcall(parser.Save, idx, option)
			if ok and entry then
				table.insert(data.objects, entry)
			end
		end

		local success, encoded = pcall(httpService.JSONEncode, httpService, data)
		if not success then
			return false, "failed to encode data"
		end

		writefile(fullPath, encoded)
		return true
	end

	function GurithenSave:Load(name)
		if not name or name == "" then
			return false, "no config file is selected"
		end

		local file = self.Folder .. "/settings/" .. name .. ".json"
		if not isfile(file) then return false, "invalid file" end

		local success, decoded = pcall(httpService.JSONDecode, httpService, readfile(file))
		if not success or type(decoded) ~= "table" or type(decoded.objects) ~= "table" then
			return false, "decode error"
		end

		for _, option in ipairs(decoded.objects) do
			local parser = self.Parser[option.type]
			if parser then
				task.spawn(function()
					pcall(parser.Load, option.idx, option)
				end)
			end
		end

		return true
	end

	function GurithenSave:BuildFolderTree()
		local paths = {
			self.Folder,
			self.Folder .. "/settings",
		}
		for _, str in ipairs(paths) do
			if not isfolder(str) then
				makefolder(str)
			end
		end
	end

	function GurithenSave:RefreshConfigList()
		self:BuildFolderTree()
		local ok, list = pcall(listfiles, self.Folder .. "/settings")
		if not ok or type(list) ~= "table" then return {} end

		local out = {}
		for _, file in ipairs(list) do
			local clean = file:gsub("\\", "/")
			local name = clean:match("([^/]+)%.json$")
			if name and name ~= "options" then
				table.insert(out, name)
			end
		end
		return out
	end

	function GurithenSave:SetLibrary(library)
		self.Library = library
		self.Options = library.Options
	end

	function GurithenSave:LoadAutoloadConfig()
		local autoPath = self.Folder .. "/settings/autoload.txt"
		if isfile(autoPath) then
			local name = readfile(autoPath)
			local success, err = self:Load(name)
			if not success then
				return self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = "Failed to load autoload config: " .. tostring(err),
					Duration = 7,
				})
			end

			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = string.format("Auto loaded config %q", name),
				Duration = 7,
			})
		end
	end

	function GurithenSave:BuildConfigSection(tab)
		assert(self.Library, "Must set GurithenSave.Library")

		local section = tab:AddSection("Configuration")

		section:AddInput("GurithenSave_ConfigName", { Title = "Config name" })
		section:AddDropdown("GurithenSave_ConfigList", {
			Title = "Config list",
			Values = self:RefreshConfigList(),
			AllowNull = true,
		})

		local function refreshList()
			local dd = self.Options.GurithenSave_ConfigList
			if dd then
				if dd.SetValues then dd:SetValues(self:RefreshConfigList()) end
				if dd.SetValue then dd:SetValue(nil) end
			end
		end

		section:AddButton({
			Title = "Create config",
			Callback = function()
				local name = self.Options.GurithenSave_ConfigName and self.Options.GurithenSave_ConfigName.Value or ""
				if name:gsub(" ", "") == "" then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Invalid config name (empty)",
						Duration = 7,
					})
				end

				local success, err = self:Save(name)
				if not success then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Failed to save config: " .. tostring(err),
						Duration = 7,
					})
				end

				self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = string.format("Created config %q", name),
					Duration = 7,
				})
				refreshList()
			end,
		})

		section:AddButton({
			Title = "Load config",
			Callback = function()
				local name = self.Options.GurithenSave_ConfigList and self.Options.GurithenSave_ConfigList.Value
				local success, err = self:Load(name)
				if not success then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Failed to load config: " .. tostring(err),
						Duration = 7,
					})
				end

				self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = string.format("Loaded config %q", name),
					Duration = 7,
				})
			end,
		})

		section:AddButton({
			Title = "Overwrite config",
			Callback = function()
				local name = self.Options.GurithenSave_ConfigList and self.Options.GurithenSave_ConfigList.Value
				local success, err = self:Save(name)
				if not success then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Failed to overwrite config: " .. tostring(err),
						Duration = 7,
					})
				end

				self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = string.format("Overwrote config %q", name),
					Duration = 7,
				})
			end,
		})

		section:AddButton({
			Title = "Refresh list",
			Callback = refreshList,
		})

		local AutoloadButton
		AutoloadButton = section:AddButton({
			Title = "Set as autoload",
			Description = "Current autoload config: none",
			Callback = function()
				local name = self.Options.GurithenSave_ConfigList and self.Options.GurithenSave_ConfigList.Value
				if not name or name == "" then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "No config selected",
						Duration = 7,
					})
				end
				self:BuildFolderTree()
				writefile(self.Folder .. "/settings/autoload.txt", name)
				if AutoloadButton.SetDesc then
					AutoloadButton:SetDesc("Current autoload config: " .. name)
				end
				self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = string.format("Set %q to auto load", name),
					Duration = 7,
				})
			end,
		})

		local autoPath = self.Folder .. "/settings/autoload.txt"
		if isfile(autoPath) then
			local name = readfile(autoPath)
			if AutoloadButton.SetDesc then
				AutoloadButton:SetDesc("Current autoload config: " .. name)
			end
		end

		self:SetIgnoreIndexes({ "GurithenSave_ConfigList", "GurithenSave_ConfigName" })
	end

	GurithenSave:BuildFolderTree()
end

return GurithenSave

local helper = {}
local exacts = {}
for _, manufacturer in ipairs({
  "_TZE200_eegnwoyw", "_TZE200_fu14oapz", "_TZE200_zah67ekd", "_TZE200_icka1clh",
  "_TZE200_5sbebbzs", "_TZE200_hsgrhjpf", "_TZE200_fctwhugx", "_TZE200_zvo63cmo",
  "_TZE204_r0jdjrvi", "_TZE200_r0jdjrvi", "_TZE200_g5xqosu7", "_TZE204_g5xqosu7",
  "_TZE200_fzo2pocs", "_TZE284_fzo2pocs", "_TZE200_9vpe3fl1", "_TZE28C1000000_alh14edn",
  "_TZE200_p2qzzazi", "_TZE204_xu4a5rhj", "_TZE200_xu4a5rhj", "_TZE200_zuz7f94z",
  "_TZE200_3i3exuay", "_TZE200_zpzndjez", "_TZE200_1vxgqfba", "_TZE200_wdfurkoa",
  "_TZE200_sq6affpe", "_TZE284_wdfurkoa", "_TZE284_6fopvb6v", "_TZE200_yenbr4om",
  "_TZE204_bdblidq3", "_TZE200_bdblidq3", "_TZE200_mlglxwp3", "_TZE200_2odrmqwq",
  "_TZE200_hojryzzd", "_TZE200_cowvfni3", "_TZE200_rddyvrci", "_TZE200_wmcdj3aq",
  "_TZE200_xuzcvlku", "_TZE200_xaabybja", "_TZE200_nogaemzt", "_TZE200_fodv6bkr",
  "_TZE200_ax8a8ahx", "_TZE204_2rvvqjoa", "_TZE200_ergbiejo", "_TZE200_dng9fn0k",
}) do exacts[manufacturer .. "\0TS0601"] = true end
for _, pair in ipairs({
  {"_TZE600_ogyg1y6b", "TS0105"}, {"Zemismart", "ZM16EL-03/33"}, {"Zemismart", "ZM25EL"},
  {"Zemismart", "ZM85EL-2Z"}, {"Hiladuo", "B09M3R35GC"}, {"Tuya", "MYQ-RM25-1.3/25-BZ"},
  {"Tuya", "TS0601_alh14edn"}, {"Shaman", "25EB-1/30-TYZ"}, {"Moes", "AM43-0.45/40-ES-EB"},
}) do exacts[pair[1] .. "\0" .. pair[2]] = true end

function helper.apply(registrations)
  for _, definition in ipairs(registrations) do
    local selected = false
    for _, fingerprint in ipairs(definition.fingerprints) do
      if exacts[fingerprint.manufacturer .. "\0" .. fingerprint.model] then selected = true end
    end
    if selected then
      local additions = {}
      for _, source in ipairs(definition.datapoints or {}) do
        if source.dp == 2 and (source.name == "cover_position" or source.name == "window_shade_state") then
          local mapping = {}
          for key, value in pairs(source) do mapping[key] = value end
          mapping.dp, mapping.read_only, mapping.write_only = 3, true, nil
          mapping.name = source.name .. "_arrival"
          mapping.from_device = function(value, device, dp_info, context)
            if not exacts[device:get_manufacturer() .. "\0" .. device:get_model()] or dp_info.datatype ~= 2 then return nil end
            if source.from_device then return source.from_device(value, device, dp_info, context) end
            if source.converter and source.converter.from then return source.converter.from(value, device, dp_info, context) end
            return source.scale and value / source.scale or value
          end
          additions[#additions + 1] = mapping
        end
      end
      for _, mapping in ipairs(additions) do definition.datapoints[#definition.datapoints + 1] = mapping end
    end
  end
end

return helper

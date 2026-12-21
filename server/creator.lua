local function slug(value)
    value = type(value) == 'string' and value:lower():gsub('[^a-z0-9_-]', '-') or ''
    value = value:gsub('%-+', '-'):gsub('^%-', ''):gsub('%-$', '')
    return value ~= '' and value:sub(1, 64) or nil
end

local function uniqueId(label)
    local base = slug(label) or 'dealership'
    local id, n = base, 1
    while Dealerships[id] do
        n = n + 1
        id = ('%s-%d'):format(base, n)
    end
    return id
end

local function adminOnly(src)
    if fn.isAdmin(src) then
        return true
    end
    return fn.fail(Kora.lang('s.errors.admin_required'))
end

Kora.callback.register('kora_dealership:list', function(src)
    local allowed, err = adminOnly(src)
    if not allowed then
        return false, err
    end

    local list = {}
    for id, record in pairs(Dealerships) do
        list[#list + 1] =
            { id = id, label = record.label, type = record.type, price = record.price, owner = record.owner }
    end
    table.sort(list, function(a, b)
        return a.label < b.label
    end)
    return list
end)

Kora.callback.register('kora_dealership:get', function(src, id)
    local allowed, err = adminOnly(src)
    if not allowed then
        return false, err
    end

    local record = type(id) == 'string' and Dealerships[id]
    if not record then
        return fn.fail(Kora.lang('s.errors.unknown_dealership'))
    end
    return record
end)

Kora.callback.register('kora_dealership:create', function(src, label)
    local allowed, err = adminOnly(src)
    if not allowed then
        return false, err
    end

    label = fn.trim(label, 128)
    if not label then
        return fn.fail(Kora.lang('s.errors.name_required'))
    end

    local record, saveErr = fn.commitDealership({
        id = uniqueId(label),
        label = label,
        type = 'public',
        vehicles = {},
        placements = {},
        spawns = {},
        managementZones = {},
        saleZones = {},
    })
    if not record then
        return false, saveErr or Kora.lang('s.errors.create_failed')
    end
    return record
end)

Kora.callback.register(
    'kora_dealership:delete',
    fn.dealerWriter(function(src, id)
        local allowed, err = adminOnly(src)
        if not allowed then
            return false, err
        end
        if type(id) ~= 'string' or not Dealerships[id] then
            return fn.fail(Kora.lang('s.errors.unknown_dealership'))
        end

        local ok, deleteErr = Kora.sql.update('DELETE FROM `kora_dealerships` WHERE `id` = ?', { id })
        if not ok then
            return false, deleteErr or Kora.lang('s.errors.delete_failed')
        end

        fn.forgetDealership(id)
        return true
    end)
)

Kora.callback.register(
    'kora_dealership:save',
    fn.dealerWriter(function(src, id, patch)
        local allowed, err = adminOnly(src)
        if not allowed then
            return false, err
        end
        if type(id) ~= 'string' then
            return fn.fail(Kora.lang('s.errors.unknown_dealership'))
        end
        return fn.patchDealership(id, patch)
    end)
)

Kora.callback.register('kora_dealership:swap', function(src, dealerId, index, model)
    local record = type(dealerId) == 'string' and Dealerships[dealerId]
    if not record then
        return fn.fail(Kora.lang('s.errors.unknown_dealership'))
    end

    local number = tonumber(index)
    index = number and math.tointeger(number)
    local placement = index and record.placements[index]
    if not placement then
        return fn.fail(Kora.lang('s.errors.unknown_display_vehicle'))
    end

    if model ~= nil then
        if type(model) ~= 'string' then
            return fn.fail(Kora.lang('s.errors.invalid_vehicle'))
        end
        model = model:lower()
        if not fn.findVehicle(record, model) then
            return fn.fail(Kora.lang('s.errors.vehicle_not_sold'))
        end
    end

    if not fn.rateLimit(src, 'swap', Config.swapCooldown) then
        return fn.fail(Kora.lang('s.errors.slow_down'))
    end

    local near, err = fn.nearPoint(src, record, 'placements', index, Config.swapDistance)
    if not near then
        return fn.fail(err)
    end

    local key = tostring(index)
    local forDealer = Swaps[dealerId] or {}
    forDealer[key] = (model and model ~= placement.model) and model or nil
    Swaps[dealerId] = next(forDealer) ~= nil and forDealer or nil

    fn.publishSwaps()
    return true
end)

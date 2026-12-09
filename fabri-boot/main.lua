print("Fabri-BOOT")
local function ordenarPorValorNumerico(a, b)
    local numA, restoA = a:match("^(%d+)(.*)")
    local numB, restoB = b:match("^(%d+)(.*)")

    if numA and numB then
        local valA, valB = tonumber(numA), tonumber(numB)
        if valA ~= valB then
            return valA < valB
        end
        return restoA:lower() < restoB:lower()
    end

    return a:lower() < b:lower()
end

local rutaBase = "/fabri-boot/servicios"

-- Elimino "servicios" si es un archivo y existe
if not fs.isDir(rutaBase) and fs.exists(rutaBase) then
    print("La carpeta \"/fabri-boot/servicios\" es un archivo! Eliminando archivo...")
    fs.delete(rutaBase)
end

-- Verifico si existe la carpeta de servicios, si no existe, la creo
if not fs.exists(rutaBase) then
    print("La carpeta \"/fabri-boot/servicios\" no existe! Creando carpeta...")
    fs.makeDir(rutaBase)
end

-- Creo la lista de servicios
local lista_servicios = fs.list(rutaBase)

-- Quito los elementos extra en la lista de servicios
if #lista_servicios > 0 then
    for i = #lista_servicios, 1, -1 do
        local nombre = lista_servicios[i]
        local rutaCompleta = fs.combine(rutaBase, nombre)
        
        -- Si es carpeta o no termina en ".lua", lo sacamos
        if fs.isDir(rutaCompleta) or not nombre:match("%.lua$") then
            table.remove(lista_servicios, i)
        end
    end
end

-- Ordeno la lista de servicios
table.sort(lista_servicios, ordenarPorValorNumerico)

-- Ejecuto los servicios
print("Ejecutando servicios...")
if #lista_servicios > 0 then
    for i = 1, #lista_servicios do
        local archivo = lista_servicios[i]
        local rutaScript = fs.combine(rutaBase, archivo)
        local entorno = setmetatable({}, { __index = _G }) -- Creo el entorno
        local ok = os.run(entorno, rutaScript) -- Ejecuto
        if ok then
            print("[OK] " .. archivo)
        else
            printError("[ERROR] " .. archivo)
        end
    end
else
    print("No hay Servicios, No se ejecutaran Servicios")
end
print("[OK] Fabri-BOOT")
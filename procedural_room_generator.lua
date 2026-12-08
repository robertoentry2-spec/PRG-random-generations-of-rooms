-- in ServerScriptService, pls read first the README to understand this code
local configuracion = {
    semilla = "123456",
    cantidadHabitaciones = 20,
    carpetaHabitaciones = "Rooms",
    carpetaSalida = "GeneratedRooms",
    nombreConexiones = "DoorConnection",
    depuracion = true,
    depuracionConexiones = true
}

local habitacionesOriginales = workspace:FindFirstChild(
    configuracion.carpetaHabitaciones
)

if not habitacionesOriginales then
    warn("[PRG] ERROR: Rooms folder not found.")
    return
end

local tiempoInicio = os.clock()

local function debug(mensaje)
    if configuracion.depuracion then
        print("[PRG DEBUG] " .. tostring(mensaje))
    end
end

local function errorPRG(mensaje)
    warn("[PRG ERROR] " .. tostring(mensaje))
end

local function info(mensaje)
    print("[PRG] " .. tostring(mensaje))
end

debug("Initializing Procedural Room Generator...")
debug("Version: 1.34.1")

local function validarSemilla(entrada)
    entrada = tostring(entrada)

    if #entrada > 12 then
        warn("[PRG] Seed exceeds maximum length of 12 characters.")
        return 0
    end

    if entrada == "" then
        debug("Empty seed detected. Using seed 0.")
        return 0
    end

    for posicion = 1, #entrada do
        local caracter = string.byte(entrada, posicion)

        if caracter < 49 or caracter > 57 then
            warn("Unknown seed. Please only enter 1-9.")

            debug("Invalid seed detected. Defaulting to 0.")
            return 0
        end
    end

    debug("Seed successfully validated: " .. entrada)
    return tonumber(entrada) or 0
end

local semillaNumerica = validarSemilla(configuracion.semilla)

local generadorAleatorio = Random.new(
    semillaNumerica % 2147483647
)

debug("Random generator initialized.")

local function obtenerConexiones(modelo)
    local conexiones = {}

    for _, objeto in ipairs(modelo:GetDescendants()) do
        if objeto:IsA("BasePart")
            and objeto.Name == configuracion.nombreConexiones then

            table.insert(conexiones, objeto)
        end
    end

    return conexiones
end

local habitacionesValidas = {}
local cantidadInvalidas = 0

info("Scanning available rooms...")

for _, modelo in ipairs(habitacionesOriginales:GetChildren()) do
    if modelo:IsA("Model") then
        local conexiones = obtenerConexiones(modelo)

        if #conexiones == 2 then
            table.insert(habitacionesValidas, modelo)

            debug(
                "Valid room detected: "
                .. modelo.Name
                .. " | Connections: "
                .. #conexiones
            )
        else
            cantidadInvalidas += 1

            errorPRG(
                modelo.Name
                .. " has "
                .. #conexiones
                .. " connections. Expected: 2."
            )
        end
    end
end

table.sort(habitacionesValidas, function(a, b)
    return a.Name < b.Name
end)

local cantidadHabitacionesDisponibles = #habitacionesValidas

info("Room scan completed.")
debug("Valid rooms: " .. cantidadHabitacionesDisponibles)
debug("Invalid rooms: " .. cantidadInvalidas)

if cantidadHabitacionesDisponibles == 0 then
    errorPRG("No valid room templates available.")
    return
end

if typeof(configuracion.cantidadHabitaciones) ~= "number"
    or configuracion.cantidadHabitaciones < 1
    or configuracion.cantidadHabitaciones % 1 ~= 0 then

    errorPRG("Invalid ROOM_COUNT configuration.")
    return
end

local carpetaSalida = workspace:FindFirstChild(
    configuracion.carpetaSalida
)

if carpetaSalida then
    debug("Removing previous generated map.")
    carpetaSalida:Destroy()
end

carpetaSalida = Instance.new("Folder")
carpetaSalida.Name = configuracion.carpetaSalida
carpetaSalida.Parent = workspace

debug("Output folder created.")

local function alinearHabitacion(
    nuevaHabitacion,
    nuevaConexion,
    conexionObjetivo
)
    local orientacionObjetivo =
        conexionObjetivo.CFrame
        * CFrame.Angles(0, math.pi, 0)

    local transformacion =
        orientacionObjetivo
        * nuevaConexion.CFrame:Inverse()

    local nuevoPivote =
        transformacion * nuevaHabitacion:GetPivot()

    nuevaHabitacion:PivotTo(nuevoPivote)

    if configuracion.depuracionConexiones then
        local distancia = (
            nuevaConexion.Position
            - conexionObjetivo.Position
        ).Magnitude

        debug(string.format(
            "Connection alignment completed. Distance: %.5f",
            distancia
        ))
    end
end

local function generarMapa()
    info("Starting procedural generation...")

    debug("Seed: " .. semillaNumerica)
    debug("Target rooms: " .. configuracion.cantidadHabitaciones)

    local indiceInicial = generadorAleatorio:NextInteger(
        1,
        cantidadHabitacionesDisponibles
    )

    local plantillaInicial = habitacionesValidas[indiceInicial]
    local primeraHabitacion = plantillaInicial:Clone()

    primeraHabitacion.Name = "GeneratedRoom_001"
    primeraHabitacion.Parent = carpetaSalida

    local conexionesIniciales = obtenerConexiones(
        primeraHabitacion
    )

    local indiceConexion = generadorAleatorio:NextInteger(1, 2)
    local conexionActual = conexionesIniciales[indiceConexion]

    debug("Initial room: " .. plantillaInicial.Name)
    debug("Initial connection selected: " .. indiceConexion)

    local cantidadGenerada = 1

    for numeroHabitacion = 2,
        configuracion.cantidadHabitaciones do

        local indicePlantilla = generadorAleatorio:NextInteger(
            1,
            cantidadHabitacionesDisponibles
        )

        local plantilla = habitacionesValidas[indicePlantilla]
        local nuevaHabitacion = plantilla:Clone()

        nuevaHabitacion.Name = string.format(
            "GeneratedRoom_%03d",
            numeroHabitacion
        )

        nuevaHabitacion.Parent = carpetaSalida

        local conexiones = obtenerConexiones(nuevaHabitacion)

        if #conexiones ~= 2 then
            errorPRG(
                "Room lost valid connections during cloning: "
                .. plantilla.Name
            )

            nuevaHabitacion:Destroy()
            break
        end

        local conexionSeleccionada = generadorAleatorio:NextInteger(
            1,
            2
        )

        local conexionNueva = conexiones[conexionSeleccionada]

        alinearHabitacion(
            nuevaHabitacion,
            conexionNueva,
            conexionActual
        )

        local siguienteIndice =
            conexionSeleccionada == 1 and 2 or 1

        conexionActual = conexiones[siguienteIndice]

        cantidadGenerada += 1

        debug(string.format(
            "Generated room %03d | Template: %s | Connection: %d",
            numeroHabitacion,
            plantilla.Name,
            conexionSeleccionada
        ))
    end

    local duracion = os.clock() - tiempoInicio

    info("--------------------------------")
    info("GENERATION COMPLETED")
    info("--------------------------------")
    info("Seed: " .. semillaNumerica)

    info(
        "Rooms generated: "
        .. cantidadGenerada
        .. " / "
        .. configuracion.cantidadHabitaciones
    )

    info("Available templates: " .. cantidadHabitacionesDisponibles)
    info(string.format("Execution time: %.3f seconds", duracion))

    if cantidadGenerada < configuracion.cantidadHabitaciones then
        warn("[PRG] Generation ended before reaching the target.")
    end

    info("--------------------------------")
end

local exito, resultado = pcall(generarMapa)

if not exito then
    errorPRG("Unexpected generation failure: " .. tostring(resultado))
else
    debug("Generator execution finished.")
end

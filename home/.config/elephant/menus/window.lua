-- Menu « Envoyer la fenêtre vers… » (walker -m menus:window)
-- Liste les espaces 1 à 10 (sauf l'actuel) avec les applis qu'ils
-- contiennent, plus « Nouvel espace vide ». Recalculé à chaque ouverture.

local script = os.getenv("HOME") .. "/.config/sway/scripts/window-action.sh"

Name = "window"
NamePretty = "Envoyer la fenêtre vers…"
Icon = "focus-windows-symbolic"
FixedOrder = true
HideFromProviderlist = true
Action = script .. " send %VALUE%"

function GetEntries()
    local entries = {}
    local handle = io.popen(script .. " list")
    if not handle then
        return entries
    end
    for line in handle:lines() do
        local value, text, subtext, icon = line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)$")
        if value then
            table.insert(entries, {
                Text = text,
                Subtext = subtext,
                Value = value,
                Icon = icon,
            })
        end
    end
    handle:close()
    return entries
end

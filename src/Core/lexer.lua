local lexer = {}

lexer.DEBUG = false
lexer.Tokens = {}

local IDENTS = {
    int = true,
    char = true,
    string = true,
    float = true
}

---@param source string
---@return string
local function removeComments(source)
    source = string.gsub(source, "%-%-[^\n\r]*", ""):gsub("//.-//%s*", "")
    return source
end

---@param source string
---@return string
local function removeEmptyLines(source)
    source = source:gsub("\r?\n%s*\r?\n", "\n"):gsub("^%s*\r?\n", ""):gsub("\r?\n%s*$", "")
    return source
end

---@param source string
--@return table
local function line_split(source)
    if not string.match(source, "\n$") then
        source = source .. '\n'
        if lexer.DEBUG then
            print([[[LEXER]: Added \n in source."]])
        end
    end

    local lines = {}

    if lexer.DEBUG then
        print("[LEXER]: Lines:")
    end

    local count = 0
    for line in string.gmatch(source, "(.-)\n") do
        table.insert(lines, line)
        count = count + 1
        if lexer.DEBUG and count < 10 then
            print("[" .. count .. "] " .. line)
        end
    end
    print("Total lines: " .. count)

    return lines
end

---@param lines table
local function tokening(lines)
    local variables, funcs, raw_code = {}, {}, {}

    for lineNum, line in ipairs(lines) do
        -- Check for variable declarations

        local ident, left, right = line:match("%s*([%a_][%w_]*)%s+([%a_][%w_]*)%s*:=%s*(.+)$")

        if ident then
            if not IDENTS[ident] then
                error(("LEXER: Ident '%s' in line %d couldn't be recognised."):format(ident, lineNum))
            end

            table.insert(variables, {
                ident = ident,
                name = left,
                value = right,
                line = lineNum
            })
        else
            table.insert(raw_code, { code = line, line = lineNum })
        end

        -- Check for function declarations.
        local fnName, rawParams = line:match("^%s*fn%s+([%a_][%w_]*)%s*%((.-)%)")

        if fnName then
            print("Found function:", fnName)
            print("Raw params:", rawParams)
        end
    end

    return variables, funcs, raw_code
end

---@param source string
function lexer.tokenize(source)
    local text = removeComments(source)
    if lexer.DEBUG then
        print(string.format("[LEXER] Removed Comments."))
    end

    text = removeEmptyLines(text)
    if lexer.DEBUG then
        print(string.format("[LEXER]: Removed Empty Lines successfully.\nCurrent Text:\n%s", text))
    end

    local lines = line_split(text)

    tokening(lines)

    print(".")

    return text
end

return lexer

using ArgParse

function parseCommandLine()
    s = ArgParseSettings()
    @add_arg_table s begin
        "input"
        help = "The input path to the puzzle file"
        required = true
    end
    return parse_args(s)
end

readString(filename) = read(filename, String)
readAoCInput() = parseCommandLine()["input"] |> readString

function inspect(thing)
    show(stdout, "text/plain", thing)
    println()
end

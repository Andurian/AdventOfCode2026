using ArgParse
using StatsBase

function parseCommandLine()
    s = ArgParseSettings()
    @add_arg_table s begin
        "input"
        help = "The input path to the puzzle file"
        required = true
    end
    return parse_args(s)
end

parseInput(filename::String) = [parse(Int, s) for s in split(read(filename, String))]

@enum Task One Two

function task(data, t::Task)
    hist = countmap(data)
    return sort(keys(hist), by=x->hist[x], rev=t == One)[1:3] |> prod
end

data = parseInput(parseCommandLine()["input"])

println("Day 01 Task 1: $(task(data, One))")
println("Day 01 Task 1: $(task(data, Two))")

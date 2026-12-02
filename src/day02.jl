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

const waypoints = "roygbv"

distances = Dict{String, Int}()
for i in eachindex(waypoints)
    for j in eachindex(waypoints)
        dist = j - i
        if dist <= 0
            dist += length(waypoints) 
        end
        distances[waypoints[i] * waypoints[j]] = dist
    end
end

function task01(data)
    indices = collect(eachindex(data))
    pairs = [data[indices[i]:indices[i+1]] for i in 1:length(indices)-1]
    mapfoldl(p -> distances[p], +, pairs)
end

function task02(data)
    o = "rvbgyo"
    order = Dict{Char, Int}([(o[i], i) for i in eachindex(o)]) 
    newdata = join(sort(collect(data), by = c -> order[c]))
    return task01(newdata)
end

data = "r" * strip(read(parseCommandLine()["input"], String))
println("Day 02 Task 01: $(task01(data))")
println("Day 02 Task 02: $(task02(data))")
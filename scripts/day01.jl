using AoC2026
using StatsBase

parseInput(input::String) = [parse(Int, s) for s in split(input)]

@enum Task One Two

function task(data, t::Task)
    hist = countmap(data)
    return sort(keys(hist), by=x->hist[x], rev=t == One)[1:3] |> prod
end

data = parseInput(readAoCInput())

println("Day 01 Task 1: $(task(data, One))")
println("Day 01 Task 1: $(task(data, Two))")

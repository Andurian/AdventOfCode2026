using AoC2026
using Combinatorics

checkFolded(col) = length(unique(filter(!=('?'), col))) <= 1

function shortestInstruction(barcode::Array{Char})
    maxlen = length(barcode)
    for len in 1:maxlen
        ncols = cld(maxlen, len)
        padded = vcat(barcode, fill('?', len * ncols - maxlen))
        folded = reshape(padded, len, ncols) |> permutedims
        all(checkFolded, eachcol(folded)) && return len
    end
    nothing # No error handling, we assume the AoC task to be solvable
end

task01(lines) = sum(shortestInstruction(barcode) for barcode in lines .|> collect |> collect)
task02(lines) = shortestInstruction(lines |> join |> collect)

lines = split(readAoCInput())

println("Day 04 Task 01: $(task01(lines))")
println("Day 04 Task 02: $(task02(lines))")
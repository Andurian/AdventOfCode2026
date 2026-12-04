using ArgParse
using Combinatorics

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

checkFolded(col) = length(unique(filter(!=('?'), col))) <= 1

function shortestInstructionEfficient(barcode::Array{Char})
    maxlen = length(barcode)
    for len in 1:maxlen
        ncols = cld(maxlen, len)
        padded = vcat(barcode, fill('?', len * ncols - maxlen))
        folded = reshape(padded, len, ncols) |> permutedims
        all(checkFolded, eachcol(folded)) && return len
    end
    nothing
end

task01(lines) = sum(shortestInstructionEfficient(barcode) for barcode in lines .|> collect |> collect)
task02(lines) = shortestInstructionEfficient(lines |> join |> collect)

lines = parseCommandLine()["input"] |> readString |> split

println("Day 04 Task 01: $(task01(lines))")
println("Day 04 Task 02: $(task02(lines))")
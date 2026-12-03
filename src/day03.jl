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

function task01(forest)
    squares = 0
    indices = CartesianIndices(forest)
    for i in indices
        forest[i] == '#' || continue
        maxOffset = minimum(Tuple(last(indices) - i))
        for offset in 1:max(maxOffset, 0)
            if forest[i + CartesianIndex(offset, 0)] == '#' && 
                forest[i + CartesianIndex(0, offset)] == '#' && 
                forest[i + CartesianIndex(offset, offset)] == '#'
                squares += 1
            end
        end
    end
    return squares
end

function task02(forest)
    isTree(index) = checkbounds(Bool, forest, index) && forest[index] == '#'
    squares = 0
    indices = CartesianIndices(forest)
    for i in indices
        forest[i] == '#' || continue

        # The maximum offset we can move in each direction. 
        # Probably one row too much but that does not matter since we check bounds anyway
        maxOffset = maximum(Tuple(last(indices) - i))
        
        # Build all combinations of dRow and dCol that sum to offset
        # That generates all top edges of possible squares
        # The same offsets can be used to generate the remaining two corners
        for offset in 1:max(maxOffset, 0)
            for dRow in 1:offset
                dCol = offset - dRow
                i1 = i + CartesianIndex(dRow, dCol)
                isTree(i1) || continue
                i2 = i1 + CartesianIndex(dCol, -dRow)
                isTree(i2) || continue
                i3 = i2 + CartesianIndex(-dRow, -dCol)
                isTree(i3) || continue
                squares += 1
            end
        end
    end
    return squares
end

# Build a 2D Matrix from string input while preserving row/col positions of cells
data = parseCommandLine()["input"] |> readString |> split .|> collect .|> permutedims |> rows -> reduce(vcat, rows)

println("Day 03 Task 01: $(task01(data))")
println("Day 03 Task 02: $(task02(data))")
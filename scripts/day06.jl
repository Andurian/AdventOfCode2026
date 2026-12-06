using AoC2026
using Combinatorics

function buildAssociations(connections)
    associations = Dict{Int, Set{Int}}()
    for line in connections
        id = line[1]
        haskey(associations, id) || push!(associations, id => Set{Int}())
        for connected in line[2:end]
            haskey(associations, connected) || push!(associations, connected => Set{Int}())
            push!(associations[id], connected)
            push!(associations[connected], id)
        end
    end
    return associations
end

function removeNode!(associations, id)
    connected = pop!(associations, id)
    for c in connected
        haskey(associations, c) && id in associations[c] || continue
        pop!(associations[c], id)
    end
end

filterByNeighbors(associations, f) = filter(((_, v),) -> f(length(v)), associations) |> keys |> collect
filterCorners(associations) = filterByNeighbors(associations, n -> n <= 2)
filterEdges(associations) = filterByNeighbors(associations, n -> n <= 3)

function task01(data)
    associations = buildAssociations(data)
    while length(associations) > 1
        for c in filterEdges(associations)
            removeNode!(associations, c)
        end
    end
    return collect(keys(associations))[1]
end

const NORTH = CartesianIndex(-1, 0)
const SOUTH = CartesianIndex(1, 0)
const EAST = CartesianIndex(0, 1)
const WEST = CartesianIndex(0, -1)

const offsets = [NORTH, EAST, SOUTH, WEST]

function buildCenterCross!(associations, permutation)
    size = associations |> keys |> collect |> length |> √
    center = trunc(Int, size) ÷ 2 + 1
    centerNode = task01(data)
    centerPos = CartesianIndex(center, center)
    positions = Dict(centerNode => centerPos)
    toConnect = zip(collect(associations[centerNode])[permutation], offsets)
    for (node, offset) in toConnect
        push!(positions, node => centerPos + offset)
    end
    removeNode!(associations, centerNode)
    # node => (row, col) | (row, col) => node | offset => [node]
    return positions, Dict(v => k for (k, v) in positions), Dict(offset => [node] for (node, offset) in toConnect)
end

function addCorners!(associations::Dict{Int, Set{Int}}, 
    positions::Dict{Int, CartesianIndex{2}}, 
    nodes::Dict{CartesianIndex{2}, Int}, 
    toConnect::Dict{CartesianIndex{2}, Vector{Int}})
    row = x -> positions[x][1]
    col = x -> positions[x][2]

    function commonNode(a, b) 
        intersection = associations[a] ∩ associations[b]
        length(intersection) == 1 || error("Invalid grid configuration")
        return first(intersection)
    end
    
    # North-East corner
    eastmostNorth = argmax(col, toConnect[NORTH])
    northmostEast = argmin(row, toConnect[EAST])
    northEastPos = positions[eastmostNorth] + EAST
    northEastNode = commonNode(eastmostNorth, northmostEast)

    # South-East corner
    eastmostSouth = argmax(col, toConnect[SOUTH])
    southmostEast = argmax(row, toConnect[EAST])
    southEastPos = positions[eastmostSouth] + EAST
    southEastNode = commonNode(eastmostSouth, southmostEast)

    # South-West corner 
    westmostSouth = argmin(col, toConnect[SOUTH])
    southmostWest = argmax(row, toConnect[WEST])
    southWestPos = positions[westmostSouth] + WEST
    southWestNode = commonNode(westmostSouth, southmostWest)

    # North-West corner
    westmostNorth = argmin(col, toConnect[NORTH])
    northmostWest = argmin(row, toConnect[WEST])
    northWestPos = positions[westmostNorth] + WEST
    northWestNode = commonNode(westmostNorth, northmostWest)

    push!(toConnect[NORTH], northWestNode, northEastNode)
    push!(toConnect[EAST], northEastNode, southEastNode)
    push!(toConnect[SOUTH], southEastNode, southWestNode)
    push!(toConnect[WEST], northWestNode, southWestNode)

    push!(positions, northEastNode => northEastPos)
    push!(positions, southEastNode => southEastPos)
    push!(positions, southWestNode => southWestPos)
    push!(positions, northWestNode => northWestPos)

    push!(nodes, northEastPos => northEastNode)
    push!(nodes, southEastPos => southEastNode)
    push!(nodes, southWestPos => southWestNode)
    push!(nodes, northWestPos => northWestNode)

    function removeConnection(a, b)
        haskey(associations, a) && b in associations[a] && pop!(associations[a], b)
        haskey(associations, b) && a in associations[b] && pop!(associations[b], a)

        !haskey(associations, a) || !isempty(associations[a]) || pop!(associations, a)
        !haskey(associations, b) || !isempty(associations[b]) || pop!(associations, b)
    end

    removeConnection(northEastNode, northmostEast)
    removeConnection(northEastNode, eastmostNorth)

    removeConnection(southEastNode, southmostEast)
    removeConnection(southEastNode, eastmostSouth)

    removeConnection(southWestNode, southmostWest)
    removeConnection(southWestNode, westmostSouth)

    removeConnection(northWestNode, northmostWest)
    removeConnection(northWestNode, westmostNorth)
end

function addEdges!(associations::Dict{Int, Set{Int}}, 
    positions::Dict{Int, CartesianIndex{2}}, 
    nodes::Dict{CartesianIndex{2}, Int}, 
    toConnect::Dict{CartesianIndex{2}, Vector{Int}})

    newToConnect = Dict{CartesianIndex{2}, Vector{Int}}(offset => [] for offset in offsets)
    uncertainNeighbors = Dict{CartesianIndex{2}, Set{Int}}(offset => Set() for offset in offsets)
    revisit = Dict{CartesianIndex{2}, Vector{Int}}(offset => [] for offset in offsets)

    function addNode(node, pos, offset)
        push!(positions, node => pos)
        push!(nodes, pos => node)
        push!(newToConnect[offset], node)
    end

    for offset in offsets
        for c in toConnect[offset]
            if length(associations[c]) == 2
                for a in associations[c]
                    push!(uncertainNeighbors[offset], a)
                end
                push!(revisit[offset], c)
                continue
            end
            node = first(associations[c])
            pos = positions[c] + offset

            addNode(node, pos, offset)

            removeNode!(associations, c)
        end
    end

    row = x -> positions[x][1]
    col = x -> positions[x][2]

    function commonNode(a, b) 
        intersection = associations[a] ∩ associations[b]
        length(intersection) == 1 || error("Invalid grid configuration")
        return first(intersection)
    end

    revisitNorthEast = argmax(col, revisit[NORTH])
    placedNorthEast = argmax(col, newToConnect[NORTH])
    nodeNorthEast = commonNode(revisitNorthEast, placedNorthEast)
    posNorthEast = positions[placedNorthEast] + EAST

    revisitEastNorth = argmin(row, revisit[EAST])
    placedEastNorth = argmin(row, newToConnect[EAST])
    nodeEastNorth = commonNode(revisitEastNorth, placedEastNorth)
    posEastNorth = positions[placedEastNorth] + NORTH

    revisitEastSouth = argmax(row, revisit[EAST])
    placedEastSouth = argmax(row, newToConnect[EAST])
    nodeEastSouth = commonNode(revisitEastSouth, placedEastSouth)
    posEastSouth = positions[placedEastSouth] + SOUTH

    revisitSouthEast = argmax(col, revisit[SOUTH])
    placedSouthEast = argmax(col, newToConnect[SOUTH])
    nodeSouthEast = commonNode(revisitSouthEast, placedSouthEast)
    posSouthEast = positions[placedSouthEast] + EAST

    revisitSouthWest = argmin(col, revisit[SOUTH])
    placedSouthWest = argmin(col, newToConnect[SOUTH])
    nodeSouthWest = commonNode(revisitSouthWest, placedSouthWest)
    posSouthWest = positions[placedSouthWest] + WEST

    revisitWestSouth = argmax(row, revisit[WEST])
    placedWestSouth = argmax(row, newToConnect[WEST])
    nodeWestSouth = commonNode(revisitWestSouth, placedWestSouth)
    posWestSouth = positions[placedWestSouth] + SOUTH

    revisitWestNorth = argmin(row, revisit[WEST])
    placedWestNorth = argmin(row, newToConnect[WEST])
    nodeWestNorth = commonNode(revisitWestNorth, placedWestNorth)
    posWestNorth = positions[placedWestNorth] + NORTH

    revisitNorthWest = argmin(col, revisit[NORTH])
    placedNorthWest = argmin(col, newToConnect[NORTH])
    nodeNorthWest = commonNode(revisitNorthWest, placedNorthWest)
    posNorthWest = positions[placedNorthWest] + WEST

    addNode(nodeNorthEast, posNorthEast, NORTH)
    addNode(nodeEastNorth, posEastNorth, EAST)
    addNode(nodeEastSouth, posEastSouth, EAST)
    addNode(nodeSouthEast, posSouthEast, SOUTH)
    addNode(nodeSouthWest, posSouthWest, SOUTH)
    addNode(nodeWestSouth, posWestSouth, WEST)
    addNode(nodeWestNorth, posWestNorth, WEST)
    addNode(nodeNorthWest, posNorthWest, NORTH)

    for offset in offsets
        for c in revisit[offset]
            haskey(associations, c) && removeNode!(associations, c)
        end
    end

    function removeConnection(a, b)
        haskey(associations, a) && b in associations[a] && pop!(associations[a], b)
        haskey(associations, b) && a in associations[b] && pop!(associations[b], a)

        !haskey(associations, a) || !isempty(associations[a]) || pop!(associations, a)
        !haskey(associations, b) || !isempty(associations[b]) || pop!(associations, b)
    end

    for offset in offsets
        for a in newToConnect[offset]
            for b in newToConnect[offset]
                removeConnection(a, b)
            end
        end
    end

    return newToConnect
end

function printGrid(nodes)
    minRow = minimum(map(x -> x[1], collect(keys(nodes))))
    maxRow = maximum(map(x -> x[1], collect(keys(nodes))))
    minCol = minimum(map(x -> x[2], collect(keys(nodes))))
    maxCol = maximum(map(x -> x[2], collect(keys(nodes))))

    println("Grid $(maxRow - minRow + 1) X $(maxCol - minCol + 1)")
    for row in minRow:maxRow
        for col in minCol:maxCol
            idx = CartesianIndex(row, col)
            if !haskey(nodes, idx)
                print("    ")
            else
                print(lpad(nodes[idx], 4))
            end
            if col != maxCol
                print(" - ")
            else
                print("\n")
            end
        end
    end
end

function move!(positions, d)
    for (k, v) in positions
        positions[k] = v + d
    end
end


function task02(data)
    for perm in collect(permutations([1, 2, 3, 4]))[2:end]
        associations = buildAssociations(data)
        positions, nodes, toConnect = buildCenterCross!(associations, perm)
        try
            while true
                addCorners!(associations, positions, nodes, toConnect)
                length(associations) > 0 || break
                toConnect = addEdges!(associations, positions, nodes, toConnect)
            end
        catch e
            if e isa ErrorException
                continue
            else
                rethrow()
            end
        end
        target1 = CartesianIndex(30, 47)
        target2 = CartesianIndex(59, 29)
        target3 = CartesianIndex(35, 56)
        d = target1 - positions[1]
        move!(positions, d)
        if positions[2] == target2 && positions[3] == target3
            p2026 = positions[2026]
            return "$(p2026[2]),$(p2026[1])"
        end
    end
end

# Parse data as array of integers
data = readAoCInput() |> split .|> line -> parse.(Int, [m.match for m in eachmatch(r"\d+", line)])

println("Day 06 Task 01: $(task01(data))")
println("Day 06 Task 02: $(task02(data))")
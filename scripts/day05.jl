using AoC2026

# Button functions as described
append(base, x) = base * 10 + x
mult(base, x) = base * x
div(base, x) = base ÷ x
subst(base, x, y) = parse(Int, replace(string(base), string(x) => string(y)))
oct(base) = parse(Int, string(base, base = 8))
bksp(base) = base ÷ 10

function pressSafely(buttonFunction, base)
    next = buttonFunction(base)
    if next > 9999
        return base
    end
    return next
end

function makeButton(buttonDescription)
    if (m = match(r"^\d$", buttonDescription)) !== nothing
        base -> append(base, parse(Int, m.match))
    elseif (m = match(r"^\*(\d)$", buttonDescription)) !== nothing
        base -> mult(base, parse(Int, m.captures[1]))
    elseif (m = match(r"^\/(\d)$", buttonDescription)) !== nothing
        base -> div(base, parse(Int, m.captures[1]))
    elseif (m = match(r"^(\d)->(\d)$", buttonDescription)) !== nothing
        base -> subst(base, parse(Int, m.captures[1]), parse(Int, m.captures[2]))
    elseif buttonDescription == "oct"
        oct
    elseif buttonDescription == "bksp"
        bksp
    else 
        nothing
    end
end

makeSafeButton(buttonDescription) = base -> pressSafely(makeButton(buttonDescription), base)

function task01(buttons)
    funcs = map(makeButton, buttons)
    total = Set()
    function pressRecurse(base, depth)
        depth < 3 || return
        for f in funcs
            current = f(base)
            push!(total, current)
            pressRecurse(current, depth + 1)
        end
    end
    pressRecurse(0, 0)
    return sum(total)
end

function task02(buttons)
    funcs = map(makeSafeButton, buttons)
    total = Set([0])
    candidates = Set([0])
    while !isempty(candidates)
        found = Set()
        for c in candidates
            for f in funcs
                next = f(c)
                !(next in total) || continue
                push!(total, next)
                push!(found, next)
            end
        end
        candidates = found
    end
    return sum(total)
end

buttons = map(s -> s[2:end-1], split(readAoCInput()))

println("Day 05 Task 01: $(task01(buttons))")
println("Day 05 Task 02: $(task02(buttons))")

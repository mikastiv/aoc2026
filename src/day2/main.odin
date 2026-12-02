package main

import "core:fmt"
import "core:strings"

PATTERN :: "roygbv"
OPTIMAL_ORDER :: "rvbgyo"

main :: proc() {
	input := string(#load("../../input/day2"))
	program := strings.trim_space(input)

	instructions: [len(PATTERN)]int
	for c in program {
		instructions[index(c)] += 1
	}

	pos: int
	part1: int
	for c in program {
		dist := distance(pos, index(c))
		part1 += dist
		pos += dist
		pos %= len(PATTERN)
	}

	part2: int
	current := 'r'
	for c in OPTIMAL_ORDER {
		count := instructions[index(c)]
		if count == 0 {
			continue
		}

		part2 += distance(index(current), index(c))
		part2 += (count - 1) * 6
		current = c
	}

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

index :: proc(c: rune) -> int {
	switch c {
	case 'r':
		return 0
	case 'o':
		return 1
	case 'y':
		return 2
	case 'g':
		return 3
	case 'b':
		return 4
	case 'v':
		return 5
	case:
		unreachable()
	}
}

distance :: proc(from: int, to: int) -> int {
	return (to - from + 5) % 6 + 1
}

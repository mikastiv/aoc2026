package main

import "core:fmt"
import "core:strings"

Vec2 :: struct {
	x: int,
	y: int,
}

main :: proc() {
	input := string(#load("../../input/day3"))

	lines: [dynamic]string
	for line in strings.split_lines_iterator(&input) {
		append(&lines, line)
	}

	trees: map[Vec2]struct{}
	for line, y in lines {
		for c, x in line {
			if c == '#' {
				trees[Vec2{x, y}] = {}
			}
		}
	}

	part1: int
	part2: int
	for a in trees {
		for b in trees {
			dx := b.x - a.x
			dy := b.y - a.y

			if dx <= 0 || dy < 0 {
				continue
			}

			c := Vec2{a.x - dy, a.y + dx}
			d := Vec2{b.x - dy, b.y + dx}

			if c in trees && d in trees {
				part2 += 1

				if dy == 0 {
					part1 += 1
				}
			}
		}
	}

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

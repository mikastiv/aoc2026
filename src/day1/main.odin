package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

COUNT :: 3

Entry :: struct {
	key:   string,
	value: int,
}

update :: proc(idx: int, bests: ^[COUNT]Entry, key: string, value: int, order: slice.Ordering) {
	for entry in bests {
		if key == entry.key {
			return
		}
	}

	if bests[idx].key != key {
		if slice.cmp(value, bests[idx].value) == order {
			bests[idx] = Entry{key, value}
		}
	}
}

main :: proc() {
	input := string(#load("../../input/day1"))

	m := make(map[string]int)
	for line in strings.split_lines_iterator(&input) {
		m[line] += 1
	}

	mosts: [COUNT]Entry
	leasts: [COUNT]Entry = Entry{"", max(int)}
	for i in 0 ..< COUNT {
		for key, value in m {
			update(i, &mosts, key, value, .Greater)
			update(i, &leasts, key, value, .Less)
		}
	}

	part1 := 1
	part2 := 1
	for i in 0 ..< COUNT {
		part1 *= strconv.parse_int(mosts[i].key) or_else panic("failed to parse")
		part2 *= strconv.parse_int(leasts[i].key) or_else panic("failed to parse")
	}

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

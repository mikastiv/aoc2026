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

main :: proc() {
	input := string(#load("../../input/day1"))

	m: map[string]int
	for line in strings.split_lines_iterator(&input) {
		m[line] += 1
	}

	entries: [dynamic]Entry

	for key, value in m {
		append(&entries, Entry{key, value})
	}

	slice.sort_by(entries[:], proc(a, b: Entry) -> bool {
		return a.value > b.value
	})

	mosts := entries[:COUNT]
	leasts := entries[len(entries) - COUNT:]

	part1 := 1
	for entry in mosts {
		part1 *= strconv.parse_int(entry.key) or_else panic("parse")
	}

	part2 := 1
	for entry in leasts {
		part2 *= strconv.parse_int(entry.key) or_else panic("parse")
	}

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

package main

import "core:fmt"
import "core:slice"
import "core:strings"

main :: proc() {
	input := string(#load("../../input/day4"))
	buffer: [dynamic]byte
	resize(&buffer, len(input))

	barcode: string
	part1: int
	for line in strings.split_lines_iterator(&input) {
		part1 += smallest_period(buffer, line)
		barcode = strings.concatenate({barcode, line})
	}

	part2 := smallest_period(buffer, barcode)

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

smallest_period :: proc(buffer: [dynamic]u8, barcode: string) -> int {
	period: int
	loop: for p in 1 ..= len(barcode) {
		period = p
		slice.fill(buffer[:period], 0)

		for c, i in barcode {
			if c == '?' {
				continue
			}

			idx := i % period
			if buffer[idx] != 0 && buffer[idx] != byte(c) {
				continue loop
			}

			buffer[idx] = u8(c)
		}

		return period
	}

	return len(barcode)
}
